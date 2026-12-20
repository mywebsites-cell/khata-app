begin;

create table if not exists public.sync_relay_events (
  id bigint generated always as identity primary key,
  shop_id uuid not null references public.shops(id) on delete cascade,
  event_id text not null,
  sender_device_id text not null,
  sender_user_id uuid not null references auth.users(id) on delete cascade,
  event_sequence bigint not null check (event_sequence > 0),
  encrypted_payload jsonb not null,
  created_at timestamptz not null default now(),
  unique (shop_id, event_id),
  unique (shop_id, sender_device_id, event_sequence),
  check (
    jsonb_typeof(encrypted_payload) = 'object'
    and encrypted_payload ? 'nonce'
    and encrypted_payload ? 'ciphertext'
    and encrypted_payload ? 'mac'
  )
);

create index if not exists sync_relay_events_shop_created_idx
  on public.sync_relay_events(shop_id, created_at, id);
create index if not exists sync_relay_events_sender_sequence_idx
  on public.sync_relay_events(shop_id, sender_device_id, event_sequence);

create table if not exists public.shop_sync_snapshots (
  shop_id uuid primary key references public.shops(id) on delete cascade,
  snapshot_id uuid not null,
  generation bigint not null check (generation > 0),
  sender_device_id text not null,
  sender_user_id uuid not null references auth.users(id) on delete cascade,
  sequence_vector jsonb not null,
  encrypted_payload jsonb not null,
  updated_at timestamptz not null default now(),
  unique (shop_id, snapshot_id),
  check (jsonb_typeof(sequence_vector) = 'object'),
  check (
    jsonb_typeof(encrypted_payload) = 'object'
    and encrypted_payload ? 'nonce'
    and encrypted_payload ? 'ciphertext'
    and encrypted_payload ? 'mac'
  )
);

create table if not exists public.shop_sync_snapshot_receipts (
  shop_id uuid not null references public.shop_sync_snapshots(shop_id)
    on delete cascade,
  snapshot_id uuid not null,
  device_id text not null,
  generation bigint not null check (generation > 0),
  applied_at timestamptz not null default now(),
  primary key (shop_id, snapshot_id, device_id)
);

create table if not exists public.sync_relay_receipts (
  shop_id uuid not null,
  event_id text not null,
  device_id text not null,
  applied_at timestamptz not null default now(),
  primary key (shop_id, event_id, device_id),
  foreign key (shop_id, event_id)
    references public.sync_relay_events(shop_id, event_id)
    on delete cascade
);

alter table public.sync_relay_events enable row level security;
alter table public.sync_relay_receipts enable row level security;
alter table public.shop_sync_snapshots enable row level security;
alter table public.shop_sync_snapshot_receipts enable row level security;

drop policy if exists "shop_sync_snapshots_select_approved"
  on public.shop_sync_snapshots;
create policy "shop_sync_snapshots_select_approved"
  on public.shop_sync_snapshots
  for select using (
    public.has_active_shop_membership(shop_id)
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id = shop_sync_snapshots.shop_id
        and d.user_id = auth.uid()
        and d.status = 'approved'
    )
  );

drop policy if exists "sync_relay_events_select_approved_members"
  on public.sync_relay_events;
create policy "sync_relay_events_select_approved_members"
  on public.sync_relay_events
  for select using (
    public.has_active_shop_membership(shop_id)
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id = sync_relay_events.shop_id
        and d.user_id = auth.uid()
        and d.status = 'approved'
    )
  );

revoke all on public.sync_relay_events, public.sync_relay_receipts
  from public, anon, authenticated;
revoke all on public.shop_sync_snapshots, public.shop_sync_snapshot_receipts
  from public, anon, authenticated;
grant select on public.sync_relay_events to authenticated;
grant select on public.shop_sync_snapshots to authenticated;

