begin;

-- Fix invitation creation. `create_shop_invitation` used `gen_random_bytes`,
-- which comes from the `pgcrypto` extension and is NOT enabled on the staging
-- database. That caused "Unable to create an invitation" with the underlying
-- error `function gen_random_bytes(integer) does not exist`.
--
-- Enable pgcrypto for anything else that relies on it, and switch the token
-- to the built-in `gen_random_uuid()` (two UUIDs = 256 bits) so invitations
-- work even where extensions cannot be installed.

-- This migration is idempotent: safe to re-run via the deploy-supabase
-- workflow or the Supabase SQL Editor.
create extension if not exists pgcrypto;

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

  v_token := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
  v_expires := now() + (least(greatest(coalesce(p_ttl_minutes, 1440), 5), 10080) * interval '1 minute');

  loop
    v_code := lpad((floor(random() * 1000000))::int::text, 6, '0');
    exit when not exists (
      select 1 from public.shop_invitations i
      where i.code = v_code
        and i.status in ('pending', 'used')
        and i.expires_at > now() - interval '7 days'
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

commit;
