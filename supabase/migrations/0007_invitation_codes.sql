begin;

-- Phase 7: short 6-digit invitation codes for manual entry, in addition to
-- the high-entropy token carried in the QR payload. The token remains the
-- secure path; the code is a convenience for typing on a shared phone.

alter table public.shop_invitations
  add column if not exists code text;

-- Track failed code-redemption attempts to blunt brute force on the
-- intentionally short numeric code. Only the redeem function reads/writes
-- this table.
create table if not exists public.invitation_redeem_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  attempted_at timestamptz not null default now()
);

create index if not exists invitation_redeem_attempts_user_idx
  on public.invitation_redeem_attempts(user_id, attempted_at);

alter table public.invitation_redeem_attempts enable row level security;

-- create_shop_invitation now returns (token, code, expires_at).
drop function if exists public.create_shop_invitation(uuid, int);

create function public.create_shop_invitation(
  p_shop_id uuid,
  p_ttl_minutes int default 1440
)
returns table (token text, code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_token text;
  v_code text;
  v_expires timestamptz;
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Only the shop administrator can create invitations';
  end if;
  v_token := encode(gen_random_bytes(24), 'hex');
  v_expires := now() + (least(greatest(coalesce(p_ttl_minutes, 1440), 5), 10080) * interval '1 minute');
  loop
    v_code := lpad((floor(random() * 1000000))::int::text, 6, '0');
    exit when not exists (
      select 1 from public.shop_invitations
      where code = v_code
        and status in ('pending', 'used')
        and expires_at > now() - interval '7 days'
    );
  end loop;
  insert into public.shop_invitations
    (shop_id, created_by, token, code, expires_at)
  values (p_shop_id, auth.uid(), v_token, v_code, v_expires);
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id, metadata)
  values (p_shop_id, auth.uid(), 'invitation.created', 'invitation', v_token,
          jsonb_build_object('expires_at', v_expires));
  return query select v_token, v_code, v_expires;
end;
$$;

revoke all on function public.create_shop_invitation(uuid, int) from public, anon;
grant execute on function public.create_shop_invitation(uuid, int) to authenticated;

-- Redeem by the 6-digit code.
create or replace function public.redeem_shop_invitation_by_code(p_code text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inv public.shop_invitations%rowtype;
  v_attempts int;
begin
  if coalesce(p_code, '') = '' or p_code !~ '^[0-9]{6}$' then
    raise exception 'Enter the 6-digit invitation code';
  end if;

  delete from public.invitation_redeem_attempts
  where attempted_at < now() - interval '15 minutes';

  select count(*) into v_attempts
  from public.invitation_redeem_attempts
  where user_id = auth.uid();
  if v_attempts >= 5 then
    raise exception 'Too many attempts. Wait a few minutes and try again.';
  end if;

  select * into v_inv
  from public.shop_invitations
  where code = p_code
  for update;

  if v_inv.id is null then
    insert into public.invitation_redeem_attempts (user_id) values (auth.uid());
    raise exception 'Invitation not found';
  end if;

  if v_inv.status = 'revoked'
     or (v_inv.status = 'used' and v_inv.used_count >= v_inv.max_uses) then
    insert into public.invitation_redeem_attempts (user_id) values (auth.uid());
    raise exception 'Invitation is no longer valid';
  end if;

  if v_inv.status = 'expired' or v_inv.expires_at < now() then
    update public.shop_invitations set status = 'expired' where id = v_inv.id;
    insert into public.invitation_redeem_attempts (user_id) values (auth.uid());
    raise exception 'Invitation has expired';
  end if;

  insert into public.shop_memberships
    (shop_id, user_id, role, status, granted_by)
  values (v_inv.shop_id, auth.uid(), 'member', 'active', v_inv.created_by)
  on conflict (shop_id, user_id) do nothing;

  update public.shop_invitations
  set status = 'used', used_count = used_count + 1, used_at = now()
  where id = v_inv.id;

  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (v_inv.shop_id, auth.uid(), 'invitation.redeemed', 'invitation',
          v_inv.token);

  return v_inv.shop_id;
end;
$$;

revoke all on function public.redeem_shop_invitation_by_code(text)
  from public, anon;
grant execute on function public.redeem_shop_invitation_by_code(text)
  to authenticated;

-- Include the code in the administrator's invitation list.
drop function if exists public.list_shop_invitations(uuid);

create function public.list_shop_invitations(p_shop_id uuid)
returns table (
  id uuid,
  code text,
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
  select i.id, i.code,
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

commit;
