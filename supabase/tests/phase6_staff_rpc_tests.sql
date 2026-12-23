-- Phase 6: Staff Payment RPC Security Tests
-- Sumeya Hotel App (Flutter Mobile App Backend)
--
-- IMPORTANT:
-- Run ONLY against a dedicated DEV/STAGING Supabase database — NEVER production!
-- Everything runs inside a single transaction and ENDS WITH ROLLBACK.
--
-- Prerequisites:
--   Apply migrations through 20260330000700_phase6_staff_ops_rpcs.sql.

begin;

do $$
declare
  v_guest uuid := '10000000-0000-0000-0000-0000000000a1';
  v_cashier uuid := '10000000-0000-0000-0000-0000000000c3';
  v_admin uuid := '10000000-0000-0000-0000-0000000000e5';
  v_cat_id uuid;
  v_room_id uuid;
  v_booking public.bookings;
  v_payment public.payments;
  v_updated public.payments;
  v_booking_status public.payment_status;
  v_failed boolean;
begin
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values
    (v_guest, 'p6.guest@example.invalid', '{"full_name":"P6 Guest"}'::jsonb, 'authenticated', 'authenticated'),
    (v_cashier, 'p6.cashier@example.invalid', '{"full_name":"P6 Cashier"}'::jsonb, 'authenticated', 'authenticated'),
    (v_admin, 'p6.admin@example.invalid', '{"full_name":"P6 Admin"}'::jsonb, 'authenticated', 'authenticated')
  on conflict (id) do nothing;

  update public.profiles set role = 'cashier' where id = v_cashier;
  update public.profiles set role = 'admin' where id = v_admin;

  insert into public.room_categories (slug, name, description, base_rate_etb, max_occupancy)
  values ('p6-test-cat', 'P6 Test Cat', 'Test', 3000.00, 2)
  returning id into v_cat_id;

  insert into public.rooms (category_id, room_number, floor, status)
  values (v_cat_id, 'P6-101', 1, 'available')
  returning id into v_room_id;

  -- Create booking as guest via secure RPC
  perform set_config('request.jwt.claim.sub', v_guest::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('role', 'authenticated', true);

  v_booking := public.create_booking_secure(
    v_cat_id, current_date + 10, current_date + 12,
    'P6 Guest', 'p6.guest@example.invalid', '+251900000001',
    1, 1, 'ET', null
  );

  -- Guest cannot record/update payments
  v_failed := false;
  begin
    perform public.record_payment_secure(v_booking.id, 1000, 'cash', null, null, 'guest-try');
  exception when others then
    v_failed := true;
  end;
  if not v_failed then raise exception 'TEST FAIL: guest should not record payment'; end if;
  raise notice 'PASS: guest cannot record payment';

  -- Cashier records payment
  perform set_config('request.jwt.claim.sub', v_cashier::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('role', 'authenticated', true);

  v_payment := public.record_payment_secure(v_booking.id, 1000, 'cash', null, 'front desk', 'p6-idem-1');
  if v_payment.status <> 'paid' then raise exception 'TEST FAIL: payment should be paid'; end if;
  raise notice 'PASS: cashier can record payment';

  -- Method update works for cashier
  v_updated := public.update_payment_method_secure(v_payment.id, 'card', 'changed method');
  if v_updated.method <> 'card' then raise exception 'TEST FAIL: payment method not updated'; end if;
  raise notice 'PASS: cashier can update payment method';

  -- Invalid transition rejected (paid -> pending not allowed)
  v_failed := false;
  begin
    perform public.update_payment_status_secure(v_payment.id, 'pending', null);
  exception when others then
    v_failed := true;
  end;
  if not v_failed then raise exception 'TEST FAIL: invalid transition should fail'; end if;
  raise notice 'PASS: invalid payment status transition rejected';

  -- Refund works and booking payment status syncs
  v_updated := public.update_payment_status_secure(v_payment.id, 'refunded', 'guest refund');
  if v_updated.status <> 'refunded' then raise exception 'TEST FAIL: refund status not set'; end if;

  select payment_status into v_booking_status from public.bookings where id = v_booking.id;
  if v_booking_status <> 'refunded' then
    raise exception 'TEST FAIL: booking payment_status not synced after refund (got %)', v_booking_status;
  end if;
  raise notice 'PASS: refund updates booking payment_status';

  -- Guest cannot update payment status
  perform set_config('request.jwt.claim.sub', v_guest::text, true);
  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('role', 'authenticated', true);
  v_failed := false;
  begin
    perform public.update_payment_status_secure(v_payment.id, 'failed', null);
  exception when others then
    v_failed := true;
  end;
  if not v_failed then raise exception 'TEST FAIL: guest should not update payment'; end if;
  raise notice 'PASS: guest cannot update payment status';

  raise notice 'ALL PHASE 6 PAYMENT RPC TESTS PASSED';
end;
$$;

rollback;
