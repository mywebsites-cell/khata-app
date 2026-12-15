# Khata Application Technical Audit

**Audit date:** 2026-12-02  
**Snapshot:** This report documents the pre-Phase 1 baseline. The app has since been refactored; see [`docs/current-system-map.md`](./docs/current-system-map.md) and [`docs/phase-1-completion-report.md`](./docs/phase-1-completion-report.md) for the current architecture and Phase 1 result.  
**Scope at audit time:** Read-only source review. No source code, configuration, schemas, migrations, or user data were changed during that audit. No live Supabase project was accessed. Production deployment state and production data therefore remain unverified.

## 1. Executive Summary

This is a Flutter/Dart Khata app backed by Supabase Auth, PostgreSQL, Storage, and Realtime. It has customer records, due/payment entries, stored balances, receipt and customer photos, and a WhatsApp reminder action.

The current “shared account” design is **one shared email/password login** used on multiple devices—not separate brother/member accounts with roles. Customer and transaction data live on the Supabase backend; there is no local Khata database, offline write queue, or peer-to-peer sync.

The key upgrade constraint is that the current UI and services call Supabase directly. Replacing server-backed records with a local event store and peer synchronization would affect authentication, data access, customer/entry models, image storage, and the screens that display them.

## 2. Current Technology Stack

- **Frontend:** Flutter with Dart. The audit environment reported Flutter 3.41.8 and Dart 3.11.5. The project’s Dart SDK constraint is in [`pubspec.yaml`](./pubspec.yaml).
- **Backend:** Supabase-managed Auth, PostgREST, Realtime, Storage, and PostgreSQL. No custom application server or custom HTTP route layer was found in the inspected source.
- **Database:** PostgreSQL. The local Supabase config specifies major version 17 in [`supabase/config.jsonc`](./supabase/config.jsonc).
- **Supabase client:** `supabase_flutter` is declared in [`pubspec.yaml`](./pubspec.yaml) and resolved as 2.18.3 in [`pubspec.lock`](./pubspec.lock). Provider, `image_picker`, `url_launcher`, and `intl` are also declared.
- **Languages/configuration:** Dart for the app, SQL for schema/functions, plus platform XML, Kotlin/Gradle, YAML, and JSONC files.
- **Platforms:** Android and iOS project files exist. A web scaffold exists, but web support is not established: app code imports `dart:io` and uses `File`, which is not supported in a standard Flutter web build.
- **Hosting/deployment:** The repository describes local Docker/Supabase development in [`README.md`](./README.md). No hosted project link, production deployment configuration, or deployment pipeline was identified. The application defaults to a local endpoint in [`lib/supabase_config.dart`](./lib/supabase_config.dart).
- **Main entry point and composition:** [`lib/main.dart`](./lib/main.dart) initializes Supabase, registers `AuthService` and `KhataService` with Provider, and routes users through `_AuthGate`.
- **Important code areas:** [`lib/screens/`](./lib/screens/), [`lib/services/`](./lib/services/), [`lib/models/`](./lib/models/), [`lib/utils/`](./lib/utils/), and [`supabase/`](./supabase/).

## 3. Existing Authentication Architecture

- **Sign-up and login:** Email and password only. The login screen switches between sign-in and sign-up in [`lib/screens/login_screen.dart`](./lib/screens/login_screen.dart). The form performs basic client-side checks, including a minimally shaped email and a password length of at least six characters. [`AuthService`](./lib/services/auth_service.dart) delegates to Supabase Auth’s `signUp`, `signInWithPassword`, and `signOut`.
- **Identity:** The app uses Supabase’s Auth user ID as `shopId`. The phone number in the app is a customer contact field, not a login method.
- **Passwords:** The app does not store or verify passwords itself. Password handling is delegated to Supabase Auth; the hashing implementation and hosted Auth settings are outside this source tree.
- **Tokens and persistence:** Supabase Flutter’s default auth configuration persists sessions. The resolved SDK uses SharedPreferences on native platforms and browser local storage on web. The app does not configure an alternative encrypted credential store.
- **Restart behavior:** A persisted Supabase session can be restored after app restart; `_AuthGate` observes Auth state and routes an authenticated user to the customer list in [`lib/main.dart`](./lib/main.dart).
- **Recovery and account management:** No password-recovery flow, phone/username login, MFA UI, member management, or device/session management was found.
- **Email confirmation:** The local config disables email confirmation, but production settings cannot be determined from this repository. There is no app-level invitation requirement for registration.
- **Multiple devices:** Multiple devices can sign in to the same Supabase user with the same credentials, creating separate device sessions for that identity. The app has no UI to identify or revoke an individual device.

