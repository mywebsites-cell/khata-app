-- Khata app: initial schema
-- Run this in the Supabase SQL Editor (or `supabase db push`).

-- ============================================================
-- Tables
-- ============================================================

-- One row per shared account/login. `id` is the Supabase Auth user id,
-- so every brother signing in with the same account sees the same shop.
create table if not exists public.shops (
  id uuid primary key references auth.users (id) on delete cascade,
  shop_name text not null default 'My Shop Khata',
  country_code text not null default '92',
  currency_symbol text not null default 'Rs.',
  whatsapp_template text not null default
    'Assalam-o-Alaikum {name}, your total pending due is {amount}. Please clear it at your earliest convenience.',
  updated_at timestamptz not null default now()
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  name text not null,
  phone text not null default '',
  photo_url text,
  balance numeric(14, 2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists customers_shop_id_idx on public.customers (shop_id);

create table if not exists public.entries (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  customer_id uuid not null references public.customers (id) on delete cascade,
  type text not null check (type in ('due', 'paid')),
  amount numeric(14, 2) not null check (amount > 0),
  note text,
  receipt_url text,
  created_at timestamptz not null default now(),
  created_by text
);

create index if not exists entries_customer_id_idx on public.entries (customer_id);
create index if not exists entries_shop_id_idx on public.entries (shop_id);

-- ============================================================
-- Row-Level Security
-- ============================================================

alter table public.shops enable row level security;
alter table public.customers enable row level security;
alter table public.entries enable row level security;

-- Shops: the shop row belongs to the authenticated user.
drop policy if exists "shops_select_own" on public.shops;
create policy "shops_select_own" on public.shops
  for select using (id = auth.uid());

drop policy if exists "shops_insert_own" on public.shops;
create policy "shops_insert_own" on public.shops
  for insert with check (id = auth.uid());

drop policy if exists "shops_update_own" on public.shops;
create policy "shops_update_own" on public.shops
  for update using (id = auth.uid()) with check (id = auth.uid());

-- Customers: scoped by shop_id.
drop policy if exists "customers_select_own" on public.customers;
create policy "customers_select_own" on public.customers
  for select using (shop_id = auth.uid());

drop policy if exists "customers_insert_own" on public.customers;
create policy "customers_insert_own" on public.customers
  for insert with check (shop_id = auth.uid());

drop policy if exists "customers_update_own" on public.customers;
create policy "customers_update_own" on public.customers
  for update using (shop_id = auth.uid()) with check (shop_id = auth.uid());

drop policy if exists "customers_delete_own" on public.customers;
create policy "customers_delete_own" on public.customers
  for delete using (shop_id = auth.uid());

-- Entries: scoped by shop_id; inserted/deleted only via RPC (no direct update).
drop policy if exists "entries_select_own" on public.entries;
create policy "entries_select_own" on public.entries
  for select using (shop_id = auth.uid());

drop policy if exists "entries_insert_own" on public.entries;
drop policy if exists "entries_delete_own" on public.entries;

-- Explicit grants prevent clients from changing balances or bypassing the
-- atomic entry RPCs. The SECURITY DEFINER functions below perform those writes.
revoke all on public.shops, public.customers, public.entries from anon, authenticated;
grant select on public.shops, public.customers, public.entries to authenticated;
grant insert (id, shop_name, country_code, currency_symbol, whatsapp_template)
  on public.shops to authenticated;
grant update (id, shop_name, country_code, currency_symbol, whatsapp_template, updated_at)
  on public.shops to authenticated;
grant insert (id, shop_id, name, phone, photo_url)
  on public.customers to authenticated;
grant update (name, phone, photo_url, updated_at)
  on public.customers to authenticated;
grant delete on public.customers to authenticated;

-- ============================================================
-- Atomic balance functions (PostgREST has no client-side transactions)
-- ============================================================

-- Insert an entry and adjust the customer balance in one transaction.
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
  if p_type not in ('due', 'paid') then
    raise exception 'Invalid entry type: %', p_type;
  end if;

  if p_amount is null or p_amount <= 0 then
    raise exception 'Amount must be greater than zero';
  end if;

  select shop_id into v_shop_id
  from public.customers
  where id = p_customer_id
    and shop_id = auth.uid();

  if v_shop_id is null then
    raise exception 'Customer not found or access denied';
  end if;

  v_delta := case when p_type = 'paid' then -p_amount else p_amount end;

  insert into public.entries
    (id, shop_id, customer_id, type, amount, note, receipt_url, created_by)
  values
    (gen_random_uuid(), v_shop_id, p_customer_id, p_type, p_amount, p_note, p_receipt_url, p_created_by);

  update public.customers
  set balance = balance + v_delta,
      updated_at = now()
  where id = p_customer_id;
end;
$$;

-- Delete an entry and reverse its balance effect in one transaction.
create or replace function public.delete_entry(
  p_entry_id uuid
) returns void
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
    and shop_id = auth.uid()
  for update;

  if v_entry.id is null then
    raise exception 'Entry not found or access denied';
  end if;

  -- Reverse the original effect: a "due" added +amount, a "paid" added -amount.
  v_delta := case when v_entry.type = 'paid' then v_entry.amount else -v_entry.amount end;

  delete from public.entries where id = p_entry_id;

  update public.customers
  set balance = balance + v_delta,
      updated_at = now()
  where id = v_entry.customer_id;
end;
$$;

-- Only signed-in users may call the RPCs (security definer still enforces auth.uid()).
revoke all on function public.record_entry(uuid, text, numeric, text, text, text) from public;
grant execute on function public.record_entry(uuid, text, numeric, text, text, text) to authenticated;

revoke all on function public.delete_entry(uuid) from public;
grant execute on function public.delete_entry(uuid) to authenticated;

-- ============================================================
-- Realtime
-- ============================================================

-- Carry the full row on UPDATE/DELETE so live sync stays accurate.
alter table public.shops replica identity full;
alter table public.customers replica identity full;
alter table public.entries replica identity full;

do $$
declare
  t text;
begin
  foreach t in array array['public.shops', 'public.customers', 'public.entries']
  loop
    begin
      execute format('alter publication supabase_realtime add table %s', t);
    exception when duplicate_object then
      null; -- already a member
    end;
  end loop;
end;
$$;

-- ============================================================
-- Storage: public "photos" bucket for customer/receipt images
-- ============================================================

insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do nothing;

drop policy if exists "photos_public_read" on storage.objects;
create policy "photos_public_read" on storage.objects
  for select using (bucket_id = 'photos');

drop policy if exists "photos_auth_insert" on storage.objects;
create policy "photos_auth_insert" on storage.objects
  for insert with check (
    bucket_id = 'photos'
    and auth.uid() is not null
    and (storage.foldername(name))[1] = 'shops'
    and (storage.foldername(name))[2] = auth.uid()::text
  );
