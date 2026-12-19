-- Phase 2: Extensions and enums for Sumeya Hotel Flutter app
-- NOT APPLIED. Review before running in Supabase.

begin;

create extension if not exists pgcrypto;
create extension if not exists btree_gist;

do $$ begin
  create type public.app_role as enum ('guest', 'cashier', 'manager', 'admin');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.account_status as enum ('active', 'suspended', 'disabled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.room_status as enum ('available', 'occupied', 'cleaning', 'maintenance');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.booking_status as enum ('pending', 'confirmed', 'cancelled', 'checked_in', 'checked_out', 'no_show');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.payment_status as enum ('pending', 'paid', 'failed', 'refunded', 'void');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.payment_method as enum ('cash', 'card', 'mobile_banking', 'bank_transfer', 'other');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.service_request_status as enum ('pending', 'in_progress', 'completed', 'cancelled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.restaurant_order_status as enum ('pending', 'confirmed', 'preparing', 'served', 'completed', 'cancelled');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.notification_type as enum ('booking', 'payment', 'service', 'restaurant', 'system', 'promotion');
exception when duplicate_object then null; end $$;

commit;