## 4. Existing Shared Account Architecture

This feature is implemented through a **shared login**, not separate member identities.

1. Brothers sign in with the same Supabase email/password.
2. Supabase returns the same Auth user ID for that login.
3. `_AuthGate` passes `user.id` into `CustomerListScreen` as `shopId` in [`lib/main.dart`](./lib/main.dart).
4. The service filters records by that `shopId` and the database’s RLS policies scope access to `auth.uid()` in [`lib/services/khata_service.dart`](./lib/services/khata_service.dart) and [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql).
5. Supabase Realtime subscriptions deliver changes to other devices that are subscribed.

There are no separate member accounts, membership or invitation tables, owner/staff roles, permissions, join/leave workflow, or individual actor identity. `entries.created_by` is populated from the shared user’s email by [`lib/screens/add_entry_screen.dart`](./lib/screens/add_entry_screen.dart), so the ledger cannot identify which brother entered a record.

The database’s shop row is keyed by the Auth user ID. Customers and entries carry `shop_id`; entries also carry `customer_id`. The database authorization design prevents an authenticated user from selecting another Auth user’s rows, assuming the migration and policies are applied as written. There is no separate “account ID” shared by different user IDs.

## 5. Database Schema and Relationships

The principal schema is in [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql).

| Table | Important fields and relationships |
|---|---|
| `auth.users` | Supabase-managed identity table, outside the app’s migration. `shops.id` references its `id`. |
| `public.shops` | `id` is the primary key and FK to `auth.users(id)`; stores shop name, country code, currency symbol, WhatsApp template, and update time. |
| `public.customers` | UUID primary key; `shop_id` FK to `shops`; name, phone, photo URL, stored numeric balance, and timestamps. |
| `public.entries` | UUID primary key; `shop_id` FK to `shops`, `customer_id` FK to `customers`; `type` (`due` or `paid`), positive amount, note, receipt URL, timestamp, and `created_by`. |
| `storage.buckets` / `storage.objects` | Supabase-managed image storage. The migration creates a `photos` bucket for customer photos and receipts. |

There is no app-owned `users`, membership, device, synchronization, checkpoint, or payment table. A payment is an `entries` row with `type = 'paid'`.

Indexes exist on customer and entry shop/customer IDs. The migration does not define a composite entry index covering shop, customer, and creation time.

**Balance calculation:** `customers.balance` is stored, not calculated on each read. The `record_entry` database function inserts an entry and adjusts the balance in one transaction; `delete_entry` locks and deletes the entry, then reverses its effect. Both functions check the authenticated shop/customer relationship. The migration does not use a trigger to recalculate the balance from the ledger.

That design keeps normal app writes atomic, but the stored balance could drift if data is changed outside those functions or if a future migration/import does not reconcile balances. Entries can be deleted, so they are not immutable events.

## 6. Current Data Storage

- **Local Khata database:** None found. No SQLite or other on-device database is used for customers, entries, or balances.
- **Remote records:** Customers, entries, shop settings, and balances are read from PostgreSQL through Supabase. Photos and receipts are uploaded to Supabase Storage by [`lib/services/khata_service.dart`](./lib/services/khata_service.dart).
- **Caching:** There is no application-level persistent record cache. Auth session persistence is separate from Khata data.
- **Login and fetching:** The customer list subscribes to the shop’s customers. A customer’s entries are queried when that customer detail screen is opened; this is not a one-time bulk download of every record at login.
- **Offline behavior:** There is no offline transaction queue, local write path, or replay/sync process. A picked image is a local `File` until uploaded; the app does not provide durable offline record storage.
- **Failure presentation:** Some stream builders use empty-list or default-value fallbacks and do not display `snapshot.error`, for example in [`lib/screens/customer_list_screen.dart`](./lib/screens/customer_list_screen.dart) and [`lib/screens/customer_detail_screen.dart`](./lib/screens/customer_detail_screen.dart). A network failure may therefore look like an empty list rather than an explicit synchronization error.

## 7. Existing Synchronization Mechanism

The app uses Supabase Postgres Changes through `.stream()` in [`lib/services/khata_service.dart`](./lib/services/khata_service.dart). The migration adds `shops`, `customers`, and `entries` to the Realtime publication in [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql).

This is server-mediated synchronization: a device writes to Supabase; Supabase sends database changes to subscribed devices. The app has no push-notification integration, durable delivery log, event acknowledgements, retry queue, sync version, checkpoint, or anti-entropy exchange. It does not retain pending writes while offline.