create or replace function public.get_shop_sync_snapshot(
  p_shop_id uuid,
  p_device_id text
) returns table (
  snapshot_id uuid,
  generation bigint,
  sequence_vector jsonb,
  encrypted_payload jsonb,
  updated_at timestamptz,
  requires_snapshot boolean
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_last_seen timestamptz;
  v_requires_snapshot boolean;
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  select d.last_seen_at into v_last_seen
  from public.trusted_devices d
  where d.shop_id = p_shop_id
    and d.device_id = p_device_id
    and d.user_id = auth.uid()
    and d.status = 'approved';
  if not found then
    raise exception 'Receiving device is not approved';
  end if;

  v_requires_snapshot :=
    v_last_seen is null or v_last_seen < now() - interval '15 days';
  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;

  return query
  select s.snapshot_id, s.generation, s.sequence_vector,
         s.encrypted_payload, s.updated_at, v_requires_snapshot
  from public.shop_sync_snapshots s
  where s.shop_id = p_shop_id;
  if not found then
    return query
    select null::uuid, null::bigint, '{}'::jsonb, null::jsonb,
           null::timestamptz, v_requires_snapshot;
  end if;
end;
$$;

drop function if exists public.publish_shop_sync_snapshot(uuid, text, uuid, jsonb, jsonb);
create function public.publish_shop_sync_snapshot(
  p_shop_id uuid,
  p_device_id text,
  p_snapshot_id uuid,
  p_sequence_vector jsonb,
  p_encrypted_payload jsonb
) returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_current public.shop_sync_snapshots%rowtype;
  v_generation bigint;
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
    raise exception 'Snapshot sender is not approved';
  end if;
  if p_snapshot_id is null
     or p_sequence_vector is null
     or jsonb_typeof(p_sequence_vector) <> 'object'
     or p_encrypted_payload is null
     or jsonb_typeof(p_encrypted_payload) <> 'object'
     or not (p_encrypted_payload ? 'nonce')
     or not (p_encrypted_payload ? 'ciphertext')
     or not (p_encrypted_payload ? 'mac')
     or length(p_encrypted_payload::text) > 400000 then
    raise exception 'Invalid encrypted shop snapshot';
  end if;
  if exists (
    select 1
    from jsonb_each(p_sequence_vector) vector_entry
    where vector_entry.key = ''
       or length(vector_entry.key) > 128
       or vector_entry.value::text !~ '^[0-9]+$'
       or (vector_entry.value::text)::numeric > 9007199254740991
  ) then
    raise exception 'Invalid snapshot sequence vector';
  end if;

  perform pg_advisory_xact_lock(hashtext(p_shop_id::text)::bigint);
  select * into v_current
  from public.shop_sync_snapshots
  where shop_id = p_shop_id
  for update;
  if v_current.shop_id is not null and exists (
    select 1
    from jsonb_each(v_current.sequence_vector) previous_entry
    where coalesce((p_sequence_vector ->> previous_entry.key)::numeric, -1)
      < (previous_entry.value::text)::numeric
  ) then
    raise exception 'Snapshot is behind the current shop snapshot';
  end if;

  v_generation := coalesce(v_current.generation, 0) + 1;
  insert into public.shop_sync_snapshots (
    shop_id, snapshot_id, generation, sender_device_id, sender_user_id,
    sequence_vector, encrypted_payload, updated_at
  ) values (
    p_shop_id, p_snapshot_id, v_generation, p_device_id, auth.uid(),
    p_sequence_vector, p_encrypted_payload, now()
  )
  on conflict (shop_id) do update set
    snapshot_id = excluded.snapshot_id,
    generation = excluded.generation,
    sender_device_id = excluded.sender_device_id,
    sender_user_id = excluded.sender_user_id,
    sequence_vector = excluded.sequence_vector,
    encrypted_payload = excluded.encrypted_payload,
    updated_at = excluded.updated_at;

  delete from public.shop_sync_snapshot_receipts
  where shop_id = p_shop_id;
  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;

  return jsonb_build_object('generation', v_generation);
end;
$$;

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
  else
    v_pruned_event_ids := array[]::text[];
  end if;

  return jsonb_build_object(
    'pruned_event_ids', to_jsonb(v_pruned_event_ids)
  );
end;
$$;

create or replace function public.upload_sync_relay_event(
  p_shop_id uuid,
  p_device_id text,
  p_event_id text,
  p_sequence bigint,
  p_encrypted_payload jsonb
) returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_existing public.sync_relay_events%rowtype;
  v_inserted_id bigint;
  v_snapshot_sequence bigint;
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if coalesce(p_device_id, '') = ''
     or length(p_device_id) > 128
     or coalesce(p_event_id, '') = ''
     or length(p_event_id) > 128
     or p_sequence <= 0
     or jsonb_typeof(p_encrypted_payload) <> 'object'
     or not (p_encrypted_payload ? 'nonce')
     or not (p_encrypted_payload ? 'ciphertext')
     or not (p_encrypted_payload ? 'mac')
     or length(p_encrypted_payload::text) > 400000 then
    raise exception 'Invalid encrypted update';
  end if;
  if not exists (
    select 1
    from public.trusted_devices d
    where d.shop_id = p_shop_id
      and d.device_id = p_device_id
      and d.user_id = auth.uid()
      and d.status = 'approved'
  ) then
    raise exception 'Sender device is not approved';
  end if;
  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;

  perform pg_advisory_xact_lock(hashtext(p_shop_id::text)::bigint);
  select (s.sequence_vector ->> p_device_id)::bigint
  into v_snapshot_sequence
  from public.shop_sync_snapshots s
  where s.shop_id = p_shop_id;
  if coalesce(v_snapshot_sequence, 0) >= p_sequence then
    return false;
  end if;

  insert into public.sync_relay_events
    (shop_id, event_id, sender_device_id, sender_user_id,
     event_sequence, encrypted_payload)
  values
    (p_shop_id, p_event_id, p_device_id, auth.uid(),
     p_sequence, p_encrypted_payload)
  on conflict do nothing
  returning id into v_inserted_id;

  select * into v_existing
  from public.sync_relay_events
  where shop_id = p_shop_id
    and (event_id = p_event_id
      or (sender_device_id = p_device_id and event_sequence = p_sequence));

  if v_existing.id is null
     or v_existing.event_id <> p_event_id
     or v_existing.sender_device_id <> p_device_id
     or v_existing.event_sequence <> p_sequence
     or v_existing.sender_user_id <> auth.uid() then
    raise exception 'Encrypted update identity conflicts with an existing update';
  end if;
  return v_inserted_id is not null;
end;
$$;

create or replace function public.fetch_pending_sync_relay_events(
  p_shop_id uuid,
  p_device_id text,
  p_limit int default 100
) returns table (
  event_id text,
  sender_device_id text,
  event_sequence bigint,
  encrypted_payload jsonb,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.has_active_shop_membership(p_shop_id) then
    raise exception 'Not authorized for this shop';
  end if;
  if coalesce(p_device_id, '') = ''
     or not exists (
       select 1
       from public.trusted_devices d
       where d.shop_id = p_shop_id
         and d.device_id = p_device_id
         and d.user_id = auth.uid()
         and d.status = 'approved'
     ) then
    raise exception 'Receiving device is not approved';
  end if;
  if p_limit < 1 or p_limit > 200 then
    raise exception 'Invalid update batch size';
  end if;

  return query
  select e.event_id, e.sender_device_id, e.event_sequence,
         e.encrypted_payload, e.created_at
  from public.sync_relay_events e
  join public.trusted_devices sender
    on sender.shop_id = e.shop_id
   and sender.device_id = e.sender_device_id
   and sender.status = 'approved'
  where e.shop_id = p_shop_id
    and e.sender_device_id <> p_device_id
    and exists (
      select 1 from public.trusted_devices receiver
      where receiver.shop_id = p_shop_id
        and receiver.device_id = p_device_id
        and receiver.user_id = auth.uid()
        and receiver.status = 'approved'
    )
    and not exists (
      select 1
      from public.sync_relay_receipts receipt
      where receipt.shop_id = e.shop_id
        and receipt.event_id = e.event_id
        and receipt.device_id = p_device_id
    )
  order by e.sender_device_id, e.event_sequence
  limit p_limit;
end;
$$;

create or replace function public.acknowledge_sync_relay_event(
  p_shop_id uuid,
  p_device_id text,
  p_event_id text
) returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_event public.sync_relay_events%rowtype;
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
  update public.trusted_devices
  set last_seen_at = now()
  where shop_id = p_shop_id and device_id = p_device_id;
  select * into v_event
  from public.sync_relay_events e
  where e.shop_id = p_shop_id and e.event_id = p_event_id;
  if v_event.id is null or v_event.sender_device_id = p_device_id then
    raise exception 'Encrypted update not found for this device';
  end if;

  insert into public.sync_relay_receipts(shop_id, event_id, device_id)
  values (p_shop_id, p_event_id, p_device_id)
  on conflict do nothing;
end;
$$;

revoke all on function public.upload_sync_relay_event(uuid, text, text, bigint, jsonb)
  from public, anon;
revoke all on function public.fetch_pending_sync_relay_events(uuid, text, int)
  from public, anon;
revoke all on function public.acknowledge_sync_relay_event(uuid, text, text)
  from public, anon;
revoke all on function public.get_shop_sync_snapshot(uuid, text)
  from public, anon;
revoke all on function public.publish_shop_sync_snapshot(uuid, text, uuid, jsonb, jsonb)
  from public, anon;
revoke all on function public.acknowledge_shop_sync_snapshot(uuid, text, uuid, bigint)
  from public, anon;
grant execute on function public.upload_sync_relay_event(uuid, text, text, bigint, jsonb)
  to authenticated;
grant execute on function public.fetch_pending_sync_relay_events(uuid, text, int)
  to authenticated;
grant execute on function public.acknowledge_sync_relay_event(uuid, text, text)
  to authenticated;
grant execute on function public.get_shop_sync_snapshot(uuid, text)
  to authenticated;
grant execute on function public.publish_shop_sync_snapshot(uuid, text, uuid, jsonb, jsonb)
  to authenticated;
grant execute on function public.acknowledge_shop_sync_snapshot(uuid, text, uuid, bigint)
  to authenticated;

alter table public.sync_relay_events replica identity full;
do $$
begin
  alter publication supabase_realtime add table public.sync_relay_events;
exception when duplicate_object then
  null;
end;
$$;
do $$
begin
  alter publication supabase_realtime add table public.shop_sync_snapshots;
exception when duplicate_object then
  null;
end;
$$;

insert into storage.buckets (id, name, public, file_size_limit)
values ('shop-sync-relay', 'shop-sync-relay', false, 31457280)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit;

drop policy if exists "shop_sync_relay_select_approved" on storage.objects;
create policy "shop_sync_relay_select_approved"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'shop-sync-relay'
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id::text = split_part(name, '/', 1)
        and d.user_id = auth.uid()
        and d.status = 'approved'
        and public.has_active_shop_membership(d.shop_id)
    )
  );

