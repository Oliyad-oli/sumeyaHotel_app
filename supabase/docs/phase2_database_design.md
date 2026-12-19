# Phase 2 — Supabase Database Design (Sumeya Hotel Flutter App)

Scope: Flutter mobile app only (`sumeya_hotel_app`). No website integration. No database changes applied in this phase.

## Design goals
- Map existing Flutter models/features to a normalized PostgreSQL schema.
- Enforce security in Postgres (RLS, grants, constraints), not only in Flutter.
- Support guest/customer flows and staff dashboards (admin/cashier/manager) with least privilege.
- Prevent privilege escalation, double-booking, and unauthorized data access.
- Keep privileged operations server-side (RPC/Edge Functions) where needed.

## Enum types
- `app_role`: `guest`, `cashier`, `manager`, `admin`
- `account_status`: `active`, `suspended`, `disabled`
- `room_status`: `available`, `occupied`, `cleaning`, `maintenance`
- `booking_status`: `pending`, `confirmed`, `cancelled`, `checked_in`, `checked_out`, `no_show`
- `payment_status`: `pending`, `paid`, `failed`, `refunded`, `void`
- `payment_method`: `cash`, `card`, `mobile_banking`, `bank_transfer`, `other`
- `service_request_status`: `pending`, `in_progress`, `completed`, `cancelled`
- `restaurant_order_status`: `pending`, `confirmed`, `preparing`, `served`, `completed`, `cancelled`
- `notification_type`: `booking`, `payment`, `service`, `restaurant`, `system`, `promotion`

## Tables (core)

### 1) profiles
- Purpose: public-safe user profile + trusted role for app authorization.
- Columns:
  - `id uuid primary key references auth.users(id) on delete cascade`
  - `full_name text not null`
  - `email text not null unique`
  - `phone text`
  - `nationality text`
  - `profile_image_path text` (Storage object path, not public URL required)
  - `role app_role not null default 'guest'`
  - `account_status account_status not null default 'active'`
  - `created_at timestamptz not null default now()`
  - `updated_at timestamptz not null default now()`
- Notes: role is NOT user-editable. New auth users get `guest` profile via trigger. Staff role changes only via trusted admin RPC/Edge Function.

### 2) staff_profiles (optional extension)
- `user_id uuid primary key references profiles(id) on delete cascade`
- `job_title text`, `department text`, `employee_code text unique`, `hired_at date`, `is_active boolean default true`, timestamps.
- Only admin/manager (limited) visibility; admin manages.

### 3) room_categories
- `id uuid primary key default gen_random_uuid()`
- `slug text not null unique` (maps existing frontend IDs like `deluxe`)
- `name text not null`
- `description text not null default ''`
- `base_rate_etb numeric(12,2) not null check (base_rate_etb >= 0)`
- `max_occupancy int not null check (max_occupancy > 0)`
- `amenities text[] not null default '{}'`
- `is_active boolean not null default true`
- timestamps
- Maps Flutter `RoomCategory`.

### 4) rooms
- `id uuid primary key default gen_random_uuid()`
- `category_id uuid not null references room_categories(id) on delete restrict`
- `room_number text not null unique`
- `floor int`
- `status room_status not null default 'available'`
- `is_active boolean not null default true`
- timestamps
- Maps Flutter `RoomUnit`.

### 5) room_images
- `id uuid primary key default gen_random_uuid()`
- `category_id uuid references room_categories(id) on delete cascade`
- `room_id uuid references rooms(id) on delete cascade`
- `storage_bucket text not null default 'room-images'`
- `storage_path text not null`
- `alt_text text`
- `sort_order int not null default 0`
- `is_public boolean not null default true`
- timestamps
- Check: category_id or room_id present.