The SDK uses a Realtime connection for subscriptions, but the app does not implement a separate peer connection or synchronization protocol. If a device is offline or the app is closed, no app-level mechanism guarantees delivery to that device while it is away; it must reconnect and fetch current data later.

For entries, the client generates an ID to name a receipt image, but that ID is not passed to `record_entry`. The database function generates a different entry ID. A retry after an uncertain network result can therefore create a second entry; there is no idempotency key.

## 8. Backend API Architecture

No custom backend routes were found. These are Supabase-managed resources called through the SDK; paths are relative to the configured Supabase base URL.

| Operation | Method/resource | Responsibility |
|---|---|---|
| Register | `POST /auth/v1/signup` | Supabase Auth sign-up through `AuthService.signUp`. |
| Sign in | `POST /auth/v1/token?grant_type=password` | Email/password sign-in through `AuthService.signIn`. |
| Sign out | Auth sign-out endpoint | Ends the current session through `AuthService.signOut`. |
| Read data | `GET /rest/v1/shops`, `/customers`, `/entries` | Initial query and filtered reads for the app’s streams. |
| Write shop/customer | `POST` or `PATCH /rest/v1/shops` and `/customers` | Upsert settings and insert/update customer records. |
| Add entry | `POST /rest/v1/rpc/record_entry` | Insert a due/payment and atomically update balance. |
| Delete entry | `POST /rest/v1/rpc/delete_entry` | Delete an entry and reverse its balance effect. |
| Upload image | `POST /storage/v1/object/photos/...` | Upload customer or receipt image. |
| Read public image | `GET /storage/v1/object/public/photos/...` | Retrieve an image from the public bucket. |
| Realtime | WebSocket connection under `/realtime/v1/websocket` | Receive subscribed Postgres changes. |

The SDK supplies the authenticated session to requests. Table RLS policies restrict rows using `auth.uid()`. The RPC functions are `SECURITY DEFINER`, but explicitly check `auth.uid()` and the customer/entry ownership before writing. Authenticated direct entry insert/delete permissions are withheld in favor of those functions. These controls are source-level findings; whether the migration is applied to any live project was not checked.

## 9. Security Audit

| # | Severity | File | Lines | Vulnerability | Confidence |
|---|----------|------|-------|---------------|------------|
| 1 | 🟠 HIGH | [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql) | 230, 235 | The `photos` bucket is public. Anyone with an object URL can retrieve customer photos and receipts. | 10/10 |
| 2 | 🟡 MEDIUM | [`lib/supabase_config.dart`](./lib/supabase_config.dart) | 7, 9 | The app accepts endpoint overrides without HTTPS enforcement and defaults to HTTP. If configured to send traffic over an untrusted network without TLS, API traffic may be exposed. | 9/10 |

Additional observations:

- **Database isolation:** RLS policies scope shops, customers, and entries to `auth.uid()` in [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql). The RPCs repeat ownership checks. This is a meaningful safeguard against ordinary cross-shop access, provided the schema is deployed as written and the app uses the authenticated role.
- **Password/token handling:** The app delegates credentials and sessions to Supabase Auth. Password storage details are not visible in this codebase. No password, token, or private key is reproduced in this report.
- **Encryption at rest:** No application-level encryption of records or images exists. Whether a hosted provider encrypts storage at rest cannot be verified from source.
- **Transport:** The local config disables API TLS in [`supabase/config.jsonc`](./supabase/config.jsonc). The debug Android manifest also permits cleartext traffic in [`android/app/src/debug/AndroidManifest.xml`](./android/app/src/debug/AndroidManifest.xml). These are development settings; production configuration was unavailable.
- **Input and transaction checks:** The database checks entry type and positive amount; `record_entry` validates customer ownership and applies the balance update atomically. Customer name/phone validation is primarily client-side. There is no entry idempotency protection.
- **Public registration:** The local config enables sign-up and disables email confirmation. That is not invitation-only onboarding. Hosted Auth policy is unknown.

## 10. QR Code and Device Management Readiness

No QR generation/scanning, shop invitation links, member management, device registration/identity, or device revocation implementation was found. The Android/iOS project includes camera/photo permissions for existing image features, but that is not QR support; see [`android/app/src/main/AndroidManifest.xml`](./android/app/src/main/AndroidManifest.xml) and [`ios/Runner/Info.plist`](./ios/Runner/Info.plist).

The WhatsApp action is not an automatic message sender: [`lib/screens/customer_detail_screen.dart`](./lib/screens/customer_detail_screen.dart) builds a prefilled `wa.me` link and opens an external app. The user must complete sending there. The URL and message formatting are in [`lib/utils/formatters.dart`](./lib/utils/formatters.dart).

