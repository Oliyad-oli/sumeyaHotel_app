-- Phase 2: Storage buckets/policies and trusted RPC plan
-- NOT APPLIED. Review before running in Supabase.
-- NOTE: Some statements require Supabase storage schema privileges.

begin;

-- Storage buckets (public/private)
insert into storage.buckets (id, name, public)
values
  ('room-images', 'room-images', true),
  ('menu-images', 'menu-images', true),
  ('service-images', 'service-images', true),
  ('avatars', 'avatars', false),
  ('receipts', 'receipts', false)
on conflict (id) do nothing;

-- Storage policies (review carefully before apply)
drop policy if exists public_room_images_read on storage.objects;
create policy public_room_images_read on storage.objects
for select using (bucket_id in ('room-images', 'menu-images', 'service-images'));

drop policy if exists admin_manage_public_hotel_images on storage.objects;
create policy admin_manage_public_hotel_images on storage.objects
for all using (
  bucket_id in ('room-images','menu-images','service-images') and public.is_admin()
) with check (
  bucket_id in ('room-images','menu-images','service-images') and public.is_admin()
);

drop policy if exists avatars_owner_select on storage.objects;
create policy avatars_owner_select on storage.objects
for select using (
  bucket_id = 'avatars' and (owner = auth.uid() or public.is_admin())
);

drop policy if exists avatars_owner_insert on storage.objects;
create policy avatars_owner_insert on storage.objects
for insert with check (
  bucket_id = 'avatars' and owner = auth.uid()
);

drop policy if exists avatars_owner_update on storage.objects;
create policy avatars_owner_update on storage.objects
for update using (
  bucket_id = 'avatars' and owner = auth.uid()
) with check (
  bucket_id = 'avatars' and owner = auth.uid()
);

drop policy if exists avatars_owner_delete on storage.objects;
create policy avatars_owner_delete on storage.objects
for delete using (
  bucket_id = 'avatars' and (owner = auth.uid() or public.is_admin())
);

drop policy if exists receipts_staff_or_owner_select on storage.objects;
create policy receipts_staff_or_owner_select on storage.objects
for select using (
  bucket_id = 'receipts' and (public.is_admin() or public.is_cashier() or public.is_manager() or owner = auth.uid())
);

drop policy if exists receipts_staff_insert on storage.objects;
create policy receipts_staff_insert on storage.objects
for insert with check (
  bucket_id = 'receipts' and (public.is_admin() or public.is_cashier())
);

-- Trusted RPC placeholders/signatures (implement in Phase 4/5/6)
-- 1) create_booking_secure(...) -> validates availability, calculates price server-side, inserts booking atomically
-- 2) cancel_booking_secure(booking_id uuid, reason text) -> owner/admin/manager with rules
-- 3) assign_staff_role(target_user_id uuid, new_role public.app_role, ...) -> admin only, audited
-- 4) record_payment_secure(...) -> cashier/admin only, idempotent, audited
-- 5) confirm_payment_webhook_secure(...) -> Edge Function/service role only

commit;
