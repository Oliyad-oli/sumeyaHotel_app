-- Phase 6: Staff Operations RPCs (Cashier/Admin/Manager)
-- Sumeya Hotel App (Flutter Mobile App Backend)
--
-- STATUS: NOT APPLIED. Review and apply to a dev/staging Supabase project first.
-- Prerequisites: Phase 2-4 migrations applied.

begin;

-- ---------------------------------------------------------------------------
-- 1) Cashier/Admin: update payment status (refund/fail/void) with audit + booking sync
-- ---------------------------------------------------------------------------
create or replace function public.update_payment_status_secure(
  p_payment_id uuid,
  p_new_status public.payment_status,
  p_note text default null
)
returns public.payments
language plpgsql
security definer
set search_path = public
as $$
declare
  v_caller_id uuid := auth.uid();
  v_payment public.payments%rowtype;
  v_old_status public.payment_status;
  v_total_paid numeric(12,2);
begin
  if v_caller_id is null or not (public.is_cashier() or public.is_admin()) then
    raise exception 'Unauthorized: Only active cashiers or administrators can update payments.';
  end if;

  select * into v_payment from public.payments where id = p_payment_id for update;
  if not found then
    raise exception 'Payment not found.';
  end if;

  v_old_status := v_payment.status;
  if v_old_status = p_new_status then
    return v_payment;
  end if;

  -- Allowed transitions (conservative)
  if not (
    (v_old_status = 'pending' and p_new_status in ('paid', 'failed', 'void')) or
    (v_old_status = 'paid' and p_new_status in ('refunded', 'void')) or
    (v_old_status = 'failed' and p_new_status in ('pending', 'void'))
  ) then
    raise exception 'Invalid payment status transition from % to %.', v_old_status, p_new_status;
  end if;

  update public.payments
  set status = p_new_status,
      note = coalesce(nullif(trim(p_note), ''), note),
      paid_at = case when p_new_status = 'paid' then coalesce(paid_at, now()) else paid_at end,
      failed_at = case when p_new_status = 'failed' then now() else failed_at end,
      refunded_at = case when p_new_status = 'refunded' then now() else refunded_at end,
      updated_at = now()
  where id = p_payment_id
  returning * into v_payment;

  insert into public.payment_transactions (
    payment_id,
    event_type,
    status,
    payload
  ) values (
    v_payment.id,
    'status_change',
    p_new_status,
    jsonb_build_object(
      'old_status', v_old_status,
      'new_status', p_new_status,
      'changed_by', v_caller_id
    )
  );

  -- Sync booking payment status based on total paid amounts
  select coalesce(sum(amount_etb), 0) into v_total_paid
  from public.payments
  where booking_id = v_payment.booking_id and status = 'paid';

  update public.bookings
  set payment_status = case
        when v_total_paid >= total_amount_etb and total_amount_etb > 0 then 'paid'::public.payment_status
        when v_total_paid > 0 then 'pending'::public.payment_status
        when exists (select 1 from public.payments p where p.booking_id = v_payment.booking_id and p.status = 'refunded') then 'refunded'::public.payment_status
        when exists (select 1 from public.payments p where p.booking_id = v_payment.booking_id and p.status = 'failed') then 'failed'::public.payment_status
        else 'pending'::public.payment_status
      end,
      updated_at = now()
  where id = v_payment.booking_id;

  perform public.log_audit_event(
    'payment_status_change',
    'payment',
    v_payment.id,
    jsonb_build_object(
      'booking_id', v_payment.booking_id,
      'old_status', v_old_status,
      'new_status', p_new_status
    )
  );

  return v_payment;
end;
$$;

revoke all on function public.update_payment_status_secure(uuid, public.payment_status, text) from public, anon;
grant execute on function public.update_payment_status_secure(uuid, public.payment_status, text) to authenticated;

-- ---------------------------------------------------------------------------
-- 2) Cashier/Admin: update payment method/note (no status change) with audit
-- ---------------------------------------------------------------------------
create or replace function public.update_payment_method_secure(
  p_payment_id uuid,
  p_payment_method public.payment_method,
  p_note text default null
)
returns public.payments
language plpgsql
security definer
set search_path = public
as $$
declare
  v_caller_id uuid := auth.uid();
  v_payment public.payments%rowtype;
  v_old_method public.payment_method;
begin
  if v_caller_id is null or not (public.is_cashier() or public.is_admin()) then
    raise exception 'Unauthorized: Only active cashiers or administrators can update payments.';
  end if;

  select * into v_payment from public.payments where id = p_payment_id for update;
  if not found then
    raise exception 'Payment not found.';
  end if;

  v_old_method := v_payment.method;

  update public.payments
  set method = p_payment_method,
      note = coalesce(nullif(trim(p_note), ''), note),
      updated_at = now()
  where id = p_payment_id
  returning * into v_payment;

  perform public.log_audit_event(
    'payment_method_change',
    'payment',
    v_payment.id,
    jsonb_build_object(
      'old_method', v_old_method,
      'new_method', p_payment_method
    )
  );

  return v_payment;
end;
$$;

revoke all on function public.update_payment_method_secure(uuid, public.payment_method, text) from public, anon;
grant execute on function public.update_payment_method_secure(uuid, public.payment_method, text) to authenticated;

commit;
