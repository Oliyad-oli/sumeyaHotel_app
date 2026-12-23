# Sumeya Hotel App — Supabase (Flutter-only)

This folder contains Supabase database design artifacts for the **Sumeya Hotel Flutter mobile app** (`sumeya_hotel_app`).
Do not use this to modify the website project.

## Phase status
- **Phase 2:** Database design and migration files prepared.
- **Phase 3:** Flutter Supabase initialization and authentication implemented and unit-tested.
- **Phase 4:** Hardened grants, column-level restrictions, tightened RLS policies, trusted `SECURITY DEFINER` RPCs, audit-log protection, and SQL security test suite prepared.
- **Phase 5:** Customer modules connected to Supabase (rooms/bookings/services/restaurant/notifications/contact/profile) with safe fallbacks.
- **Phase 6:** Staff modules connected (Cashier/Admin/Manager) using RLS-scoped reads and trusted RPCs for sensitive actions; admin dialog lifecycle crash fixed.
- **Phase 7:** Hardening pass (README/run notes, migration checklist updated, remaining risks documented). No destructive DB changes applied by agent.
- **Migrations are prepared in-repo; apply/review on Supabase dev/staging before production use.**

## Files
- `docs/phase2_database_design.md` — schema/RLS design summary.
- `migrations/20251219000100_phase2_extensions_enums.sql`
- `migrations/20251219000200_phase2_core_tables.sql`
- `migrations/20251219000300_phase2_constraints_indexes_triggers.sql`
- `migrations/20251219000400_phase2_rls_policies.sql`
- `migrations/20251219000500_phase2_storage_and_rpc_plan.sql`
- `migrations/20260330000600_phase4_security_rpc_grants.sql` — hardened grants, RLS policy replacements, trusted RPCs (`assign_staff_role`, `set_account_status_secure`, `create_booking_secure`, `cancel_booking_secure`, `update_booking_status_secure`, `record_payment_secure`, `create_restaurant_order_secure`, `update_restaurant_order_status_secure`), and internal `log_audit_event`.
- `migrations/20260330000700_phase6_staff_ops_rpcs.sql` — Phase 6 staff payment-management RPCs (`update_payment_status_secure`, `update_payment_method_secure`) with role checks, status-transition validation, booking payment-status sync, and audit logging. **Review/apply on dev/staging before using cashier refund/fail/method-change actions against Supabase.**
- `seeds/seed_rooms_catalog.sql` — DEV/STAGING seed for real UUID `room_categories`/`rooms` rows (required before live Supabase booking if catalog tables are empty).
- `tests/phase4_rls_security_tests.sql` — transactional SQL security test suite (ends with `rollback;`, run ONLY on dev/staging).
- `tests/phase6_staff_rpc_tests.sql` — transactional Phase 6 payment RPC tests (ends with `rollback;`, run ONLY on dev/staging).

## Before applying (manual)
1. Use a **dev/staging Supabase project** first (not production).
2. Back up target DB.
3. Apply migrations in timestamp order (`20251219000100` through `20260330000700`) after review (includes Phase 4 + Phase 6 RPC hardening).
4. Run `tests/phase4_rls_security_tests.sql` against dev/staging and confirm all 9 test groups print `PASS`.
5. Create the initial admin account via Supabase Auth Dashboard, then promote that user once via the Supabase SQL Editor (service context) — never expose service-role key in Flutter.
6. Verify Storage policies and configure auth email confirmation/redirects in the Supabase Dashboard.
7. For Phase 6 cashier status/method updates, ensure `20260330000700_phase6_staff_ops_rpcs.sql` is applied (otherwise `record_payment_secure` works from Phase 4, but refund/fail/method-change RPCs will be missing).

## Security notes
- Flutter app may use only Supabase publishable/anon key with RLS.
- Never put service-role/secret keys or DB passwords in Flutter or Git.
- Privileged role assignment, payment confirmation, and booking conflict-safe operations must use trusted RPC/Edge Functions.

  flutter run -d chrome --dart-define-from-file=config/supabase.json
