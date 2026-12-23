# Sumeya Hotel App — Updates & Integration Notes

## Overview
Sumeya Hotel is a Flutter mobile app for guests and hotel staff (Admin, Cashier, Manager).
The app uses Supabase for authentication, database, and role-based access (RLS/RPC).

## Recent updates (this pass)
- **Global theme fixed:** Theme mode (Light/Dark/System) is controlled by `settingsProvider` and applied globally via `MaterialApp.router` in `lib/app.dart`.
- **Settings cleanup:** Removed duplicate Theme control from Application Settings and removed the non-functional Language selector from Settings and Profile.
- **Navigation fix:** Removed Settings -> Profile loop links; Profile opens Settings directly and back navigation returns cleanly.
- **Branding:** Hotel name kept consistent as **Sumeya Hotel**. About dialog updated to describe Sumeya Hotel and credits the app as developed by **Oliyad Dandena**.
- **Live data / no demo rows in Supabase mode:** Admin/Cashier dashboards start empty and load live Supabase data when Supabase is configured (no seeded demo staff/payment records shown in Supabase mode).
- **Refresh:** Added AppBar refresh action (and pull-to-refresh wrapper) on Admin, Manager, and Cashier dashboards to reload latest Supabase data.
- **Dashboard layout:** Staff dashboard content is centered in a constrained, scrollable vertical layout for clearer reading.
- **Auth screen UX:** Added safe back button on Account Access screen (`canPop` -> pop, else go Home).
- **Booking safety:** Prevents sending non-UUID mock category IDs to `create_booking_secure`; shows a clear message when live room catalog is not synced/seeded.

## Supabase integration
- Client: `supabase_flutter` (`lib/data/services/supabase_service.dart`)
- Config: `--dart-define` or `config/supabase.json` (anon/publishable key only; never service-role key)
- Auth: Supabase Auth (sign up/in/out/reset/profile update)
- DB access: RLS-protected tables + trusted `SECURITY DEFINER` RPCs for sensitive operations
- Key RPCs:
  - `create_booking_secure`, `cancel_booking_secure`, `update_booking_status_secure`
  - `record_payment_secure`, `update_payment_status_secure`, `update_payment_method_secure`
  - `assign_staff_role`, `set_account_status_secure`
  - `create_restaurant_order_secure`, `update_restaurant_order_status_secure`

## Run (local)
```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=config/supabase.json
```

## Supabase manual setup (required)
1. Apply migrations in order (dev/staging first): `supabase/migrations/20251219000100` ... `20260330000700`.
2. Run `supabase/seeds/seed_rooms_catalog.sql` if room categories/rooms are empty (required for live UUID booking IDs).
3. Run SQL tests (dev/staging only):
   - `supabase/tests/phase4_rls_security_tests.sql`
   - `supabase/tests/phase6_staff_rpc_tests.sql`
4. Configure Auth email redirects/confirmation in Supabase Dashboard.
5. Create staff users via Supabase Auth/Dashboard invite flow, then assign roles using admin RPC/UI.

## Security notes
- Do not commit service-role keys or secrets.
- Client uses anon key only; sensitive writes go through RLS/RPC.
- Do not apply destructive DB changes without review/approval.
