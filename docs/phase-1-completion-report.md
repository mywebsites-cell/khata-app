# Phase 1 Completion Report

## Outcome

Phase 1 repository separation is implemented. Existing Supabase-backed behavior remains the active data source behind repository interfaces. No SQLite database, offline write queue, event synchronization, QR onboarding, WebRTC, signaling, or E2E encryption was implemented.

No Supabase configuration, schema, RLS policy, Storage bucket, authentication credential, or user data was changed.

## Architecture changes

- Added application-level authentication identity and `AuthRepository`.
- Added `AccountRepository`, `CustomerRepository`, `TransactionRepository`, `SettingsRepository`, and `AttachmentRepository`.
- Added Supabase-backed implementations and isolated Supabase row mappers under `lib/infrastructure/supabase/`.
- Replaced screen dependencies on `AuthService`/`KhataService` with domain repository interfaces.
- Added `AppDependencies` as the composition root and kept Supabase implementation selection there.
- Moved the customer, transaction, and settings domain models into their feature folders. Database serialization now belongs to infrastructure mappers.
- Added fixed-minor-unit `Money` and centralized balance calculations, preserving two-decimal database behavior.
- Added categorized application errors, safe user-facing messages, operation/type-only diagnostic logging, and stream error UI.
- Added future-only connectivity, sync status, device identity, and remote coordination contracts. These are not implemented, registered, or presented as active functionality.
- Added `http` as a test-only direct dependency to mock Supabase repository HTTP calls without a live backend.

## Repository interfaces implemented

- `AuthRepository`
- `AccountRepository`
- `CustomerRepository`
- `TransactionRepository`
- `SettingsRepository`
- `AttachmentRepository`

No inventory or reporting repository was introduced because those features do not exist in the current app. No placeholder repository was added to production code; lightweight fake repositories are used only as widget-test fixtures.

## Existing features preserved

- Email/password sign-up, sign-in, persistent session observation, and sign-out.
- Customer listing, name/phone filtering, customer create/update, and customer-photo upload/display.
- Customer balance display and total-positive-receivable summary.
- Due and payment recording, server timestamp behavior, receipt upload/display, ledger history, and entry deletion.
- Realtime streams for shop settings, customers, and entries.
- Shop settings and WhatsApp reminder prefill/open behavior.
- Existing Supabase table names, RPC names, image bucket/path conventions, and database-side atomic balance updates.

The local Supabase API-disabled configuration mismatch and missing configured seed file remain unchanged. Live sign-in, database reads/writes, Realtime, and Storage were not exercised in this phase.

## Supabase dependencies

Supabase remains the active implementation for Auth, PostgreSQL/PostgREST, atomic entry RPCs, Realtime, and Storage. Screens and feature-domain contracts no longer make Supabase calls. See [`supabase-dependencies.md`](./supabase-dependencies.md) for the current mapping and unchanged configuration findings.

## Tests and verification

Baseline before the refactor:

- `flutter test`: passed, 7 existing tests.
- `flutter analyze`: passed with no issues.

After the refactor:

- Focused mocked Supabase repository tests: passed, 8 tests covering authentication error mapping, account/customer/settings/transaction/attachment requests, and authorization error presentation.
- Final `flutter test`: passed, 22 tests covering Money, formatting/WhatsApp/filter behavior, balance calculations, Supabase row mappers, repository HTTP requests, error mapping, and authenticated customer-list-to-ledger navigation with test doubles.
- Final `flutter analyze`: passed with no issues.
- Final `flutter build apk --debug`: passed.

No live-backend, end-to-end UI, deployed RLS, or multi-device Realtime tests were run. Storage and Auth repository requests were tested against mocked HTTP only. Those behaviors are **not claimed as live-verified**.

## Files created

### Documentation

- `docs/architecture.md`
- `docs/current-system-map.md`
- `docs/repository-contracts.md`
- `docs/supabase-dependencies.md`
- `docs/phase-1-completion-report.md`

### Core

- `lib/core/money.dart`
- `lib/core/errors/app_exception.dart`
- `lib/core/errors/app_error_presenter.dart`
- `lib/core/logging/app_logger.dart`
- `lib/core/offline/connectivity_status_repository.dart`
- `lib/core/offline/synchronization_status_repository.dart`
- `lib/core/utilities/formatters.dart`

