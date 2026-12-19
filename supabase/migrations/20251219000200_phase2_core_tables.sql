-- Phase 2: Core tables for Sumeya Hotel Flutter app
-- NOT APPLIED. Review before running in Supabase.

begin;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  phone text,
  nationality text,
  profile_image_path text,
  role public.app_role not null default 'guest',
  account_status public.account_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.staff_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  job_title text,
  department text,
  employee_code text unique,
  hired_at date,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.room_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  description text not null default '',
  base_rate_etb numeric(12,2) not null check (base_rate_etb >= 0),
  max_occupancy int not null check (max_occupancy > 0),
  amenities text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.rooms (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.room_categories(id) on delete restrict,
  room_number text not null unique,
  floor int,
  status public.room_status not null default 'available',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.room_images (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.room_categories(id) on delete cascade,
  room_id uuid references public.rooms(id) on delete cascade,
  storage_bucket text not null default 'room-images',
  storage_path text not null,
  alt_text text,
  sort_order int not null default 0,
  is_public boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint room_images_target_check check (category_id is not null or room_id is not null)
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  reference text not null unique,
  user_id uuid references public.profiles(id) on delete set null,
  category_id uuid not null references public.room_categories(id) on delete restrict,
  room_id uuid references public.rooms(id) on delete restrict,
  guest_name text not null,
  guest_email text not null,
  guest_phone text not null,
  nationality text,
  check_in_date date not null,
  check_out_date date not null,
  nights int not null check (nights > 0),
  guests_count int not null check (guests_count > 0),
  rooms_count int not null default 1 check (rooms_count > 0),
  special_requests text,
  room_rate_etb numeric(12,2) not null check (room_rate_etb >= 0),
  room_subtotal_etb numeric(12,2) not null check (room_subtotal_etb >= 0),
  discount_etb numeric(12,2) not null default 0 check (discount_etb >= 0),
  service_charge_etb numeric(12,2) not null default 0 check (service_charge_etb >= 0),
  tax_etb numeric(12,2) not null default 0 check (tax_etb >= 0),
  total_amount_etb numeric(12,2) not null check (total_amount_etb >= 0),
  currency text not null default 'ETB',
  status public.booking_status not null default 'pending',
  payment_status public.payment_status not null default 'pending',
  cancellation_reason text,
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint bookings_date_check check (check_out_date > check_in_date)
);

create table if not exists public.booking_status_history (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  old_status public.booking_status,
  new_status public.booking_status not null,
  changed_by uuid references public.profiles(id) on delete set null,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete restrict,
  user_id uuid references public.profiles(id) on delete set null,
  receipt_number text not null unique,
  amount_etb numeric(12,2) not null check (amount_etb >= 0),
  currency text not null default 'ETB',
  method public.payment_method not null,
  status public.payment_status not null default 'pending',
  provider text,
  provider_transaction_ref text,
  idempotency_key text unique,
  paid_at timestamptz,
  failed_at timestamptz,
  refunded_at timestamptz,
  note text,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null references public.payments(id) on delete cascade,
  event_type text not null,
  status public.payment_status,
  provider_event_id text unique,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  slug text unique,
  name text not null,
  description text not null default '',
  category text,
  price_etb numeric(12,2) check (price_etb is null or price_etb >= 0),
  image_path text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.service_requests (
  id uuid primary key default gen_random_uuid(),
  service_id uuid not null references public.services(id) on delete restrict,
  user_id uuid not null references public.profiles(id) on delete cascade,
  requested_for timestamptz,
  guest_name text,
  guest_phone text,
  details text,
  status public.service_request_status not null default 'pending',
  handled_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.menu_categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.menu_categories(id) on delete restrict,
  name text not null,
  description text not null default '',
  price_etb numeric(12,2) not null check (price_etb >= 0),
  image_path text,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.restaurant_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  order_number text not null unique,
  status public.restaurant_order_status not null default 'pending',
  total_amount_etb numeric(12,2) not null check (total_amount_etb >= 0),
  currency text not null default 'ETB',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.restaurant_order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.restaurant_orders(id) on delete cascade,
  menu_item_id uuid references public.menu_items(id) on delete set null,
  item_name text not null,
  unit_price_etb numeric(12,2) not null check (unit_price_etb >= 0),
  quantity int not null check (quantity > 0),
  line_total_etb numeric(12,2) not null check (line_total_etb >= 0)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type public.notification_type not null default 'system',
  title text not null,
  body text not null,
  data jsonb not null default '{}'::jsonb,
  is_read boolean not null default false,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.hotel_information (
  id text primary key default 'main',
  name text not null,
  tagline text,
  about text,
  address text,
  phone text,
  email text,
  map_url text,
  website_url text,
  facebook_url text,
  instagram_url text,
  tiktok_url text,
  updated_at timestamptz not null default now()
);

create table if not exists public.faqs (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer text not null,
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.contact_inquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text,
  message text not null,
  status text not null default 'new',
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

commit;