### 6) bookings
- `id uuid primary key default gen_random_uuid()`
- `reference text not null unique`
- `user_id uuid references profiles(id) on delete set null` (guest owner)
- `category_id uuid not null references room_categories(id)`
- `room_id uuid references rooms(id)` (assigned room; nullable until assigned/confirmed depending flow)
- `guest_name text not null`
- `guest_email text not null`
- `guest_phone text not null`
- `nationality text`
- `check_in_date date not null`
- `check_out_date date not null`
- `nights int not null check (nights > 0)`
- `guests_count int not null check (guests_count > 0)`
- `rooms_count int not null default 1 check (rooms_count > 0)`
- `special_requests text`
- `room_rate_etb numeric(12,2) not null check (room_rate_etb >= 0)`
- `room_subtotal_etb numeric(12,2) not null check (room_subtotal_etb >= 0)`
- `discount_etb numeric(12,2) not null default 0 check (discount_etb >= 0)`
- `service_charge_etb numeric(12,2) not null default 0 check (service_charge_etb >= 0)`
- `tax_etb numeric(12,2) not null default 0 check (tax_etb >= 0)`
- `total_amount_etb numeric(12,2) not null check (total_amount_etb >= 0)`
- `currency text not null default 'ETB'`
- `status booking_status not null default 'pending'`
- `payment_status payment_status not null default 'pending'`
- `cancellation_reason text`
- `cancelled_at timestamptz`
- timestamps
- Constraints: `check_out_date > check_in_date`; valid status transitions handled by RPC/trigger; overlap prevention by exclusion constraint on assigned room/date range for active statuses.

### 7) booking_status_history
- `id uuid primary key default gen_random_uuid()`
- `booking_id uuid not null references bookings(id) on delete cascade`
- `old_status booking_status`
- `new_status booking_status not null`
- `changed_by uuid references profiles(id)`
- `note text`
- `created_at timestamptz not null default now()`

### 8) payments
- `id uuid primary key default gen_random_uuid()`
- `booking_id uuid not null references bookings(id) on delete restrict`
- `user_id uuid references profiles(id)` (booking owner snapshot)
- `receipt_number text not null unique`
- `amount_etb numeric(12,2) not null check (amount_etb >= 0)`
- `currency text not null default 'ETB'`
- `method payment_method not null`
- `status payment_status not null default 'pending'`
- `provider text` (e.g. chapa/manual/cash)
- `provider_transaction_ref text`
- `idempotency_key text unique`
- `paid_at timestamptz`
- `failed_at timestamptz`
- `refunded_at timestamptz`
- `note text`
- `created_by uuid references profiles(id)` (cashier/staff)
- timestamps
- Raw card data never stored.

### 9) payment_transactions (optional/detail log)
- `id uuid primary key default gen_random_uuid()`
- `payment_id uuid not null references payments(id) on delete cascade`
- `event_type text not null` (created/verified/failed/refunded/webhook)
- `status payment_status`
- `provider_event_id text unique`
- `payload jsonb not null default '{}'::jsonb` (sanitized)
- `created_at timestamptz not null default now()`

## Services / restaurant

### 10) services
- `id uuid primary key default gen_random_uuid()`
- `slug text unique`
- `name text not null`
- `description text not null default ''`
- `category text`
- `price_etb numeric(12,2)` (nullable for inquiry-only services)
- `image_path text`
- `is_active boolean not null default true`
- timestamps

### 11) service_requests
- `id uuid primary key default gen_random_uuid()`
- `service_id uuid not null references services(id)`
- `user_id uuid not null references profiles(id) on delete cascade`
- `requested_for timestamptz`
- `guest_name text`
- `guest_phone text`
- `details text`
- `status service_request_status not null default 'pending'`
- `handled_by uuid references profiles(id)`
- timestamps

### 12) menu_categories
- `id uuid primary key default gen_random_uuid()`
- `name text not null unique`
- `sort_order int not null default 0`
- `is_active boolean not null default true`
- timestamps

### 13) menu_items
- `id uuid primary key default gen_random_uuid()`
- `category_id uuid not null references menu_categories(id) on delete restrict`
- `name text not null`
- `description text not null default ''`
- `price_etb numeric(12,2) not null check (price_etb >= 0)`
- `image_path text`
- `is_available boolean not null default true`
- timestamps

### 14) restaurant_orders
- `id uuid primary key default gen_random_uuid()`
- `user_id uuid not null references profiles(id) on delete cascade`
- `order_number text not null unique`
- `status restaurant_order_status not null default 'pending'`
- `total_amount_etb numeric(12,2) not null check (total_amount_etb >= 0)`
- `currency text not null default 'ETB'`
- `notes text`
- timestamps