### Feature domain contracts and models

- `lib/features/account/domain/account_repository.dart`
- `lib/features/attachments/domain/attachment_payload.dart`
- `lib/features/attachments/domain/attachment_repository.dart`
- `lib/features/authentication/domain/auth_identity.dart`
- `lib/features/authentication/domain/auth_repository.dart`
- `lib/features/customers/domain/balance_calculator.dart`
- `lib/features/customers/domain/customer.dart`
- `lib/features/customers/domain/customer_repository.dart`
- `lib/features/customers/domain/customer_search.dart`
- `lib/features/settings/domain/settings_repository.dart`
- `lib/features/settings/domain/shop_settings.dart`
- `lib/features/synchronization/domain/coordination_signal.dart`
- `lib/features/synchronization/domain/device_identity.dart`
- `lib/features/synchronization/domain/device_identity_repository.dart`
- `lib/features/synchronization/domain/remote_coordination_service.dart`
- `lib/features/transactions/domain/due_entry.dart`
- `lib/features/transactions/domain/transaction_repository.dart`

### Supabase infrastructure and composition

- `lib/app/app_dependencies.dart`
- `lib/infrastructure/supabase/supabase_error_mapper.dart`
- `lib/infrastructure/supabase/mappers/customer_mapper.dart`
- `lib/infrastructure/supabase/mappers/due_entry_mapper.dart`
- `lib/infrastructure/supabase/mappers/shop_settings_mapper.dart`
- `lib/infrastructure/supabase/repositories/supabase_account_repository.dart`
- `lib/infrastructure/supabase/repositories/supabase_attachment_repository.dart`
- `lib/infrastructure/supabase/repositories/supabase_auth_repository.dart`
- `lib/infrastructure/supabase/repositories/supabase_customer_repository.dart`
- `lib/infrastructure/supabase/repositories/supabase_settings_repository.dart`
- `lib/infrastructure/supabase/repositories/supabase_transaction_repository.dart`
- `lib/shared/widgets/async_error_view.dart`

### Tests

- `test/core/money_test.dart`
- `test/core/utilities/formatters_test.dart`
- `test/features/customers/balance_calculator_test.dart`
- `test/infrastructure/supabase/mappers_test.dart`
- `test/infrastructure/supabase/repositories_test.dart`

## Files modified

- `README.md`
- `TECHNICAL-AUDIT.md` (marked as a pre-Phase 1 baseline and linked to current architecture docs)
- `pubspec.yaml`
- `pubspec.lock`
- `lib/main.dart`
- `lib/screens/add_edit_customer_screen.dart`
- `lib/screens/add_entry_screen.dart`
- `lib/screens/customer_detail_screen.dart`
- `lib/screens/customer_list_screen.dart`
- `lib/screens/login_screen.dart`
- `lib/screens/settings_screen.dart`
## Files retired after migration to the new locations

- `lib/models/customer.dart`
- `lib/models/due_entry.dart`
- `lib/models/shop_settings.dart`
- `lib/services/auth_service.dart`
- `lib/services/khata_service.dart`
- `lib/utils/formatters.dart`
- `test/widget_test.dart` (its existing cases were retained and expanded across focused test files)

## Known issues and remaining technical debt

- No local operational database exists yet; the app is not offline-first.
- The future-only connectivity, sync status, device identity, and signaling contracts have no implementation.
- Production Auth, RLS, Storage, and Realtime behavior remains unverified because no live project was accessed.
- Supabase local config still has the API disabled, TLS disabled, and a configured `seed.sql` path with no matching file identified.
- The `photos` bucket remains public; this known security finding was outside the Phase 1 authorization to change and was not altered.
- The app remains platform-dependent on `dart:io` for image files; web support is not established.
- Supabase-backed repository integration tests require a safe test backend or a dedicated HTTP mock seam. No existing production/local user data was reset or modified to create such a test environment.
- An uncertain retry of transaction recording can still duplicate an entry because the database-generated entry ID is not an idempotency key. Resolving this safely requires a compatible database/API change and is deferred.

## Phase 2 readiness

**Phase 2 can begin behind the new repository contracts.** Keep Supabase repositories active while implementing and testing SQLite storage and data migration. Do not remove Supabase operational reads/writes or claim offline operation until local persistence, data reconciliation, and migration have been verified.