## 11. Compatibility Assessment

| Requirement | Status | Evidence |
|---|---|---|
| A. Each phone maintains a complete local Khata database | **NOT IMPLEMENTED** | No local record database or offline store; records are queried from Supabase. |
| B. Every shop member has equal operational permissions | **PARTIALLY IMPLEMENTED** | Shared credentials give users of that login the same app access, but there are no separate members or permission model. |
| C. Only administrator changes credentials, membership, ownership, or device access | **NOT IMPLEMENTED** | No administrator/member roles, ownership transfer, or device controls. |
| D. Members join through an administrator-generated QR invitation | **NOT IMPLEMENTED** | No QR or invitation flow. |
| E. New device downloads the complete database from an authorized existing device | **NOT IMPLEMENTED** | No device-to-device bootstrap or full-database transfer. |
| F. Authorized devices synchronize peer-to-peer | **NOT IMPLEMENTED** | Synchronization is through Supabase Realtime. |
| G. WebRTC DataChannels | **NOT IMPLEMENTED** | No WebRTC implementation or dependency identified. |
| H. Signaling server for discovery/connection | **NOT IMPLEMENTED** | No signaling service identified. |
| I. STUN/TURN traversal and relay fallback | **NOT IMPLEMENTED** | No STUN/TURN configuration or use identified. |
| J. End-to-end encryption; server cannot read records | **NOT IMPLEMENTED** | Records and image URLs are sent to and stored by Supabase without app-level E2E encryption. |
| K. Server does not retain a readable Khata database | **NOT IMPLEMENTED** | PostgreSQL is the authoritative record store. |
| L. Immutable, uniquely identified transaction events | **PARTIALLY IMPLEMENTED** | Entries have UUID primary keys and timestamps, but can be deleted, are mutable at the database level, and the client ID is not used as the stored entry ID. |
| M. Anti-entropy, acknowledgements, checkpoints, and missing-event exchange | **NOT IMPLEMENTED** | No such protocol or data structures found. |
| N. Offline devices eventually receive missing changes from an available peer | **NOT IMPLEMENTED** | No offline event retention or peer sync. |
| O. Preserve existing functionality and user data during the upgrade | **CANNOT DETERMINE** | No migration/export path was found, and actual production data was not inspected. |

## 12. Missing Components

The current source has no local database, member identities and roles, QR onboarding, device identity/revocation, WebRTC transport, signaling service, STUN/TURN configuration, E2E key management, append-only event ledger, idempotency mechanism, offline replay queue, synchronization acknowledgements, checkpoints, or database migration/import tooling for the planned architecture.

The current project dependencies in [`pubspec.yaml`](./pubspec.yaml) do not establish those capabilities. The app also lacks explicit pagination, durable error/retry UX for stream failures, and a recovery flow for account credentials.

## 13. Technical Risks

- **Existing data conversion:** Customers, images, stored balances, and entries would need an export/import plan. No production data was examined, so source, volume, and quality are unknown.
- **Balance consistency:** Since balances are stored and updated incrementally, a migration should compare them against due/payment entries before creating a new event ledger.
- **Shared identity conversion:** Existing `created_by` values identify the shared email rather than the brother who entered a record. Historical authorship cannot be reconstructed from these rows.
- **Image migration and privacy:** Existing stored URLs point to a public bucket. E2E conversion requires handling the underlying image content and ensuring server-visible URLs are not treated as encrypted data.
- **Entry identity:** The client’s receipt filename ID differs from the database entry ID; retries are not idempotent.
- **Direct Supabase coupling:** Screens use `KhataService` streams and writes directly. Changing the data source affects service behavior and screen loading/error states.
- **Current local configuration mismatch:** [`supabase/config.jsonc`](./supabase/config.jsonc) has the Supabase API disabled, although the app depends on it. It also enables seeding with `./seed.sql`; that file was not found. The README’s local-stack instructions should be checked against this configuration before relying on local deployment.
- **Network/platform behavior:** The default endpoint is loopback. A physical phone needs a reachable host address or configured forwarding; the README describes local development setup. The use of `dart:io` also means the web scaffold should not be assumed to be a supported target.
- **Scale:** Customer and per-customer entry streams are unpaginated; list/detail screens load all rows in their respective queries. Growth may increase query and Realtime payload costs.
- **P2P-specific:** Background execution limits on Android/iOS, network changes, peer discovery, key rotation/revocation, lost-device recovery, simultaneous updates, and relay privacy all need explicit design. TURN can relay encrypted payloads, but still observes connection metadata.
- **Test coverage:** The inspected test file is [`test/widget_test.dart`](./test/widget_test.dart). No backend integration, live RLS, migration, offline, or multi-device synchronization tests were run for this audit.

