begin;

create table if not exists public.shop_member_removal_requests (
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  requested_by uuid not null references auth.users(id),
  status text not null default 'pending'
    check (status in ('pending', 'completed')),
  requested_at timestamptz not null default now(),
  completed_at timestamptz,
  primary key (shop_id, user_id)
);

create table if not exists public.shop_member_removal_devices (
  shop_id uuid not null,
  user_id uuid not null,
  device_id text not null,
  synced_at timestamptz,
  snapshot_id uuid,
  generation bigint,
  sequence_vector jsonb not null default '{}'::jsonb
    check (jsonb_typeof(sequence_vector) = 'object'),
  primary key (shop_id, user_id, device_id),
  foreign key (shop_id, user_id)
    references public.shop_member_removal_requests(shop_id, user_id)
    on delete cascade
);

create or replace function public.prevent_completed_member_sync()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1
    from public.shop_member_removal_requests r
    where r.shop_id = new.shop_id
      and r.user_id = new.sender_user_id
      and r.status = 'completed'
      and not exists (
        select 1
        from public.shop_memberships m
        where m.shop_id = r.shop_id
          and m.user_id = r.user_id
          and m.status = 'active'
      )
  ) then
    raise exception 'Shop membership has been removed';
  end if;
  return new;
end;
$$;

drop trigger if exists sync_relay_events_member_removal_guard
  on public.sync_relay_events;
create trigger sync_relay_events_member_removal_guard
before insert or update on public.sync_relay_events
for each row execute function public.prevent_completed_member_sync();

drop trigger if exists shop_sync_snapshots_member_removal_guard
  on public.shop_sync_snapshots;
create trigger shop_sync_snapshots_member_removal_guard
before insert or update on public.shop_sync_snapshots
for each row execute function public.prevent_completed_member_sync();

alter table public.shop_member_removal_requests enable row level security;
alter table public.shop_member_removal_devices enable row level security;
revoke all on public.shop_member_removal_requests,
  public.shop_member_removal_devices from public, anon, authenticated;

create or replace function public.request_shop_member_removal(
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
    raise exception 'Only a shop administrator can remove a member';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'You cannot remove your own administrator account';
  end if;

  select * into v_membership
  from public.shop_memberships
  where shop_id = p_shop_id and user_id = p_user_id
  for update;
  if v_membership.id is null
     or v_membership.role <> 'member'
     or v_membership.status <> 'active' then
    raise exception 'Active shop member not found';
  end if;

  insert into public.shop_member_removal_requests
    (shop_id, user_id, requested_by, status, requested_at, completed_at)
  values (p_shop_id, p_user_id, auth.uid(), 'pending', now(), null)
  on conflict (shop_id, user_id) do update
    set requested_by = excluded.requested_by,
        status = 'pending',
        requested_at = now(),
        completed_at = null;

  delete from public.shop_member_removal_devices
  where shop_id = p_shop_id and user_id = p_user_id;

  insert into public.shop_member_removal_devices
    (shop_id, user_id, device_id)
  select d.shop_id, d.user_id, d.device_id
  from public.trusted_devices d
  where d.shop_id = p_shop_id
    and d.user_id = p_user_id
    and d.status = 'approved';

  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id)
  values (p_shop_id, auth.uid(), 'member.removal_requested',
          'user', p_user_id::text);
end;
$$;

create or replace function public.get_shop_member_access_state(
  p_shop_id uuid
) returns text
language sql
stable
security definer
set search_path = public
as $$
  select case
    when m.status <> 'active' then 'revoked'
    when r.status = 'pending' then 'removal_pending'
    else 'active'
  end
  from public.shop_memberships m
  left join public.shop_member_removal_requests r
    on r.shop_id = m.shop_id and r.user_id = m.user_id
  where m.shop_id = p_shop_id and m.user_id = auth.uid()
  union all
  select 'revoked'
  where not exists (
    select 1 from public.shop_memberships m
    where m.shop_id = p_shop_id and m.user_id = auth.uid()
  )
  limit 1;
$$;

