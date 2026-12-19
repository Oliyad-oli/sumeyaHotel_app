-- Phase 2: RLS and policies for Sumeya Hotel Flutter app
-- NOT APPLIED. Review before running in Supabase.
-- Principle: least privilege. Client-side checks are not sufficient.

begin;

-- Helper functions
create or replace function public.current_app_role()
returns public.app_role
language sql
stable
security definer
set search_path = public
as $$
  select p.role from public.profiles p where p.id = auth.uid();
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin' and p.account_status = 'active');
$$;

create or replace function public.is_manager()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'manager' and p.account_status = 'active');
$$;

create or replace function public.is_cashier()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'cashier' and p.account_status = 'active');
$$;

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid()
      and p.account_status = 'active'
      and p.role in ('admin','manager','cashier')
  );
$$;

-- Enable RLS
alter table public.profiles enable row level security;
alter table public.staff_profiles enable row level security;
alter table public.room_categories enable row level security;
alter table public.rooms enable row level security;
alter table public.room_images enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_status_history enable row level security;
alter table public.payments enable row level security;
alter table public.payment_transactions enable row level security;
alter table public.services enable row level security;
alter table public.service_requests enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.restaurant_orders enable row level security;
alter table public.restaurant_order_items enable row level security;
alter table public.notifications enable row level security;
alter table public.hotel_information enable row level security;
alter table public.faqs enable row level security;
alter table public.contact_inquiries enable row level security;
alter table public.audit_logs enable row level security;

-- PROFILES
drop policy if exists profiles_select_own_or_admin on public.profiles;
create policy profiles_select_own_or_admin on public.profiles
for select using (id = auth.uid() or public.is_admin() or public.is_manager());

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
for update using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());
-- Role/account_status escalation is blocked by trigger.

drop policy if exists profiles_insert_admin_only on public.profiles;
create policy profiles_insert_admin_only on public.profiles
for insert with check (public.is_admin() or id = auth.uid());
-- Normal user insert is handled by auth trigger; direct insert is restricted.

-- STAFF PROFILES
drop policy if exists staff_profiles_select_staff on public.staff_profiles;
create policy staff_profiles_select_staff on public.staff_profiles
for select using (public.is_admin() or public.is_manager() or user_id = auth.uid());

drop policy if exists staff_profiles_admin_write on public.staff_profiles;
create policy staff_profiles_admin_write on public.staff_profiles
for all using (public.is_admin()) with check (public.is_admin());

-- PUBLIC CATALOG (read) / ADMIN MANAGE
drop policy if exists room_categories_public_read on public.room_categories;
create policy room_categories_public_read on public.room_categories for select using (is_active = true or public.is_staff());
drop policy if exists room_categories_admin_write on public.room_categories;
create policy room_categories_admin_write on public.room_categories for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists rooms_public_read on public.rooms;
create policy rooms_public_read on public.rooms for select using (is_active = true or public.is_staff());
drop policy if exists rooms_admin_write on public.rooms;
create policy rooms_admin_write on public.rooms for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists room_images_public_read on public.room_images;
create policy room_images_public_read on public.room_images for select using (is_public = true or public.is_staff());
drop policy if exists room_images_admin_write on public.room_images;
create policy room_images_admin_write on public.room_images for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists services_public_read on public.services;
create policy services_public_read on public.services for select using (is_active = true or public.is_staff());
drop policy if exists services_admin_write on public.services;
create policy services_admin_write on public.services for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists menu_categories_public_read on public.menu_categories;
create policy menu_categories_public_read on public.menu_categories for select using (is_active = true or public.is_staff());
drop policy if exists menu_categories_admin_write on public.menu_categories;
create policy menu_categories_admin_write on public.menu_categories for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists menu_items_public_read on public.menu_items;
create policy menu_items_public_read on public.menu_items for select using (is_available = true or public.is_staff());
drop policy if exists menu_items_admin_write on public.menu_items;
create policy menu_items_admin_write on public.menu_items for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists hotel_information_public_read on public.hotel_information;
create policy hotel_information_public_read on public.hotel_information for select using (true);
drop policy if exists hotel_information_admin_write on public.hotel_information;
create policy hotel_information_admin_write on public.hotel_information for all using (public.is_admin()) with check (public.is_admin());

drop policy if exists faqs_public_read on public.faqs;
create policy faqs_public_read on public.faqs for select using (is_published = true or public.is_staff());
drop policy if exists faqs_admin_write on public.faqs;
create policy faqs_admin_write on public.faqs for all using (public.is_admin()) with check (public.is_admin());

-- BOOKINGS
drop policy if exists bookings_select_own_or_staff on public.bookings;
create policy bookings_select_own_or_staff on public.bookings
for select using (user_id = auth.uid() or public.is_admin() or public.is_manager() or public.is_cashier());

drop policy if exists bookings_insert_own on public.bookings;
create policy bookings_insert_own on public.bookings
for insert with check (user_id = auth.uid());

drop policy if exists bookings_update_own_or_staff on public.bookings;
create policy bookings_update_own_or_staff on public.bookings
for update using (user_id = auth.uid() or public.is_admin() or public.is_manager() or public.is_cashier())
with check (user_id = auth.uid() or public.is_admin() or public.is_manager() or public.is_cashier());
-- Sensitive transitions/pricing should be moved to RPC in Phase 4.