## 14. Recommended Architecture Changes

For the proposed design, a safe direction is to separate the local data layer and sync protocol from UI code rather than replacing screens wholesale:

1. Define individual member identities, shop membership, and one administrator role for membership/credential/device actions.
2. Introduce a durable local database and a versioned, immutable event log with stable IDs, idempotent application, and explicit rules for balances.
3. Keep the existing screens’ data needs behind a repository boundary; replace direct Supabase record streams with local repository streams.
4. Define device identity, invitation expiry/use, key provisioning, revocation, key rotation, and recovery before enabling QR-based joins.
5. Specify an authenticated, E2E-encrypted WebRTC protocol, including signaling, STUN/TURN, event exchange, acknowledgements, anti-entropy, checkpoints, and peer availability behavior.
6. Plan an explicit Supabase-to-local bootstrap/migration that preserves customer records, images, settings, balances, and history, with reconciliation and rollback checks.
7. Decide what Supabase remains responsible for (for example, Auth/signaling) while ensuring it does not receive plaintext Khata records if requirements J/K are mandatory.

These are audit recommendations, not changes made.

## 15. Exact Files That Would Need Modification

Likely existing files affected:

- **Authentication and identity:** [`lib/main.dart`](./lib/main.dart), [`lib/services/auth_service.dart`](./lib/services/auth_service.dart), and [`lib/screens/login_screen.dart`](./lib/screens/login_screen.dart).
- **Data access and synchronization:** [`lib/services/khata_service.dart`](./lib/services/khata_service.dart).
- **Record models:** [`lib/models/customer.dart`](./lib/models/customer.dart), [`lib/models/due_entry.dart`](./lib/models/due_entry.dart), and [`lib/models/shop_settings.dart`](./lib/models/shop_settings.dart).
- **Screens:** [`lib/screens/customer_list_screen.dart`](./lib/screens/customer_list_screen.dart), [`lib/screens/customer_detail_screen.dart`](./lib/screens/customer_detail_screen.dart), [`lib/screens/add_entry_screen.dart`](./lib/screens/add_entry_screen.dart), [`lib/screens/add_edit_customer_screen.dart`](./lib/screens/add_edit_customer_screen.dart), and [`lib/screens/settings_screen.dart`](./lib/screens/settings_screen.dart).
- **Dependencies and endpoint config:** [`pubspec.yaml`](./pubspec.yaml) and [`lib/supabase_config.dart`](./lib/supabase_config.dart).
- **If Supabase continues to provide Auth or signaling:** [`supabase/config.jsonc`](./supabase/config.jsonc) and [`supabase/migrations/0001_init.sql`](./supabase/migrations/0001_init.sql) may need changes.

The planned local database, sync protocol, and signaling implementation would require new files/services and likely infrastructure not currently present. This is a likely impact list, not a claim that each file must necessarily change under every final design.

## 16. Suggested Implementation Phases

1. **Inventory and data baseline:** Confirm the deployed project, migration state, real data location, image inventory, and current balance consistency.
2. **Architecture and security design:** Finalize member roles, device identity, event format, encryption/key lifecycle, conflict handling, and recovery.
3. **Local persistence and repository boundary:** Add local storage and test existing customer/ledger behaviors against it without removing the current path prematurely.
4. **Migration/bootstrap:** Import existing data and images into local stores; validate counts, balances, settings, and history.
5. **Membership and QR onboarding:** Implement administrator-authorized invitations, device registration, and secure initial transfer.
6. **Peer sync:** Add signaling and WebRTC/STUN/TURN, then acknowledgements, retries, anti-entropy, checkpoints, and offline reconnection tests.
7. **Cutover and compatibility:** Test multi-device upgrades and rollback/recovery; remove server-readable record storage only after data parity and recovery are verified.

## 17. Questions That Cannot Be Answered From the Codebase

- Is there a hosted Supabase project, and has this migration been applied there?
- Are there real production records or image objects, and where are they stored?
- Are any old Firebase records still needed for migration?
- What are the hosted Auth settings for sign-up, confirmation, password rules, rate limits, and session revocation?
- What are the production Storage bucket policies and provider-level encryption settings?
- What devices and network conditions must peer synchronization support, including background operation?
- What is the recovery policy if the administrator loses the only device or encryption key?
- Which brother should be recorded as the author of historical entries that currently show only the shared account?

## Audit Outcome

No source files, schemas, configurations, migrations, or user data were changed during the audit. This document records the source-level findings; live deployment and production data were not inspected.
