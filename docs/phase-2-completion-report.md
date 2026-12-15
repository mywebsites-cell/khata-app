# Phase 2 Completion Report

## Outcome

Phase 2 adds local SQLite persistence for the entities that exist in the application today: shops/settings, customers, and due/payment entries. Existing UI repository contracts remain in place. Supabase Auth remains active, and authenticated Supabase reads are retained only for an explicit, resumable initial-data bootstrap.

This is an intermediate build, not a production cutover. New local records and edits do not synchronize to Supabase or another phone. Phase 3 and later have not been started.

## Technology and data mapping

- Flutter/Dart app, using Drift 2.33.0 for typed SQLite tables, transactions, streams and schema versioning.
- `path_provider` stores `khata.sqlite` and attachment files under the app-private application-support directory.
- `shops`: account ID and shop settings.
- `customers`: existing stable ID, shop ID, name, phone, remote photo URL, private local photo path, integer-minor-unit balance, UTC timestamps, revision, tombstone and local-change marker.
- `entries`: existing stable ID, shop/customer IDs, due/paid type, integer-minor-unit amount, note, receipt URL/local path, UTC timestamp, revision, tombstone and local-change marker.
- `bootstrap_progress`: shop/entity cursor, completion status and update timestamp.
- The local money bound now matches the existing PostgreSQL `numeric(14,2)` capacity; no conversion through `double` is used.
- SQLite schema version is 1. No previous local schema version has been released by this app. Unsupported upgrades fail explicitly. The clean-install schema and reopen behavior are tested; a historical upgrade path could not be exercised.

## Repository and data flow

`AppDependencies` binds UI contracts to `LocalAccountRepository`, `LocalCustomerRepository`, `LocalSettingsRepository`, `LocalTransactionRepository`, and `LocalAttachmentRepository`. Supabase Auth remains bound to `SupabaseAuthRepository`.

After authentication, `_ShopBootstrapGate` invokes `LocalShopBootstrapService`. The service imports shop settings, paginated customers, paginated entries and attachments in dependency order. It retains stable IDs, stores progress with each page transaction, preserves local changes, and checks customer balances against imported entries before marking bootstrap complete. Network/storage failure remains visible with retry and an explicit continue-with-local-data option.

The Supabase adapter uses the authenticated client, filters reads by shop ID, validates ownership fields, and downloads only from the existing `photos` bucket path. Bootstrap is not a point-in-time database snapshot; concurrent remote edits may race with pagination and must be reconciled in a future sync phase.

## Files created

- `lib/features/account/domain/shop_bootstrap_service.dart`
- `lib/infrastructure/local_database/khata_database.dart`
- `lib/infrastructure/local_database/khata_database.g.dart` (generated)
- `lib/infrastructure/local_database/local_account_repository.dart`
- `lib/infrastructure/local_database/local_attachment_repository.dart`
- `lib/infrastructure/local_database/local_attachment_store.dart`
- `lib/infrastructure/local_database/local_customer_repository.dart`
- `lib/infrastructure/local_database/local_database_error_mapper.dart`
- `lib/infrastructure/local_database/local_settings_repository.dart`
- `lib/infrastructure/local_database/local_shop_bootstrap_service.dart`
- `lib/infrastructure/local_database/local_transaction_repository.dart`
- `lib/infrastructure/supabase/supabase_shop_bootstrap_remote_data_source.dart`
- `test/infrastructure/local_database/khata_database_test.dart`
- `test/infrastructure/local_database/local_repositories_test.dart`
- `test/infrastructure/supabase/shop_bootstrap_remote_data_source_test.dart`
- `docs/phase-2-completion-report.md`

## Files modified

- Dependencies: `pubspec.yaml`, `pubspec.lock`.
- Composition/startup: `lib/app/app_dependencies.dart`, `lib/main.dart`.
- Money/model/image support: `lib/core/money.dart`, `lib/features/customers/domain/customer.dart`, `lib/features/transactions/domain/due_entry.dart`, `lib/widgets/customer_avatar.dart`.
- Screens: `lib/screens/customer_list_screen.dart`, `lib/screens/customer_detail_screen.dart`, `lib/screens/add_edit_customer_screen.dart`.
- Tests: `test/core/money_test.dart`, `test/app/khata_app_test.dart`.
- Architecture docs: `docs/architecture.md`, `docs/current-system-map.md`, `docs/repository-contracts.md`, `docs/supabase-dependencies.md`.

## Existing behavior retained

- Email/password Supabase authentication and session observation.
- Customer listing, filtering, details, create/edit and customer photos.
- Due/payment entry, history, receipt images and entry deletion (represented locally as a tombstone).
- Customer balances, total receivable calculation, settings, and WhatsApp reminder workflows.

Local photo/receipt files replace remote uploads in active Phase 2 repositories. Existing remote media is copied during bootstrap.

## Tests and build

Executed successfully:

- `flutter analyze` — no issues.
- `flutter test` — all 31 tests passed, including SQLite schema/foreign-key/reopen tests, local customer shop isolation, settings, atomic transaction balance changes, bootstrap retry/idempotency and mocked Supabase bootstrap reads/attachment download.
- `flutter build apk --debug` — completed and generated `build/app/outputs/flutter-apk/app-debug.apk`.
- `dart run build_runner build --delete-conflicting-outputs` — completed; the installed build_runner reported that this option was removed and ignored, then generated Drift outputs successfully.

Tests use in-memory/temporary SQLite and mocked Supabase HTTP. No live Supabase authentication, deployed RLS, real Storage download, production data import, or multi-device behavior was exercised. The APK build verifies the Android debug target only.

## Security, data and remaining constraints

- No production Supabase table/schema/RLS/bucket/configuration or user data was changed.
- SQLite and attachments are private app-sandbox files but are not application-encrypted. Device OS encryption is relied upon; no encryption key was introduced.
- No suppliers, inventory, sales, purchases or expenses exist in the inspected project and none were added.
- There is no durable upload queue or device-to-device synchronization. A local write is local to that phone.
- Bootstrap pagination does not provide a consistent remote snapshot.
- There is no prior released local database schema; only version-1 creation/reopen is automated. A real sequential upgrade migration must be added and tested when a schema change is introduced.
- Live offline app restart on a physical device was not tested; durability is covered by a temporary file-backed SQLite close/reopen test.

## Phase boundary

Phase 2 remains the current stopping point. Do not proceed to Phase 3 until the user accepts the remaining verification limitations and the production release plan accounts for local-only writes, unencrypted SQLite, bootstrap races, and the lack of a historical schema migration.
