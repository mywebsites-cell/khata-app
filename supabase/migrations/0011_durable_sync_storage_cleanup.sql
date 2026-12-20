begin;

create table if not exists public.sync_relay_storage_cleanup (
  cleanup_id bigint generated always as identity primary key,
  shop_id uuid not null references public.shops(id) on delete cascade,
  object_prefix text not null,
  created_at timestamptz not null default now(),
  available_at timestamptz not null default now(),
  lease_device_id text,
  lease_until timestamptz,
  attempt_count integer not null default 0 check (attempt_count >= 0),
  unique (shop_id, object_prefix),
  check (
    object_prefix like shop_id::text || '/%'
    and object_prefix !~ '(^|/)\.\.?(/|$)'
  )
);

create index if not exists sync_relay_storage_cleanup_ready_idx
  on public.sync_relay_storage_cleanup(shop_id, available_at, lease_until, cleanup_id);

alter table public.sync_relay_storage_cleanup enable row level security;
revoke all on public.sync_relay_storage_cleanup from public, anon, authenticated;

create or replace function public.enqueue_replaced_snapshot_cleanup()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if old.snapshot_id is distinct from new.snapshot_id then
    insert into public.sync_relay_storage_cleanup(shop_id, object_prefix)
    values (
      old.shop_id,
      old.shop_id::text || '/snapshots/' || old.snapshot_id::text
    )
    on conflict (shop_id, object_prefix) do nothing;
  end if;
  return new;
end;
$$;

drop trigger if exists shop_sync_snapshot_cleanup_old_files
  on public.shop_sync_snapshots;
create trigger shop_sync_snapshot_cleanup_old_files
  after update of snapshot_id on public.shop_sync_snapshots
  for each row execute function public.enqueue_replaced_snapshot_cleanup();

drop function if exists public.acknowledge_shop_sync_snapshot(uuid, text, uuid, bigint);
create function public.acknowledge_shop_sync_snapshot(
  p_shop_id uuid,
  p_device_id text,
  p_snapshot_id uuid,
  p_generation bigint
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_snapshot public.shop_sync_snapshots%rowtype;
  v_pruned_event_ids text[];
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if not exists (
    select 1 from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.device_id = p_device_id
      and d.user_id = auth.uid()
      and d.status = 'approved'
  ) then
    raise exception 'Receiving device is not approved';
  end if;
  perform pg_advisory_xact_lock(hashtext(p_shop_id::text)::bigint);
  select * into v_snapshot
  from public.shop_sync_snapshots s
  where s.shop_id = p_shop_id
    and s.snapshot_id = p_snapshot_id
    and s.generation = p_generation;
  if not found then
    raise exception 'Shop snapshot has changed; fetch it again';
  end if;

  insert into public.shop_sync_snapshot_receipts (
    shop_id, snapshot_id, device_id, generation
  ) values (p_shop_id, p_snapshot_id, p_device_id, p_generation)
  on conflict (shop_id, snapshot_id, device_id)
  do update set generation = excluded.generation, applied_at = now();
  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;

  if not exists (
    select 1
    from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.status = 'approved'
      and coalesce(d.last_seen_at, d.created_at) >= now() - interval '15 days'
      and not exists (
        select 1
        from public.shop_sync_snapshot_receipts receipt
        where receipt.shop_id = p_shop_id
          and receipt.snapshot_id = p_snapshot_id
          and receipt.device_id = d.device_id
          and receipt.generation = p_generation
      )
  ) then
    with pruned as (
      delete from public.sync_relay_events e
      where e.shop_id = p_shop_id
        and e.event_sequence <= coalesce(
          (v_snapshot.sequence_vector ->> e.sender_device_id)::bigint, 0
        )
      returning e.event_id
    )
    select coalesce(array_agg(pruned.event_id), array[]::text[])
    into v_pruned_event_ids
    from pruned;
    insert into public.sync_relay_storage_cleanup(shop_id, object_prefix)
    select p_shop_id, p_shop_id::text || '/' || event_id
    from unnest(v_pruned_event_ids) as pruned(event_id)
    on conflict (shop_id, object_prefix) do nothing;
  else
    v_pruned_event_ids := array[]::text[];
  end if;

  return jsonb_build_object(
    'pruned_event_ids', to_jsonb(v_pruned_event_ids)
  );
end;
$$;

create or replace function public.claim_sync_relay_storage_cleanup(
  p_shop_id uuid,
  p_device_id text
) returns table (
  cleanup_id bigint,
  object_prefix text
)
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if not exists (
    select 1 from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.device_id = p_device_id
      and d.user_id = auth.uid()
      and d.status = 'approved'
  ) then
    raise exception 'Cleanup device is not approved';
  end if;

  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;

  return query
  with next_job as (
    select queue.cleanup_id
    from public.sync_relay_storage_cleanup queue
    where queue.shop_id = p_shop_id
      and queue.available_at <= now()
      and (queue.lease_until is null or queue.lease_until <= now())
    order by queue.created_at, queue.cleanup_id
    for update skip locked
    limit 1
  ),
  claimed as (
    update public.sync_relay_storage_cleanup queue
    set lease_device_id = p_device_id,
        lease_until = now() + interval '10 minutes',
        attempt_count = queue.attempt_count + 1
    from next_job
    where queue.cleanup_id = next_job.cleanup_id
    returning queue.cleanup_id, queue.object_prefix
  )
  select claimed.cleanup_id, claimed.object_prefix
  from claimed;
end;
$$;

create or replace function public.complete_sync_relay_storage_cleanup(
  p_shop_id uuid,
  p_device_id text,
  p_cleanup_id bigint
) returns boolean
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if not exists (
    select 1 from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.device_id = p_device_id
      and d.user_id = auth.uid()
      and d.status = 'approved'
  ) then
    raise exception 'Cleanup device is not approved';
  end if;

  delete from public.sync_relay_storage_cleanup queue
  where queue.cleanup_id = p_cleanup_id
    and queue.shop_id = p_shop_id
    and queue.lease_device_id = p_device_id
    and queue.lease_until > now();
  return found;
end;
$$;

revoke all on function public.claim_sync_relay_storage_cleanup(uuid, text)
  from public, anon;
revoke all on function public.complete_sync_relay_storage_cleanup(uuid, text, bigint)
  from public, anon;
grant execute on function public.claim_sync_relay_storage_cleanup(uuid, text)
  to authenticated;
grant execute on function public.complete_sync_relay_storage_cleanup(uuid, text, bigint)
  to authenticated;

commit;
