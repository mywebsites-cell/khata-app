begin;

-- A member's first device is authorized by the redeemed shop invitation.
-- Subsequent devices still require administrator approval.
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
  v_is_administrator boolean;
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

  -- Serialize registrations for this shop so two first-device requests
  -- cannot both pass the no-existing-device checks.
  perform 1
  from public.shops
  where id = p_shop_id
  for update;

  v_is_administrator := public.is_shop_administrator(p_shop_id);
  v_status := case
    when v_is_administrator
      and not exists (
        select 1 from public.trusted_devices
        where shop_id = p_shop_id and status = 'approved'
      )
    then 'approved'
    when not v_is_administrator
      and not exists (
        select 1 from public.trusted_devices
        where shop_id = p_shop_id
          and user_id = auth.uid()
          and device_id <> p_device_id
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
    status = case
      when existing_device.status = 'pending'
        and excluded.status = 'approved' then 'approved'
      else existing_device.status
    end,
    approved_by = case
      when existing_device.status = 'pending'
        and excluded.status = 'approved' then auth.uid()
      else existing_device.approved_by
    end,
    approved_at = case
      when existing_device.status = 'pending'
        and excluded.status = 'approved' then now()
      else existing_device.approved_at
    end,
    last_seen_at = now()
  where existing_device.user_id = auth.uid()
  returning id into v_id;
  if v_id is null then
    raise exception 'Device identifier is already registered to another user';
  end if;

  select status into v_status
  from public.trusted_devices
  where id = v_id;

  insert into public.security_audit_events
    (shop_id, actor_user_id, action, target_type, target_id, metadata)
  values (p_shop_id, auth.uid(), 'device.registration_requested',
          'trusted_device', v_id::text,
          jsonb_build_object('status', v_status));

  if v_status = 'approved' then
    insert into public.security_audit_events
      (shop_id, actor_user_id, action, target_type, target_id, metadata)
    values (p_shop_id, auth.uid(), 'device.auto_approved',
            'trusted_device', v_id::text,
            jsonb_build_object(
              'reason',
              case
                when v_is_administrator then 'first_administrator_device'
                else 'first_member_device_after_membership'
              end
            ));
  end if;

  return v_id;
end;
$$;

revoke all on function public.register_trusted_device(uuid, text, text, text, text)
  from public, anon;
grant execute on function public.register_trusted_device(uuid, text, text, text, text)
  to authenticated;

commit;