drop policy if exists bookings_admin_delete on public.bookings;
create policy bookings_admin_delete on public.bookings for delete using (public.is_admin());

drop policy if exists booking_status_history_select_staff_or_owner on public.booking_status_history;
create policy booking_status_history_select_staff_or_owner on public.booking_status_history
for select using (
  public.is_staff() or exists (select 1 from public.bookings b where b.id = booking_id and b.user_id = auth.uid())
);
drop policy if exists booking_status_history_insert_staff on public.booking_status_history;
create policy booking_status_history_insert_staff on public.booking_status_history
for insert with check (public.is_staff());

-- PAYMENTS
drop policy if exists payments_select_owner_or_staff on public.payments;
create policy payments_select_owner_or_staff on public.payments
for select using (
  public.is_admin() or public.is_manager() or public.is_cashier()
  or user_id = auth.uid()
  or exists (select 1 from public.bookings b where b.id = booking_id and b.user_id = auth.uid())
);

drop policy if exists payments_insert_staff on public.payments;
create policy payments_insert_staff on public.payments
for insert with check (public.is_admin() or public.is_cashier());

drop policy if exists payments_update_staff on public.payments;
create policy payments_update_staff on public.payments
for update using (public.is_admin() or public.is_cashier())
with check (public.is_admin() or public.is_cashier());

drop policy if exists payment_transactions_select_staff on public.payment_transactions;
create policy payment_transactions_select_staff on public.payment_transactions
for select using (public.is_admin() or public.is_cashier() or public.is_manager());
drop policy if exists payment_transactions_insert_staff on public.payment_transactions;
create policy payment_transactions_insert_staff on public.payment_transactions
for insert with check (public.is_admin() or public.is_cashier());

-- SERVICE REQUESTS
drop policy if exists service_requests_select_own_or_staff on public.service_requests;
create policy service_requests_select_own_or_staff on public.service_requests
for select using (user_id = auth.uid() or public.is_admin() or public.is_manager());
drop policy if exists service_requests_insert_own on public.service_requests;
create policy service_requests_insert_own on public.service_requests
for insert with check (user_id = auth.uid());
drop policy if exists service_requests_update_own_or_staff on public.service_requests;
create policy service_requests_update_own_or_staff on public.service_requests
for update using (user_id = auth.uid() or public.is_admin() or public.is_manager())
with check (user_id = auth.uid() or public.is_admin() or public.is_manager());

-- RESTAURANT ORDERS
drop policy if exists restaurant_orders_select_own_or_staff on public.restaurant_orders;
create policy restaurant_orders_select_own_or_staff on public.restaurant_orders
for select using (user_id = auth.uid() or public.is_admin() or public.is_manager());
drop policy if exists restaurant_orders_insert_own on public.restaurant_orders;
create policy restaurant_orders_insert_own on public.restaurant_orders
for insert with check (user_id = auth.uid());
drop policy if exists restaurant_orders_update_own_or_staff on public.restaurant_orders;
create policy restaurant_orders_update_own_or_staff on public.restaurant_orders
for update using (user_id = auth.uid() or public.is_admin() or public.is_manager())
with check (user_id = auth.uid() or public.is_admin() or public.is_manager());

drop policy if exists restaurant_order_items_select_own_or_staff on public.restaurant_order_items;
create policy restaurant_order_items_select_own_or_staff on public.restaurant_order_items
for select using (
  exists (select 1 from public.restaurant_orders o where o.id = order_id and (o.user_id = auth.uid() or public.is_admin() or public.is_manager()))
);
drop policy if exists restaurant_order_items_insert_own on public.restaurant_order_items;
create policy restaurant_order_items_insert_own on public.restaurant_order_items
for insert with check (
  exists (select 1 from public.restaurant_orders o where o.id = order_id and o.user_id = auth.uid())
);

-- NOTIFICATIONS
drop policy if exists notifications_select_own on public.notifications;
create policy notifications_select_own on public.notifications for select using (user_id = auth.uid() or public.is_admin());
drop policy if exists notifications_insert_admin_or_system on public.notifications;
create policy notifications_insert_admin_or_system on public.notifications for insert with check (public.is_admin());
drop policy if exists notifications_update_own on public.notifications;
create policy notifications_update_own on public.notifications
for update using (user_id = auth.uid()) with check (user_id = auth.uid());

-- CONTACT INQUIRIES
drop policy if exists contact_inquiries_insert_anyone on public.contact_inquiries;
create policy contact_inquiries_insert_anyone on public.contact_inquiries for insert with check (true);
drop policy if exists contact_inquiries_select_staff on public.contact_inquiries;
create policy contact_inquiries_select_staff on public.contact_inquiries for select using (public.is_admin() or public.is_manager());
drop policy if exists contact_inquiries_update_staff on public.contact_inquiries;
create policy contact_inquiries_update_staff on public.contact_inquiries for update using (public.is_admin() or public.is_manager()) with check (public.is_admin() or public.is_manager());

-- AUDIT LOGS
drop policy if exists audit_logs_select_admin_manager on public.audit_logs;
create policy audit_logs_select_admin_manager on public.audit_logs for select using (public.is_admin() or public.is_manager());
drop policy if exists audit_logs_insert_none_direct on public.audit_logs;
create policy audit_logs_insert_none_direct on public.audit_logs for insert with check (false);
-- Inserts should be performed by security definer functions/RPCs after authorization checks.

commit;
