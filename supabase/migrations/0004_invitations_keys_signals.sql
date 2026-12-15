begin;

-- Phase 5: QR-based shop invitations and end-to-end key exchange.
-- Invitations are short-lived, single-use, revocable, high-entropy tokens
-- created only by a shop administrator. They never contain passwords,
-- tokens, keys, or plaintext business data.

create table if not exists public.shop_invitations (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete cascade,
  token text not null unique,
  purpose text not null default 'join'
    check (purpose in ('join')),
  status text not null default 'pending'
    check (status in ('pending', 'revoked', 'used', 'expired')),
  max_uses int not null default 1 check (max_uses > 0),
  used_count int not null default 0,
  expires_at timestamptz not null,
  revoked_at timestamptz,
  used_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists shop_invitations_shop_status_idx
  on public.shop_invitations(shop_id, status);
create index if not exists shop_invitations_token_idx
  on public.shop_invitations(token);

-- Public device keys published during the join flow so the administrator
-- can wrap the shop data key to the joining device. Public keys are not
-- secret and contain no plaintext business data.
alter table public.trusted_devices
  add column if not exists x25519_public_key text;
alter table public.trusted_devices
  add column if not exists ed25519_public_key text;

-- Wrapped shop data keys. Only the target device can decrypt these with its
-- own private key; the server only ever sees ciphertext.
create table if not exists public.key_wraps (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  from_device_id text not null,
  to_device_id text not null,
  wrapped_key text not null,
  created_at timestamptz not null default now()
);

create index if not exists key_wraps_shop_device_idx
  on public.key_wraps(shop_id, to_device_id);

-- Signaling payloads (SDP offers/answers/ICE). Business records and keys are
-- never placed here; connection metadata only.
create table if not exists public.sync_signals (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  from_device_id text not null,
  to_device_id text not null,
  signal_type text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists sync_signals_to_device_created_idx
  on public.sync_signals(shop_id, to_device_id, created_at);

alter table public.shop_invitations enable row level security;
alter table public.key_wraps enable row level security;
alter table public.sync_signals enable row level security;

-- Invitations are read through RPCs only; no direct table access.
drop policy if exists "invitations_select_shop_admin" on public.shop_invitations;
create policy "invitations_select_shop_admin" on public.shop_invitations
  for select using (public.is_shop_administrator(shop_id));

drop policy if exists "key_wraps_select_recipient" on public.key_wraps;
create policy "key_wraps_select_recipient" on public.key_wraps
  for select using (
    exists (
      select 1
      from public.trusted_devices d
      where d.device_id = to_device_id
        and d.user_id = auth.uid()
        and d.shop_id = key_wraps.shop_id
        and d.status = 'approved'
    )
    or public.is_shop_administrator(shop_id)
  );

drop policy if exists "signals_select_peer" on public.sync_signals;
create policy "signals_select_peer" on public.sync_signals
  for select using (
    exists (
      select 1
      from public.trusted_devices d
      where d.device_id = to_device_id
        and d.user_id = auth.uid()
        and d.shop_id = sync_signals.shop_id
        and d.status = 'approved'
    )
  );

-- Create a short-lived, single-use invitation. Returns (token, expires_at).
create or replace function public.create_shop_invitation(
  p_shop_id uuid,
  p_ttl_minutes int default 1440
)
returns table (token text, expires_at timestamptz)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_token text;
  v_expires timestamptz;
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Only the shop administrator can create invitations';
  end if;
  v_token := encode(gen_random_bytes(24), 'hex');
  v_expires := now() + (least(greatest(coalesce(p_ttl_minutes, 1440), 5), 10080) * interval '1 minute');
  insert into public.shop_invitations
    (shop_id, created_by, token, expires_at)
  values (p_shop_id, auth.uid(), v_token, v_expires);
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id, metadata)
  values (p_shop_id, auth.uid(), 'invitation.created', 'invitation', v_token,
          jsonb_build_object('expires_at', v_expires));
  return query select v_token, v_expires;
end;
$$;

create or replace function public.list_shop_invitations(p_shop_id uuid)
returns table (
  id uuid,
  status text,
  purpose text,
  created_at timestamptz,
  expires_at timestamptz,
  used_count int,
  max_uses int,
  revoked_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select i.id, i.status, i.purpose, i.created_at, i.expires_at,
         i.used_count, i.max_uses, i.revoked_at
  from public.shop_invitations i
  where i.shop_id = p_shop_id
    and public.is_shop_administrator(p_shop_id)
  order by i.created_at desc;
$$;

create or replace function public.revoke_shop_invitation(
  p_shop_id uuid,
  p_invitation_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Access denied';
  end if;
  update public.shop_invitations
  set status = 'revoked', revoked_at = now()
  where id = p_invitation_id and shop_id = p_shop_id and status = 'pending';
  if not found then
    raise exception 'Invitation not found or already redeemed';
  end if;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (p_shop_id, auth.uid(), 'invitation.revoked', 'invitation',
          p_invitation_id::text);
end;
$$;

-- Redeem an invitation. Creates the active membership and marks the token used
-- atomically. Idempotent for an already-active member of the same shop.
create or replace function public.redeem_shop_invitation(p_token text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inv public.shop_invitations%rowtype;
begin
  if coalesce(p_token, '') = '' then
    raise exception 'Invitation token is required';
  end if;
  select * into v_inv
  from public.shop_invitations
  where token = p_token
  for update;
  if v_inv.id is null then
    raise exception 'Invitation not found';
  end if;
  if v_inv.status = 'revoked' or
     v_inv.status = 'used' and v_inv.used_count >= v_inv.max_uses then
    raise exception 'Invitation is no longer valid';
  end if;
  if v_inv.status = 'expired' or v_inv.expires_at < now() then
    update public.shop_invitations set status = 'expired' where id = v_inv.id;
    raise exception 'Invitation has expired';
  end if;
  insert into public.shop_memberships
    (shop_id, user_id, role, status, granted_by)
  values (v_inv.shop_id, auth.uid(), 'member', 'active', v_inv.created_by)
  on conflict (shop_id, user_id) do nothing;
  update public.shop_invitations
  set status = 'used',
      used_count = used_count + 1,
      used_at = now()
  where id = v_inv.id;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (v_inv.shop_id, auth.uid(), 'invitation.redeemed', 'invitation',
          v_inv.token);
  return v_inv.shop_id;
end;
$$;

-- Publish this device's public keys for the shop administrator.
create or replace function public.submit_device_public_keys(
  p_shop_id uuid,
  p_x25519_public_key text,
  p_ed25519_public_key text
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  update public.trusted_devices
  set x25519_public_key = p_x25519_public_key,
      ed25519_public_key = p_ed25519_public_key
  where shop_id = p_shop_id
    and user_id = auth.uid()
    and device_id = (select device_id from public.trusted_devices
                     where shop_id = p_shop_id and user_id = auth.uid()
                     order by created_at desc limit 1);
end;
$$;

-- Retrieve public keys for a device (administrator or the device owner).
create or replace function public.get_device_public_keys(
  p_shop_id uuid,
  p_device_public_id text
)
returns table (x25519_public_key text, ed25519_public_key text)
language sql
stable
security definer
set search_path = public
as $$
  select d.x25519_public_key, d.ed25519_public_key
  from public.trusted_devices d
  where d.shop_id = p_shop_id
    and d.device_id = p_device_public_id
    and d.status = 'approved'
    and (
      d.user_id = auth.uid()
      or public.is_shop_administrator(p_shop_id)
    );
$$;

-- Publish a wrapped shop data key to a specific approved device.
create or replace function public.publish_key_wrap(
  p_shop_id uuid,
  p_to_device_id text,
  p_wrapped_key text
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_recipient public.trusted_devices%rowtype;
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Only the shop administrator can wrap keys';
  end if;
  select * into v_recipient
  from public.trusted_devices
  where shop_id = p_shop_id
    and device_id = p_to_device_id
    and status = 'approved';
  if v_recipient.id is null then
    raise exception 'Recipient device is not approved';
  end if;
  insert into public.key_wraps
    (shop_id, from_device_id, to_device_id, wrapped_key)
  values (p_shop_id, auth.uid()::text, p_to_device_id, p_wrapped_key);
end;
$$;

create or replace function public.fetch_my_key_wraps(p_shop_id uuid)
returns table (
  id uuid,
  from_device_id text,
  to_device_id text,
  wrapped_key text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select k.id, k.from_device_id, k.to_device_id, k.wrapped_key, k.created_at
  from public.key_wraps k
  join public.trusted_devices d
    on d.device_id = k.to_device_id
   and d.shop_id = k.shop_id
   and d.user_id = auth.uid()
   and d.status = 'approved'
  where k.shop_id = p_shop_id
  order by k.created_at desc;
$$;

-- Send a signaling message to an approved peer device.
create or replace function public.send_sync_signal(
  p_shop_id uuid,
  p_to_device_id text,
  p_signal_type text,
  p_payload jsonb
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_from_device text;
  v_recipient public.trusted_devices%rowtype;
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  select device_id into v_from_device
  from public.trusted_devices
  where shop_id = p_shop_id and user_id = auth.uid()
  order by created_at desc limit 1;
  select * into v_recipient
  from public.trusted_devices
  where shop_id = p_shop_id
    and device_id = p_to_device_id
    and status = 'approved';
  if v_recipient.id is null then
    raise exception 'Recipient device is not approved';
  end if;
  insert into public.sync_signals
    (shop_id, from_device_id, to_device_id, signal_type, payload)
  values (p_shop_id, coalesce(v_from_device, auth.uid()::text),
          p_to_device_id, p_signal_type, coalesce(p_payload, '{}'::jsonb));
end;
$$;

revoke all on function public.create_shop_invitation(uuid, int) from public, anon;
revoke all on function public.list_shop_invitations(uuid) from public, anon;
revoke all on function public.revoke_shop_invitation(uuid, uuid) from public, anon;
revoke all on function public.redeem_shop_invitation(text) from public, anon;
revoke all on function public.submit_device_public_keys(uuid, text, text) from public, anon;
revoke all on function public.get_device_public_keys(uuid, text) from public, anon;
revoke all on function public.publish_key_wrap(uuid, text, text) from public, anon;
revoke all on function public.fetch_my_key_wraps(uuid) from public, anon;
revoke all on function public.send_sync_signal(uuid, text, text, jsonb) from public, anon;

grant execute on function public.create_shop_invitation(uuid, int) to authenticated;
grant execute on function public.list_shop_invitations(uuid) to authenticated;
grant execute on function public.revoke_shop_invitation(uuid, uuid) to authenticated;
grant execute on function public.redeem_shop_invitation(text) to authenticated;
grant execute on function public.submit_device_public_keys(uuid, text, text) to authenticated;
grant execute on function public.get_device_public_keys(uuid, text) to authenticated;
grant execute on function public.publish_key_wrap(uuid, text, text) to authenticated;
grant execute on function public.fetch_my_key_wraps(uuid) to authenticated;
grant execute on function public.send_sync_signal(uuid, text, text, jsonb) to authenticated;

revoke all on public.shop_invitations, public.key_wraps, public.sync_signals
  from anon, authenticated;
grant select on public.shop_invitations to authenticated;
grant select on public.key_wraps to authenticated;
grant select on public.sync_signals to authenticated;

-- Realtime for signaling.
alter table public.sync_signals replica identity full;
do $$
declare
  t text;
begin
  foreach t in array array['public.sync_signals']
  loop
    begin
      execute format('alter publication supabase_realtime add table %s', t);
    exception when duplicate_object then
      null;
    end;
  end loop;
end;
$$;

commit;
