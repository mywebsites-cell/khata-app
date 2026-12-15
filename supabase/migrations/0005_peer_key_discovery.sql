begin;

-- Phase 6: peer public-key discovery for peer-to-peer sync authentication.
-- Any active shop member may list the Ed25519 public keys of every approved
-- device in the shop so the sync engine can verify an inbound handshake.
-- Public keys are not secret and carry no plaintext business data.

create or replace function public.list_approved_device_public_keys(
  p_shop_id uuid
)
returns table (
  device_public_id text,
  x25519_public_key text,
  ed25519_public_key text
)
language sql
stable
security definer
set search_path = public
as $$
  select d.device_id, d.x25519_public_key, d.ed25519_public_key
  from public.trusted_devices d
  where d.shop_id = p_shop_id
    and d.status = 'approved'
    and d.x25519_public_key is not null
    and d.ed25519_public_key is not null
    and public.has_active_shop_membership(p_shop_id)
  order by d.created_at;
$$;

revoke all on function public.list_approved_device_public_keys(uuid)
  from public, anon;
grant execute on function public.list_approved_device_public_keys(uuid)
  to authenticated;

commit;
