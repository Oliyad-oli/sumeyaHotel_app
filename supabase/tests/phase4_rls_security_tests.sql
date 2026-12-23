-- Phase 4: RLS, Grants, Role Authorization, RPC, and Audit Log Security Tests
-- Sumeya Hotel App (Flutter Mobile App Backend)
--
-- IMPORTANT:
-- Run ONLY against a dedicated DEV/STAGING Supabase database — NEVER production!
-- Everything runs inside a single transaction and ENDS WITH ROLLBACK so no test
-- data persists.
--
-- How to run:
--   1. Apply migrations 20251219000100..500 and 20260330000600 to your dev/staging DB.
--   2. Paste this file into Supabase Dashboard SQL Editor (or run via psql / supabase db test).
--   3. Every assertion raises an exception on failure and prints NOTICE on success.

begin;

-- ============================================================================
-- TEST FIXTURES (rolled back at end of script)
-- ============================================================================

do $$
declare
  v_guest_a uuid := '00000000-0000-0000-0000-0000000000a1';
  v_guest_b uuid := '00000000-0000-0000-0000-0000000000b2';
  v_cashier uuid := '00000000-0000-0000-0000-0000000000c3';
  v_manager uuid := '00000000-0000-0000-0000-0000000000d4';
  v_admin   uuid := '00000000-0000-0000-0000-0000000000e5';
  v_cat_id  uuid;
  v_room_id uuid;
  v_item_id uuid;
  v_svc_id  uuid;
  v_menu_cat_id uuid;
  v_booking public.bookings;
  v_payment public.payments;
  v_payment_retry public.payments;
  v_order public.restaurant_orders;
  v_count int;
  v_history_old public.booking_status;
  v_failed boolean;
