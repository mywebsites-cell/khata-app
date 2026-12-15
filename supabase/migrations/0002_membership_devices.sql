begin;

create table if not exists public.shop_memberships (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member'
    check (role in ('administrator', 'member')),
  status text not null default 'active'
    check (status in ('invited', 'active', 'suspended', 'revoked')),
  granted_by uuid references auth.users(id),
  revoked_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  revoked_at timestamptz,
  unique (shop_id, user_id)
);

create index if not exists shop_memberships_user_status_idx
  on public.shop_memberships(user_id, status);
create index if not exists shop_memberships_shop_status_idx
  on public.shop_memberships(shop_id, status);

create table if not exists public.trusted_devices (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  device_id text not null,
  display_name text,
  platform text,
  app_version text,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'revoked')),
  approved_by uuid references auth.users(id),
  revoked_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  approved_at timestamptz,
  revoked_at timestamptz,
  last_seen_at timestamptz,
  unique (shop_id, device_id)
);

create index if not exists trusted_devices_user_idx
  on public.trusted_devices(user_id, status);
create index if not exists trusted_devices_shop_status_idx
  on public.trusted_devices(shop_id, status);

create table if not exists public.security_audit_events (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  actor_user_id uuid references auth.users(id),
  action text not null,
  target_type text,
  target_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists security_audit_shop_created_idx
  on public.security_audit_events(shop_id, created_at desc);

insert into public.shop_memberships
  (shop_id, user_id, role, status, granted_by)
select s.id, s.id, 'administrator', 'active', s.id
from public.shops s
on conflict (shop_id, user_id) do nothing;

create or replace function public.has_active_shop_membership(p_shop_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.shop_memberships m
    where m.shop_id = p_shop_id
      and m.user_id = auth.uid()
      and m.status = 'active'
  );
$$;

create or replace function public.is_shop_administrator(p_shop_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.shop_memberships m
    where m.shop_id = p_shop_id
      and m.user_id = auth.uid()
      and m.status = 'active'
      and m.role = 'administrator'
  );
$$;

alter table public.shop_memberships enable row level security;
alter table public.trusted_devices enable row level security;
alter table public.security_audit_events enable row level security;

drop policy if exists "memberships_select_own" on public.shop_memberships;
create policy "memberships_select_own" on public.shop_memberships
  for select using (
    user_id = auth.uid()
    or public.is_shop_administrator(shop_id)
  );

drop policy if exists "memberships_admin_update" on public.shop_memberships;
create policy "memberships_admin_update" on public.shop_memberships
  for update using (public.is_shop_administrator(shop_id))
  with check (public.is_shop_administrator(shop_id));

drop policy if exists "devices_select_authorized" on public.trusted_devices;
create policy "devices_select_authorized" on public.trusted_devices
  for select using (
    user_id = auth.uid()
    or public.is_shop_administrator(shop_id)
  );

drop policy if exists "devices_admin_update" on public.trusted_devices;
create policy "devices_admin_update" on public.trusted_devices
  for update using (public.is_shop_administrator(shop_id))
  with check (public.is_shop_administrator(shop_id));

drop policy if exists "audit_select_administrator" on public.security_audit_events;
create policy "audit_select_administrator" on public.security_audit_events
  for select using (public.is_shop_administrator(shop_id));

drop policy if exists "shops_select_own" on public.shops;
create policy "shops_select_member" on public.shops
  for select using (public.has_active_shop_membership(id));

drop policy if exists "shops_update_own" on public.shops;
create policy "shops_update_administrator" on public.shops
  for update using (public.is_shop_administrator(id))
  with check (public.is_shop_administrator(id));

drop policy if exists "customers_select_own" on public.customers;
create policy "customers_select_member" on public.customers
  for select using (public.has_active_shop_membership(shop_id));

drop policy if exists "customers_insert_own" on public.customers;
create policy "customers_insert_member" on public.customers
  for insert with check (public.has_active_shop_membership(shop_id));

drop policy if exists "customers_update_own" on public.customers;
create policy "customers_update_member" on public.customers
  for update using (public.has_active_shop_membership(shop_id))
  with check (public.has_active_shop_membership(shop_id));

drop policy if exists "customers_delete_own" on public.customers;
create policy "customers_delete_member" on public.customers
  for delete using (public.has_active_shop_membership(shop_id));

drop policy if exists "entries_select_own" on public.entries;
create policy "entries_select_member" on public.entries
  for select using (public.has_active_shop_membership(shop_id));

create or replace function public.list_my_shops()
returns table (
  shop_id uuid,
  shop_name text,
  role text,
  membership_status text
)
language sql
stable
security definer
set search_path = public
as $$
  select s.id, s.shop_name, m.role, m.status
  from public.shop_memberships m
  join public.shops s on s.id = m.shop_id
  where m.user_id = auth.uid()
    and m.status = 'active'
  order by s.shop_name;
$$;

create or replace function public.create_my_shop(p_shop_name text default 'My Shop Khata')
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_shop_id uuid := auth.uid();
begin
  if v_shop_id is null then
    raise exception 'Authentication required';
  end if;
  insert into public.shops (id, shop_name)
  values (v_shop_id, coalesce(nullif(trim(p_shop_name), ''), 'My Shop Khata'))
  on conflict (id) do update
  set shop_name = excluded.shop_name,
      updated_at = now();
  insert into public.shop_memberships
    (shop_id, user_id, role, status, granted_by)
  values
    (v_shop_id, auth.uid(), 'administrator', 'active', auth.uid())
  on conflict (shop_id, user_id) do update
  set role = 'administrator',
      status = 'active',
      granted_by = auth.uid(),
      revoked_by = null,
      revoked_at = null,
      updated_at = now();
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (v_shop_id, auth.uid(), 'shop.created', 'shop', v_shop_id::text);
  return v_shop_id;
end;
$$;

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
begin
  if coalesce(p_device_id, '') = '' then
    raise exception 'Device identifier is required';
  end if;
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  insert into public.trusted_devices
    (shop_id, user_id, device_id, display_name, platform, app_version,
     status, created_at, last_seen_at)
  values
    (p_shop_id, auth.uid(), p_device_id, p_display_name, p_platform,
     p_app_version, 'pending', now(), now())
  on conflict (shop_id, device_id)
  do update set
    user_id = excluded.user_id,
    display_name = excluded.display_name,
    platform = excluded.platform,
    app_version = excluded.app_version,
    last_seen_at = now()
  returning id into v_id;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (p_shop_id, auth.uid(), 'device.registration_requested',
          'trusted_device', v_id::text);
  return v_id;
end;
$$;

create or replace function public.approve_trusted_device(
  p_device_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_device public.trusted_devices%rowtype;
begin
  select * into v_device
  from public.trusted_devices
  where id = p_device_id
  for update;
  if v_device.id is null or not public.is_shop_administrator(v_device.shop_id) then
    raise exception 'Device not found or access denied';
  end if;
  update public.trusted_devices
  set status = 'approved',
      approved_by = auth.uid(),
      approved_at = now(),
      revoked_by = null,
      revoked_at = null,
      last_seen_at = now()
  where id = p_device_id;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (v_device.shop_id, auth.uid(), 'device.approved',
          'trusted_device', p_device_id::text);
end;
$$;

create or replace function public.revoke_trusted_device(
  p_device_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_device public.trusted_devices%rowtype;
begin
  select * into v_device
  from public.trusted_devices
  where id = p_device_id
  for update;
  if v_device.id is null or not public.is_shop_administrator(v_device.shop_id) then
    raise exception 'Device not found or access denied';
  end if;
  update public.trusted_devices
  set status = 'revoked',
      revoked_by = auth.uid(),
      revoked_at = now()
  where id = p_device_id;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (v_device.shop_id, auth.uid(), 'device.revoked',
          'trusted_device', p_device_id::text);
end;
$$;

create or replace function public.revoke_shop_member(
  p_shop_id uuid,
  p_user_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_membership public.shop_memberships%rowtype;
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Access denied';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'Administrator cannot revoke their own membership';
  end if;
  select * into v_membership
  from public.shop_memberships
  where shop_id = p_shop_id
    and user_id = p_user_id
  for update;
  if v_membership.id is null then
    raise exception 'Membership not found';
  end if;
  update public.shop_memberships
  set status = 'revoked',
      revoked_by = auth.uid(),
      revoked_at = now(),
      updated_at = now()
  where id = v_membership.id;
  update public.trusted_devices
  set status = 'revoked',
      revoked_by = auth.uid(),
      revoked_at = now()
  where shop_id = p_shop_id
    and user_id = p_user_id;
  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (p_shop_id, auth.uid(), 'member.revoked',
          'user', p_user_id::text);
end;
$$;

-- Update the existing balance RPCs so every member can operate, but only
-- active members can reach a shop and only the signed-in session is credited.
create or replace function public.record_entry(
  p_customer_id uuid,
  p_type text,
  p_amount numeric,
  p_note text default null,
  p_receipt_url text default null,
  p_created_by text default null
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_shop_id uuid;
  v_delta numeric;
begin
  if p_type not in ('due', 'paid') then raise exception 'Invalid entry type'; end if;
  if p_amount is null or p_amount <= 0 then raise exception 'Invalid amount'; end if;
  select shop_id into v_shop_id
  from public.customers
  where id = p_customer_id
    and public.has_active_shop_membership(shop_id);
  if v_shop_id is null then raise exception 'Customer not found or access denied'; end if;
  v_delta := case when p_type = 'paid' then -p_amount else p_amount end;
  insert into public.entries
    (id, shop_id, customer_id, type, amount, note, receipt_url, created_by)
  values
    (gen_random_uuid(), v_shop_id, p_customer_id, p_type, p_amount, p_note,
     p_receipt_url, coalesce(p_created_by, auth.uid()::text));
  update public.customers
  set balance = balance + v_delta, updated_at = now()
  where id = p_customer_id;
end;
$$;

create or replace function public.delete_entry(p_entry_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_entry public.entries%rowtype;
  v_delta numeric;
begin
  select * into v_entry
  from public.entries
  where id = p_entry_id
    and public.has_active_shop_membership(shop_id)
  for update;
  if v_entry.id is null then raise exception 'Entry not found or access denied'; end if;
  v_delta := case when v_entry.type = 'paid' then v_entry.amount else -v_entry.amount end;
  delete from public.entries where id = p_entry_id;
  update public.customers
  set balance = balance + v_delta, updated_at = now()
  where id = v_entry.customer_id;
end;
$$;

revoke all on function public.has_active_shop_membership(uuid) from public, anon;
revoke all on function public.is_shop_administrator(uuid) from public, anon;
grant execute on function public.has_active_shop_membership(uuid) to authenticated;
grant execute on function public.is_shop_administrator(uuid) to authenticated;
grant execute on function public.list_my_shops() to authenticated;
grant execute on function public.create_my_shop(text) to authenticated;
grant execute on function public.register_trusted_device(uuid, text, text, text, text) to authenticated;
grant execute on function public.approve_trusted_device(uuid) to authenticated;
grant execute on function public.revoke_trusted_device(uuid) to authenticated;
grant execute on function public.revoke_shop_member(uuid, uuid) to authenticated;

revoke all on public.shop_memberships, public.trusted_devices, public.security_audit_events
  from anon, authenticated;
grant select on public.shop_memberships, public.trusted_devices to authenticated;
grant update on public.trusted_devices to authenticated;
grant select on public.security_audit_events to authenticated;

commit;
