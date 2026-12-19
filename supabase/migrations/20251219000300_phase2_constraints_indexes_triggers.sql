-- Phase 2: Constraints, indexes, and triggers
-- NOT APPLIED. Review before running in Supabase.

begin;

-- updated_at helper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Apply updated_at triggers
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_profiles_updated_at') THEN
    CREATE TRIGGER set_profiles_updated_at BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_staff_profiles_updated_at') THEN
    CREATE TRIGGER set_staff_profiles_updated_at BEFORE UPDATE ON public.staff_profiles
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_room_categories_updated_at') THEN
    CREATE TRIGGER set_room_categories_updated_at BEFORE UPDATE ON public.room_categories
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_rooms_updated_at') THEN
    CREATE TRIGGER set_rooms_updated_at BEFORE UPDATE ON public.rooms
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_room_images_updated_at') THEN
    CREATE TRIGGER set_room_images_updated_at BEFORE UPDATE ON public.room_images
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_bookings_updated_at') THEN
    CREATE TRIGGER set_bookings_updated_at BEFORE UPDATE ON public.bookings
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_payments_updated_at') THEN
    CREATE TRIGGER set_payments_updated_at BEFORE UPDATE ON public.payments
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_services_updated_at') THEN
    CREATE TRIGGER set_services_updated_at BEFORE UPDATE ON public.services
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_service_requests_updated_at') THEN
    CREATE TRIGGER set_service_requests_updated_at BEFORE UPDATE ON public.service_requests
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_menu_categories_updated_at') THEN
    CREATE TRIGGER set_menu_categories_updated_at BEFORE UPDATE ON public.menu_categories
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_menu_items_updated_at') THEN
    CREATE TRIGGER set_menu_items_updated_at BEFORE UPDATE ON public.menu_items
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_restaurant_orders_updated_at') THEN
    CREATE TRIGGER set_restaurant_orders_updated_at BEFORE UPDATE ON public.restaurant_orders
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'set_faqs_updated_at') THEN
    CREATE TRIGGER set_faqs_updated_at BEFORE UPDATE ON public.faqs
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
  END IF;
END $$;

-- Prevent self role/status escalation
create or replace function public.prevent_profile_privilege_escalation()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  actor_role public.app_role;
begin
  if tg_op = 'INSERT' then
    -- Only allow guest role on self-registration path; trusted admin RPC may set others via service-side SQL.
    if new.role <> 'guest' and auth.uid() is not null then
      select role into actor_role from public.profiles where id = auth.uid();
      if actor_role is distinct from 'admin' then
        raise exception 'Only admins can assign privileged roles';
      end if;
    end if;
    return new;
  end if;

  if new.role is distinct from old.role or new.account_status is distinct from old.account_status then
    select role into actor_role from public.profiles where id = auth.uid();
    if actor_role is distinct from 'admin' then
      raise exception 'Only admins can change role or account status';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists prevent_profile_privilege_escalation on public.profiles;
create trigger prevent_profile_privilege_escalation
before insert or update on public.profiles
for each row execute function public.prevent_profile_privilege_escalation();

-- Auto-create profile on auth.users insert (default guest, no privileged role from metadata)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, phone, nationality, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1)),
    coalesce(new.email, ''),
    new.raw_user_meta_data ->> 'phone',
    new.raw_user_meta_data ->> 'nationality',
    'guest'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Booking overlap prevention for active assigned rooms
alter table public.bookings
  drop constraint if exists bookings_no_overlap;
alter table public.bookings
  add constraint bookings_no_overlap
  exclude using gist (
    room_id with =,
    daterange(check_in_date, check_out_date, '[)') with &&
  )
  where (room_id is not null and status in ('pending', 'confirmed', 'checked_in'));

-- Indexes
create index if not exists idx_profiles_role on public.profiles(role);
create index if not exists idx_rooms_category_id on public.rooms(category_id);
create index if not exists idx_room_images_category_id on public.room_images(category_id);
create index if not exists idx_room_images_room_id on public.room_images(room_id);
create index if not exists idx_bookings_user_id on public.bookings(user_id);
create index if not exists idx_bookings_room_id on public.bookings(room_id);
create index if not exists idx_bookings_status_dates on public.bookings(status, check_in_date, check_out_date);
create index if not exists idx_bookings_reference on public.bookings(reference);
create index if not exists idx_booking_status_history_booking_id on public.booking_status_history(booking_id);
create index if not exists idx_payments_booking_id on public.payments(booking_id);
create index if not exists idx_payments_user_id on public.payments(user_id);
create index if not exists idx_payments_status on public.payments(status);
create index if not exists idx_service_requests_user_id on public.service_requests(user_id);
create index if not exists idx_service_requests_service_id on public.service_requests(service_id);
create index if not exists idx_menu_items_category_id on public.menu_items(category_id);
create index if not exists idx_restaurant_orders_user_id on public.restaurant_orders(user_id);
create index if not exists idx_restaurant_order_items_order_id on public.restaurant_order_items(order_id);
create index if not exists idx_notifications_user_id_created_at on public.notifications(user_id, created_at desc);
create index if not exists idx_audit_logs_actor_created_at on public.audit_logs(actor_user_id, created_at desc);

commit;