begin
  -- Insert synthetic auth.users (triggers handle_new_user -> guest profile)
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values
    (v_guest_a, 'test.guest.a@example.invalid', '{"full_name":"Guest A"}'::jsonb, 'authenticated', 'authenticated'),
    (v_guest_b, 'test.guest.b@example.invalid', '{"full_name":"Guest B"}'::jsonb, 'authenticated', 'authenticated'),
    (v_cashier, 'test.cashier@example.invalid', '{"full_name":"Cashier T"}'::jsonb, 'authenticated', 'authenticated'),
    (v_manager, 'test.manager@example.invalid', '{"full_name":"Manager T"}'::jsonb, 'authenticated', 'authenticated'),
    (v_admin,   'test.admin@example.invalid',   '{"full_name":"Admin T"}'::jsonb,   'authenticated', 'authenticated')
  on conflict (id) do nothing;

  -- Promote staff roles in superuser/setup context (simulates trusted bootstrap)
  update public.profiles set role = 'cashier' where id = v_cashier;
  update public.profiles set role = 'manager' where id = v_manager;
  update public.profiles set role = 'admin'   where id = v_admin;

  -- Create catalog fixtures
  insert into public.room_categories (slug, name, description, base_rate_etb, max_occupancy)
  values ('test-phase4-deluxe', 'Test Deluxe', 'Test category', 5000.00, 2)
  returning id into v_cat_id;

  insert into public.rooms (category_id, room_number, floor, status)
  values (v_cat_id, 'T-901', 9, 'available')
  returning id into v_room_id;

  insert into public.services (slug, name, price_etb, is_active)
  values ('test-phase4-spa', 'Test Spa', 1200.00, true)
  returning id into v_svc_id;

  insert into public.menu_categories (name, sort_order)
  values ('Test Phase 4 Menu', 99)
  returning id into v_menu_cat_id;

  insert into public.menu_items (category_id, name, price_etb, is_available)
  values (v_menu_cat_id, 'Test Tibs', 450.00, true)
  returning id into v_item_id;

  -- --------------------------------------------------------------------------
  -- TEST 1: All tables in public schema have RLS enabled
  -- --------------------------------------------------------------------------
  select count(*) into v_count
  from pg_tables t
  join pg_class c on c.relname = t.tablename
  join pg_namespace n on n.oid = c.relnamespace and n.nspname = t.schemaname
  where t.schemaname = 'public' and c.relrowsecurity = false;

  if v_count > 0 then
    raise exception 'FAIL [T1]: Found % public table(s) without RLS enabled.', v_count;
  end if;
  raise notice 'PASS [T1]: All public tables have RLS enabled.';

  -- --------------------------------------------------------------------------
  -- TEST 2: Guest A cannot escalate own role or account_status
  -- --------------------------------------------------------------------------
  perform set_config('request.jwt.claim.sub', v_guest_a::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_guest_a, 'role', 'authenticated')::text, true);
  set local role authenticated;

  v_failed := false;
  begin
    update public.profiles set role = 'admin' where id = v_guest_a;
  exception when insufficient_privilege or raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T2a]: Guest A was able to update profiles.role!';
  end if;

  v_failed := false;
  begin
    update public.profiles set account_status = 'suspended' where id = v_guest_a;
  exception when insufficient_privilege or raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T2b]: Guest A was able to update profiles.account_status!';
  end if;

  v_failed := false;
  begin
    perform public.assign_staff_role(v_guest_a, 'admin');
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T2c]: Guest A was able to call assign_staff_role!';
  end if;
  raise notice 'PASS [T2]: Privilege escalation blocked (column grant + trigger + RPC).';

  -- --------------------------------------------------------------------------
  -- TEST 3: Guest A cannot forge audit logs directly
  -- --------------------------------------------------------------------------
  v_failed := false;
  begin
    perform public.log_audit_event('forged', 'test', null, '{}'::jsonb);
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T3a]: Guest A was able to execute log_audit_event!';
  end if;

  v_failed := false;
  begin
    insert into public.audit_logs (action, entity_type) values ('forged', 'test');
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T3b]: Guest A was able to insert directly into audit_logs!';
  end if;
  raise notice 'PASS [T3]: Audit logs are tamper-proof for clients.';

  -- --------------------------------------------------------------------------
  -- TEST 4: Guest A cannot spoof bookings/payments/orders directly
  -- --------------------------------------------------------------------------
  v_failed := false;
  begin
    insert into public.bookings (
      reference, user_id, category_id, room_id, guest_name, guest_email, guest_phone,
      check_in_date, check_out_date, nights, guests_count, room_rate_etb,
      room_subtotal_etb, total_amount_etb, status, payment_status
    ) values (
      'FAKE-001', v_guest_a, v_cat_id, v_room_id, 'Spoof', 'spoof@example.invalid', '+251900000000',
      current_date + 10, current_date + 12, 2, 1, 0, 0, 0, 'confirmed', 'paid'
    );
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T4a]: Guest A bypassed create_booking_secure!';
  end if;

  v_failed := false;
  begin
    insert into public.payments (booking_id, receipt_number, amount_etb, method, status)
    values (gen_random_uuid(), 'FAKE-RCP', 0, 'cash', 'paid');
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T4b]: Guest A bypassed record_payment_secure!';
  end if;
  raise notice 'PASS [T4]: Direct booking/payment table writes blocked.';

  -- --------------------------------------------------------------------------
  -- TEST 5: Trusted booking RPC computes price server-side & prevents overlap
  -- --------------------------------------------------------------------------
  select * into v_booking from public.create_booking_secure(
    v_cat_id,
    current_date + 5,
    current_date + 7,
    'Guest A',
    'test.guest.a@example.invalid',
    '+251911000001',
    2,
    1,
    'Ethiopia',
    null
  );
  -- 2 nights * 5000 = 10000; 10% service = 1000; 15% tax = 1500; total = 12500
  if v_booking.total_amount_etb <> 12500.00 or v_booking.payment_status <> 'pending' then
    raise exception 'FAIL [T5a]: Unexpected server-calculated booking total: %', v_booking.total_amount_etb;
  end if;

  v_failed := false;
  begin
    perform public.create_booking_secure(
      v_cat_id,
      current_date + 6,
      current_date + 8,
      'Guest A',
      'test.guest.a@example.invalid',
      '+251911000001',
      1,
      1
    );
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T5b]: Overlapping booking was allowed for the only test room!';
  end if;
  raise notice 'PASS [T5]: Booking server-side pricing & overlap prevention verified.';

  -- --------------------------------------------------------------------------
  -- TEST 6: Server-side restaurant order pricing
  -- --------------------------------------------------------------------------
  select * into v_order from public.create_restaurant_order_secure(
    jsonb_build_array(jsonb_build_object('menu_item_id', v_item_id, 'quantity', 3)),
    'No onions'
  );
  if v_order.total_amount_etb <> 1350.00 then
    raise exception 'FAIL [T6]: Unexpected restaurant order total: %', v_order.total_amount_etb;
  end if;
  raise notice 'PASS [T6]: Restaurant order priced server-side (1350.00 ETB).';

  -- --------------------------------------------------------------------------
  -- TEST 7: Guest B cannot see or cancel Guest A's booking (IDOR defense)
  -- --------------------------------------------------------------------------
  perform set_config('request.jwt.claim.sub', v_guest_b::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_guest_b, 'role', 'authenticated')::text, true);

  select count(*) into v_count from public.bookings where id = v_booking.id;
  if v_count <> 0 then
    raise exception 'FAIL [T7a]: Guest B was able to read Guest A''s booking!';
  end if;

  v_failed := false;
  begin
    perform public.cancel_booking_secure(v_booking.id, 'Trying to cancel someone else');
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T7b]: Guest B was able to cancel Guest A''s booking!';
  end if;

  select count(*) into v_count from public.profiles where id = v_guest_a;
  if v_count <> 0 then
    raise exception 'FAIL [T7c]: Guest B was able to read Guest A''s profile!';
  end if;
  raise notice 'PASS [T7]: Cross-user IDOR isolation verified.';

  -- --------------------------------------------------------------------------
  -- TEST 8: Role boundary checks (Cashier vs Manager vs Admin)
  -- --------------------------------------------------------------------------
  perform set_config('request.jwt.claim.sub', v_cashier::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_cashier, 'role', 'authenticated')::text, true);

  -- Cashier can record payment idempotently
  select * into v_payment from public.record_payment_secure(
    v_booking.id, 12500.00, 'cash', 'TX-1', 'Full settlement', 'idem-phase4-001'
  );
  select * into v_payment_retry from public.record_payment_secure(
    v_booking.id, 12500.00, 'cash', 'TX-1', 'Retry', 'idem-phase4-001'
  );
  if v_payment.id <> v_payment_retry.id then
    raise exception 'FAIL [T8a]: Idempotency failed — duplicate payment created!';
  end if;

  -- Cashier cannot assign roles
  v_failed := false;
  begin
    perform public.assign_staff_role(v_cashier, 'admin');
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T8b]: Cashier was able to call assign_staff_role!';
  end if;

  -- Manager cannot record payments
  perform set_config('request.jwt.claim.sub', v_manager::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_manager, 'role', 'authenticated')::text, true);

  v_failed := false;
  begin
    perform public.record_payment_secure(v_booking.id, 100.00, 'cash');
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T8c]: Manager was able to call record_payment_secure!';
  end if;

  -- Manager can cancel and booking_status_history records the REAL old_status ('confirmed')
  perform public.cancel_booking_secure(v_booking.id, 'Guest requested cancellation');
  select old_status into v_history_old
  from public.booking_status_history
  where booking_id = v_booking.id and new_status = 'cancelled'
  order by created_at desc limit 1;

  if v_history_old <> 'confirmed' then
    raise exception 'FAIL [T8d]: Expected old_status=confirmed in history, got %', v_history_old;
  end if;

  -- Admin self-demotion guard works
  perform set_config('request.jwt.claim.sub', v_admin::text, true);
  perform set_config('request.jwt.claims', json_build_object('sub', v_admin, 'role', 'authenticated')::text, true);

  v_failed := false;
  begin
    perform public.assign_staff_role(v_admin, 'guest');
  exception when raise_exception then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T8e]: Admin was allowed to demote themselves!';
  end if;
  raise notice 'PASS [T8]: Cashier/Manager/Admin role boundaries, idempotency, and history verified.';

  -- --------------------------------------------------------------------------
  -- TEST 9: Anonymous role cannot read private tables or call RPCs
  -- --------------------------------------------------------------------------
  reset role;
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claims', '{"role":"anon"}'::text, true);
  set local role anon;

  v_failed := false;
  begin
    perform count(*) from public.bookings;
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T9a]: anon role has SELECT grant on bookings!';
  end if;

  v_failed := false;
  begin
    perform public.create_booking_secure(
      v_cat_id, current_date + 20, current_date + 21, 'Anon', 'a@b.co', '+251900000000', 1, 1
    );
  exception when insufficient_privilege then
    v_failed := true;
  end;
  if not v_failed then
    raise exception 'FAIL [T9b]: anon role can execute create_booking_secure!';
  end if;
  raise notice 'PASS [T9]: Anonymous access strictly limited to public catalog and validated inquiries.';

  reset role;
  raise notice 'ALL PHASE 4 SECURITY ASSERTIONS PASSED (rolling back test fixtures).';
end $$;

rollback;