drop policy if exists "shop_sync_relay_insert_approved" on storage.objects;
create policy "shop_sync_relay_insert_approved"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'shop-sync-relay'
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id::text = split_part(name, '/', 1)
        and d.user_id = auth.uid()
        and d.status = 'approved'
        and public.has_active_shop_membership(d.shop_id)
    )
  );

drop policy if exists "shop_sync_relay_update_approved" on storage.objects;
create policy "shop_sync_relay_update_approved"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'shop-sync-relay'
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id::text = split_part(name, '/', 1)
        and d.user_id = auth.uid()
        and d.status = 'approved'
        and public.has_active_shop_membership(d.shop_id)
    )
  )
  with check (
    bucket_id = 'shop-sync-relay'
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id::text = split_part(name, '/', 1)
        and d.user_id = auth.uid()
        and d.status = 'approved'
        and public.has_active_shop_membership(d.shop_id)
    )
  );

drop policy if exists "shop_sync_relay_delete_approved" on storage.objects;
create policy "shop_sync_relay_delete_approved"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'shop-sync-relay'
    and exists (
      select 1
      from public.trusted_devices d
      where d.shop_id::text = split_part(name, '/', 1)
        and d.user_id = auth.uid()
        and d.status = 'approved'
        and public.has_active_shop_membership(d.shop_id)
    )
  );

commit;
