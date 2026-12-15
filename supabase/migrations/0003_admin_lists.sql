begin;

-- Phase 4 completion: administrator member/device listing.
-- The membership/device tables and mutation RPCs already exist from 0002.
-- These functions expose read-only administrator views of the shop roster.

create or replace function public.list_shop_members(p_shop_id uuid)
returns table (
  user_id uuid,
  role text,
  status text,
  granted_by uuid,
  created_at timestamptz,
  revoked_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select m.user_id, m.role, m.status, m.granted_by, m.created_at, m.revoked_at
  from public.shop_memberships m
  where m.shop_id = p_shop_id
    and public.is_shop_administrator(p_shop_id)
  order by m.created_at;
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
    and public.is_shop_administrator(p_shop_id)
  order by d.created_at;
$$;

revoke all on function public.list_shop_members(uuid) from public, anon;
revoke all on function public.list_shop_devices(uuid) from public, anon;
grant execute on function public.list_shop_members(uuid) to authenticated;
grant execute on function public.list_shop_devices(uuid) to authenticated;

commit;
