# Phase 7 Completion Report — Migration Tooling and Validation Readiness

## Outcome

Phase 7's **migration tooling** (inventory, dry-run, export, import, verify,
resume, and reconciliation) is implemented and tested. The live production
cutover, staged rollout, server-data retirement, and real-device acceptance
testing described in the Phase 7 specification are **not** complete and remain
gated on explicit operator authorization and physical-device/network access.

No production Supabase schema, RLS policy, Storage bucket, credential, or
production data was changed or accessed. No destructive operation is enabled by
default; the CLI refuses to write a target without an explicit `--yes`
confirmation.

## Deliverables

### Migration tool (`dart run tool/migration/migrate.dart`)

Pure-Dart operator tool (no Flutter runtime required) with these modes:

| Mode | Behavior |
|---|---|
| `inspect` | Read-only source inventory: shops and per-shop customer/entry/attachment counts. |
| `dry-run` | Simulates the exact import against a throwaway in-memory SQLite database and reports expected inserts/updates/skips/errors. |
| `export` | Downloads the source inventory and writes a protected package (JSON + `SHA256SUMS`). |
| `import` | Reads a package and writes the local SQLite target; idempotent upserts keyed by stable IDs. |
| `verify` | Reconciles source vs destination and prints a human-readable report. |
| `resume` | Continues an interrupted import; skips entities recorded as complete in the target's `migration_progress` table. |

The live source (inspect/dry-run/export) reads Supabase via PostgREST and
Storage using a service-role key supplied only through the environment
variables `KHATA_SUPABASE_URL` and `KHATA_SUPABASE_SERVICE_ROLE_KEY`. These are
never committed or shipped in the mobile app.

### Source files

- `lib/tools/migration/migration_types.dart` — pure-Dart source/package models
  with JSON round-tripping.
- `lib/tools/migration/migration_mapper.dart` — exact decimal→minor-unit
  conversion (`minorUnitsFromNumeric`) and row mapping.
- `lib/tools/migration/migration_source.dart` — `MigrationSource` abstraction,
  `SupabaseMigrationSource` (PostgREST + Storage over `HttpClient`),
  `InMemoryMigrationSource`.
- `lib/tools/migration/migration_package.dart` — directory package codec with
  `SHA256SUMS` integrity verification.
- `lib/tools/migration/migration_target.dart` — SQLite target schema mirroring
  the local `shops`/`customers`/`entries` tables, plus the resumable,
  idempotent `MigrationImporter`.
- `lib/tools/migration/migration_reconciler.dart` — independent reconciliation
  (counts, balance/due/paid totals, referential integrity, duplicate IDs,
  missing attachments, shop isolation).
- `tool/migration/migrate.dart` — CLI driver.
- `test/tools/migration/migration_test.dart` — 11 focused tests.

### Data mapping guarantees

- Original IDs are preserved (text); money is converted to integer minor units
  without floating point; timestamps become UTC microseconds since epoch.
- More than two decimal places is rejected, not silently rounded.
- Foreign-key relationships are enforced (`PRAGMA foreign_keys = ON`); an
  orphaned entry is recorded as an error, never silently inserted.
- Imported baseline state is distinguished from genuine historical events (no
  fabricated event history).
- The importer never deletes source data and never reports partial success as
  full success.

## Validation results

- `flutter pub get` — succeeded (added `sqlite3` as a direct dependency).
- `flutter analyze` — clean ("No issues found!").
- `flutter test` — **60/60 pass** (49 prior + 11 migration tests).
- `dart run tool/migration/migrate.dart help` — runs; usage printed.
- End-to-end CLI smoke test: `import` then `verify` of a seeded package
  reported `VERIFY: all shops reconciled cleanly`, and `resume` correctly
  reported already-complete entities. Temporary smoke-test artifacts were
  removed afterward.

## Known limitations

1. **Production data untouched.** Per the phase rules, no destructive or live
   production operation was performed. Cutover, pilot enrollment, and
   server-data retirement require explicit authorization.
2. **Supabase numeric precision.** The source reads PostgREST JSON, where
   `numeric(14,2)` columns arrive as JSON numbers and can lose precision for
   very large values. `minorUnitsFromNumeric` rejects >2-decimal values as a
   safety net, but an exact migration should fetch `balance::text` and
   `amount::text` (documented follow-up) or use a decimal-preserving transport.
3. **Target is an operator/test SQLite file.** The import target mirrors the
   local `shops`/`customers`/`entries` schema and is suitable as a migration
   artifact and test target. Wiring it into the app's Drift `KhataDatabase` as
   the live store still requires the existing app-side bootstrap/import path
   (`LocalShopBootstrapService`) or a schema-identical Drift open; that handoff
   is not exercised by the CLI.
4. **Docker-based local Postgres validation blocked** — Docker Desktop engine
   was unavailable, so the Supabase migrations were not replayed against a
   local Postgres instance.
5. **Real-device acceptance tests not run** — two-device different-network sync,
   TURN fallback, QR onboarding on hardware, and app-restart-during-sync remain
   manual acceptance items.

## Phase boundary

Phase 7's reusable, testable migration machinery is complete and verified. The
remaining work is operational (backup/restore evidence, pilot enrollment,
staged rollout, server-data retirement, rollback drills, real-device
acceptance) and is deliberately gated on explicit authorization and access to
physical devices, networks, and a deployed TURN service.
