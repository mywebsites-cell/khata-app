begin;

-- Automatically trust the first administrator device so a new shop can
-- bootstrap its encryption key. Further devices still require approval.
create or replace function public.register_trusted_device(
  p_shop_id uuid,
  p_device_id text,
  p_display_name text default null,
  p_platform text default null,
  p_app_version text default null
) returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id uuid;
  v_status text;
begin
  if coalesce(p_device_id, '') = '' then
    raise exception 'Device identifier is required';
  end if;
  if length(p_device_id) > 128 then
    raise exception 'Device identifier is invalid';
  end if;
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;

  v_status := case
    when public.is_shop_administrator(p_shop_id)
      and not exists (
        select 1 from public.trusted_devices
        where shop_id = p_shop_id and status = 'approved'
      )
    then 'approved'
    else 'pending'
  end;

  insert into public.trusted_devices as existing_device
    (shop_id, user_id, device_id, display_name, platform, app_version,
     status, approved_by, approved_at, created_at, last_seen_at)
  values
    (p_shop_id, auth.uid(), p_device_id, p_display_name, p_platform,
     p_app_version, v_status,
     case when v_status = 'approved' then auth.uid() else null end,
     case when v_status = 'approved' then now() else null end,
     now(), now())
  on conflict (shop_id, device_id)
  do update set
    display_name = excluded.display_name,
    platform = excluded.platform,
    app_version = excluded.app_version,
    last_seen_at = now()
  where existing_device.user_id = auth.uid()
  returning id into v_id;
  if v_id is null then
    raise exception 'Device identifier is already registered to another user';
  end if;

  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (p_shop_id, auth.uid(), 'device.registration_requested',
          'trusted_device', v_id::text);
  return v_id;
end;
$$;

drop function if exists public.submit_device_public_keys(uuid, text, text);

create or replace function public.submit_device_public_keys(
  p_shop_id uuid,
  p_device_id text,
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
  if coalesce(p_device_id, '') = ''
     or coalesce(p_x25519_public_key, '') = ''
     or coalesce(p_ed25519_public_key, '') = '' then
    raise exception 'Device public keys are required';
  end if;

  update public.trusted_devices
  set x25519_public_key = p_x25519_public_key,
      ed25519_public_key = p_ed25519_public_key
  where shop_id = p_shop_id
    and user_id = auth.uid()
    and device_id = p_device_id
    and status != 'revoked';

  if not found then
    raise exception 'Active device registration not found';
  end if;
end;
$$;

create or replace function public.list_shop_devices(p_shop_id uuid)
returns table (
  device_id uuid,
  owner_user_id uuid,
  device_public_id text,
  display_name text,
  platform text,
  app_version text,
  status text,
  created_at timestamptz,
  last_seen_at timestamptz,
  approved_at timestamptz,
  revoked_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select d.id, d.user_id, d.device_id, d.display_name, d.platform, d.app_version,
         d.status, d.created_at, d.last_seen_at, d.approved_at, d.revoked_at
  from public.trusted_devices d
  where d.shop_id = p_shop_id
    and public.has_active_shop_membership(p_shop_id)
    and (
      public.is_shop_administrator(p_shop_id)
      or d.user_id = auth.uid()
    )
  order by d.created_at;
$$;

revoke all on function public.register_trusted_device(uuid, text, text, text, text)
  from public, anon;
revoke all on function public.submit_device_public_keys(uuid, text, text, text)
  from public, anon;
revoke all on function public.list_shop_devices(uuid) from public, anon;
grant execute on function public.register_trusted_device(uuid, text, text, text, text)
  to authenticated;
grant execute on function public.submit_device_public_keys(uuid, text, text, text)
  to authenticated;
grant execute on function public.list_shop_devices(uuid) to authenticated;

drop function if exists public.list_shop_members(uuid);

create function public.list_shop_members(p_shop_id uuid)
returns table (
  user_id uuid,
  role text,
  status text,
  granted_by uuid,
  created_at timestamptz,
  revoked_at timestamptz,
  display_name text
)
language sql
stable
security definer
set search_path = public, auth
as $$
  select m.user_id, m.role, m.status, m.granted_by, m.created_at,
         m.revoked_at,
         coalesce(
           nullif(trim(u.raw_user_meta_data ->> 'full_name'), ''),
           left(m.user_id::text, 8)
         )
  from public.shop_memberships m
  left join auth.users u on u.id = m.user_id
  where m.shop_id = p_shop_id
    and public.is_shop_administrator(p_shop_id)
  order by m.created_at;
$$;

revoke all on function public.list_shop_members(uuid) from public, anon;
grant execute on function public.list_shop_members(uuid) to authenticated;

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
  select i.id,
         case
           when i.status = 'pending' and i.expires_at <= now() then 'expired'
           else i.status
         end,
         i.purpose, i.created_at, i.expires_at, i.used_count, i.max_uses,
         i.revoked_at
  from public.shop_invitations i
  where i.shop_id = p_shop_id
    and public.is_shop_administrator(p_shop_id)
  order by i.created_at desc;
$$;

revoke all on function public.list_shop_invitations(uuid) from public, anon;
grant execute on function public.list_shop_invitations(uuid) to authenticated;

drop function if exists public.send_sync_signal(uuid, text, text, jsonb);

create or replace function public.send_sync_signal(
  p_shop_id uuid,
  p_from_device_id text,
  p_to_device_id text,
  p_signal_type text,
  p_payload jsonb
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sender public.trusted_devices%rowtype;
  v_recipient public.trusted_devices%rowtype;
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if p_signal_type is null
     or p_signal_type not in ('offer', 'answer', 'ice') then
    raise exception 'Invalid synchronization signal type';
  end if;

  select * into v_sender
  from public.trusted_devices
  where shop_id = p_shop_id
    and device_id = p_from_device_id
    and user_id = auth.uid()
    and status = 'approved';
  if v_sender.id is null then
    raise exception 'Sender device is not approved';
  end if;

  select * into v_recipient
  from public.trusted_devices
  where shop_id = p_shop_id
    and device_id = p_to_device_id
    and status = 'approved';
  if v_recipient.id is null then
    raise exception 'Recipient device is not approved';
  end if;

  delete from public.sync_signals
  where created_at < now() - interval '24 hours';

  insert into public.sync_signals
    (shop_id, from_device_id, to_device_id, signal_type, payload)
  values
    (p_shop_id, p_from_device_id, p_to_device_id, p_signal_type,
     coalesce(p_payload, '{}'::jsonb));
end;
$$;

revoke all on function public.send_sync_signal(uuid, text, text, text, jsonb)
  from public, anon;
grant execute on function public.send_sync_signal(uuid, text, text, text, jsonb)
  to authenticated;

commit;
