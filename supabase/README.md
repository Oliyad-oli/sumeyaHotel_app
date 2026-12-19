# Sumeya Hotel App — Supabase (Flutter-only)

This folder contains Supabase database design artifacts for the **Sumeya Hotel Flutter mobile app** (`sumeya_hotel_app`).
Do not use this to modify the website project.

## Phase 2 status
- Database design and migration files prepared.
- **No migrations applied.**
- Manual review/approval required before applying to any Supabase project.

## Files
- `docs/phase2_database_design.md` — schema/RLS design summary.
- `migrations/20251219000100_phase2_extensions_enums.sql`
- `migrations/20251219000200_phase2_core_tables.sql`
- `migrations/20251219000300_phase2_constraints_indexes_triggers.sql`
- `migrations/20251219000400_phase2_rls_policies.sql`
- `migrations/20251219000500_phase2_storage_and_rpc_plan.sql`

## Before applying (manual)
1. Use a **dev/staging Supabase project** first (not production).
2. Review existing root `supabase/schema.sql` for conflicts/duplication; do not blindly apply both.
3. Back up target DB.
4. Apply migrations in order after approval.
5. Create test users/roles via trusted admin flow (never expose service-role key in Flutter).
6. Run SQL/RLS tests (Phase 4/8) before connecting production data.

## Security notes
- Flutter app may use only Supabase publishable/anon key with RLS.
- Never put service-role/secret keys or DB passwords in Flutter or Git.
- Privileged role assignment, payment confirmation, and booking conflict-safe operations must use trusted RPC/Edge Functions.