### 15) restaurant_order_items
- `id uuid primary key default gen_random_uuid()`
- `order_id uuid not null references restaurant_orders(id) on delete cascade`
- `menu_item_id uuid references menu_items(id)`
- `item_name text not null` (snapshot)
- `unit_price_etb numeric(12,2) not null check (unit_price_etb >= 0)`
- `quantity int not null check (quantity > 0)`
- `line_total_etb numeric(12,2) not null check (line_total_etb >= 0)`

## Notifications / contact / hotel info

### 16) notifications
- `id uuid primary key default gen_random_uuid()`
- `user_id uuid not null references profiles(id) on delete cascade`
- `type notification_type not null default 'system'`
- `title text not null`
- `body text not null`
- `data jsonb not null default '{}'::jsonb`
- `is_read boolean not null default false`
- `read_at timestamptz`
- `created_at timestamptz not null default now()`

### 17) hotel_information
- singleton or keyed config (`id text primary key default 'main'`) for name/tagline/about/address/phone/email/map/social/booking URLs/public settings. Public read.

### 18) faqs
- `id uuid primary key default gen_random_uuid()`, `question`, `answer`, `sort_order`, `is_published`, timestamps. Public read for published.

### 19) contact_inquiries
- `id uuid primary key default gen_random_uuid()`
- `name text not null`, `email text not null`, `phone text`, `subject text`, `message text not null`
- `status text not null default 'new'`
- `created_at timestamptz not null default now()`
- Insert via anon/auth with validation/rate limiting (Edge Function preferred for abuse control); readable by admin/manager.

### 20) audit_logs
- `id uuid primary key default gen_random_uuid()`
- `actor_user_id uuid references profiles(id)`
- `action text not null`
- `entity_type text not null`
- `entity_id uuid`
- `details jsonb not null default '{}'::jsonb` (sanitized)
- `created_at timestamptz not null default now()`
- No updates/deletes by app users.

## RLS strategy (least privilege)
- Enable RLS on all public tables.
- Helper functions: `is_authenticated()`, `current_role()`, `is_admin()`, `is_manager()`, `is_cashier()`, `is_staff()`.
- Profiles: user can select/update own limited columns; admin can select/manage staff profiles; no self role escalation (trigger blocks role/account_status changes by non-admin).
- Public catalog (`room_categories`, `rooms` active, `room_images` public, `services` active, menu categories/items active, hotel_information, published faqs): public read, admin/manage writes.
- Bookings: guest select/insert own (user_id = auth.uid()); guest cancel/update only via constrained RPC; staff read per role; admin/manager manage operational statuses; cashier read payment-related fields.
- Payments: cashier/admin read/manage through policies/RPC; guest read only own booking receipts/payments; no direct client "mark paid" without trusted workflow.
- Service requests/orders/notifications: owner-only read/create/update-limited; staff/admin role-specific access.
- Contact inquiries: insert allowed (prefer Edge Function), read/manage admin/manager only.
- Audit logs: insert by trusted DB function/RPC only (security definer with checks) or admin system context; select admin/manager as needed; no update/delete.
- Storage: `room-images`/`menu-images` public read; `avatars` private per-user folder; `receipts` private staff/owner access; uploads validated by policy + app.

## Critical constraints / anti-abuse
- Booking overlap prevention: exclusion constraint on `room_id` + `daterange(check_in_date, check_out_date, '[)')` for active booking statuses.
- Unique: profile email, booking reference, receipt number, order number, room number, slugs.
- Check constraints: dates, non-negative money, positive counts.
- FK integrity and indexes for all lookup columns.
- Updated_at triggers.
- Security-definer RPCs for: create booking (availability + pricing), cancel booking, assign staff role, create staff profile, create payment/receipt, confirm payment webhook event (Edge Function).

## Migration files (this phase)
- `20251219000100_phase2_extensions_enums.sql`
- `20251219000200_phase2_core_tables.sql`
- `20251219000300_phase2_constraints_indexes_triggers.sql`
- `20251219000400_phase2_rls_policies.sql`
- `20251219000500_phase2_storage_and_rpc.sql` (storage buckets/policies + trusted RPC signatures/placeholders)

No migrations applied. Manual review/approval required before any `supabase db push`/migration apply.