create or replace function public.acknowledge_shop_member_removal_sync(
  p_shop_id uuid,
  p_device_id text
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_snapshot public.shop_sync_snapshots%rowtype;
begin
  if not exists (
    select 1 from public.shop_member_removal_requests r
    where r.shop_id = p_shop_id
      and r.user_id = auth.uid()
      and r.status = 'pending'
  ) then
    raise exception 'No pending removal request was found';
  end if;
  if not exists (
    select 1 from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.user_id = auth.uid()
      and d.device_id = p_device_id
      and d.status = 'approved'
  ) then
    raise exception 'This device is not approved for the shop';
  end if;

  insert into public.shop_member_removal_devices
    (shop_id, user_id, device_id)
  values (p_shop_id, auth.uid(), p_device_id)
  on conflict (shop_id, user_id, device_id) do nothing;

  select * into v_snapshot
  from public.shop_sync_snapshots
  where shop_id = p_shop_id;

  if exists (
    select 1
    from public.sync_relay_events e
    where e.shop_id = p_shop_id
      and e.sender_device_id = p_device_id
      and e.event_sequence > coalesce(
        (v_snapshot.sequence_vector ->> p_device_id)::bigint, 0
      )
  ) then
    raise exception 'This device still has changes waiting to reach the shop snapshot';
  end if;

  update public.shop_member_removal_devices
  set synced_at = now(),
      snapshot_id = v_snapshot.snapshot_id,
      generation = v_snapshot.generation,
      sequence_vector = coalesce(v_snapshot.sequence_vector, '{}'::jsonb)
  where shop_id = p_shop_id
    and user_id = auth.uid()
    and device_id = p_device_id;
end;
$$;

create or replace function public.finalize_shop_member_removal(
  p_shop_id uuid,
  p_user_id uuid
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_snapshot public.shop_sync_snapshots%rowtype;
begin
  if not public.is_shop_administrator(p_shop_id) then
    raise exception 'Only a shop administrator can remove a member';
  end if;
  if p_user_id = auth.uid() then
    raise exception 'You cannot remove your own administrator account';
  end if;

  perform 1
  from public.shop_member_removal_requests
  where shop_id = p_shop_id and user_id = p_user_id and status = 'pending'
  for update;
  if not found then
    raise exception 'No pending removal request was found';
  end if;

  perform pg_advisory_xact_lock(hashtext(p_shop_id::text)::bigint);

  if exists (
    select 1
    from public.trusted_devices d
    left join public.shop_member_removal_devices rd
      on rd.shop_id = d.shop_id
      and rd.user_id = d.user_id
      and rd.device_id = d.device_id
    where d.shop_id = p_shop_id
      and d.user_id = p_user_id
      and d.status = 'approved'
      and rd.synced_at is null
  ) then
    raise exception 'Waiting for every member device to sync';
  end if;

  select * into v_snapshot
  from public.shop_sync_snapshots
  where shop_id = p_shop_id
  for update;

  if v_snapshot.shop_id is not null then
    if exists (
      select 1
      from public.shop_member_removal_devices rd
      cross join lateral jsonb_each(rd.sequence_vector) vector_entry
      where rd.shop_id = p_shop_id
        and rd.user_id = p_user_id
        and coalesce(
          (v_snapshot.sequence_vector ->> vector_entry.key)::bigint, 0
        ) < (vector_entry.value::text)::bigint
    ) then
      raise exception 'The latest member changes are not in the shop snapshot yet';
    end if;

    if not exists (
      select 1
      from public.shop_sync_snapshot_receipts receipt
      join public.trusted_devices owner_device
        on owner_device.shop_id = receipt.shop_id
        and owner_device.device_id = receipt.device_id
      where receipt.shop_id = p_shop_id
        and receipt.snapshot_id = v_snapshot.snapshot_id
        and receipt.generation = v_snapshot.generation
        and owner_device.user_id = auth.uid()
        and owner_device.status = 'approved'
    ) then
      raise exception 'Sync the latest shop data on the owner device first';
    end if;
  end if;

  if exists (
    select 1
    from public.sync_relay_events e
    where e.shop_id = p_shop_id
      and e.sender_user_id = p_user_id
      and e.event_sequence > coalesce(
        (v_snapshot.sequence_vector ->> e.sender_device_id)::bigint, 0
      )
  ) then
    raise exception 'The latest member changes are not in the shop snapshot yet';
  end if;

  perform public.revoke_shop_member(p_shop_id, p_user_id);

  update public.shop_member_removal_requests
  set status = 'completed', completed_at = now()
  where shop_id = p_shop_id and user_id = p_user_id;
end;
$$;

drop function if exists public.list_shop_members(uuid);
create function public.list_shop_members(p_shop_id uuid)
returns table (
  user_id uuid,
  role text,
  status text,
  granted_by uuid,
  created_at timestamptz,
  revoked_at timestamptz,
  display_name text,
  removal_pending boolean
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
         ),
         coalesce(r.status = 'pending', false)
  from public.shop_memberships m
  left join auth.users u on u.id = m.user_id
  left join public.shop_member_removal_requests r
    on r.shop_id = m.shop_id and r.user_id = m.user_id
  where m.shop_id = p_shop_id
    and public.is_shop_administrator(p_shop_id)
  order by m.created_at;
$$;

revoke all on function public.request_shop_member_removal(uuid, uuid)
  from public, anon;
revoke all on function public.get_shop_member_access_state(uuid)
  from public, anon;
revoke all on function public.acknowledge_shop_member_removal_sync(uuid, text)
  from public, anon;
revoke all on function public.finalize_shop_member_removal(uuid, uuid)
  from public, anon;
revoke all on function public.prevent_completed_member_sync()
  from public, anon, authenticated;
revoke all on function public.revoke_shop_member(uuid, uuid)
  from public, anon, authenticated;
revoke all on function public.list_shop_members(uuid) from public, anon;

grant execute on function public.request_shop_member_removal(uuid, uuid)
  to authenticated;
grant execute on function public.get_shop_member_access_state(uuid)
  to authenticated;
grant execute on function public.acknowledge_shop_member_removal_sync(uuid, text)
  to authenticated;
grant execute on function public.finalize_shop_member_removal(uuid, uuid)
  to authenticated;
grant execute on function public.list_shop_members(uuid) to authenticated;

commit;
