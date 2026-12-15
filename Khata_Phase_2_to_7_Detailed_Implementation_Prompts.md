# Khata App — Detailed Implementation Prompts (Phase 2–7)

**Project:** Khata  
**Prepared:** 2 December 2026  
**Purpose:** A single, sequential set of implementation prompts for the existing Flutter/Dart Khata application. Use one phase at a time with the coding agent. Do not skip ahead or combine phases.

---

## Project context and non-negotiable architecture

The existing application is a Flutter/Dart app using Supabase Auth, PostgreSQL, Realtime and Storage. The current implementation relies on a shared email/password account and server-side records. The target architecture is a local-first, multi-device Khata system:

- Every phone has a complete local database for the shop data that its signed-in member is authorized to access.
- Shop members have equal operational permissions for day-to-day Khata work. Account administration, member management, device approval/revocation and security-sensitive actions are administrator-only.
- Each person has an individual identity. Do not continue the shared-password model as the identity model.
- A shop can invite another member by QR code. Joining must be authenticated, authorized, revocable and resistant to replay or unauthorized shop access.
- Devices synchronize directly with one another using peer-to-peer connectivity where possible. The design must work across different networks and locations, not just the same Wi-Fi.
- Supabase may remain responsible for authentication, minimal account/shop metadata, device discovery/presence, signaling and relaying encrypted synchronization data when direct connectivity is unavailable. It must not become a permanent store of readable Khata business records in the final architecture.
- Business records are encrypted end-to-end before leaving a device. A signaling or relay service must never receive plaintext business data or the keys required to decrypt it.
- Offline operation is a first-class requirement. Users must be able to create and edit supported records without internet access; changes must be durably stored locally and synchronized later.
- Synchronization must be safe under retries, duplicate delivery, disconnection, app termination, device restart, clock skew and concurrent edits.
- Do not silently discard, overwrite or fabricate financial records. Preserve audit history and make conflicts explicit where automatic resolution is unsafe.
- Do not break existing screens or workflows unnecessarily. Preserve current behavior while replacing the underlying data flow in controlled steps.
- Never run destructive migrations against production or delete existing data as part of development. Backups, dry runs, explicit approval and rollback plans are mandatory.
- Do not claim a phase is complete merely because code was generated. Build, tests, migration checks and documented manual verification must support completion.

## How to use these prompts

1. Complete the repository/architecture separation work from Phase 1 before starting this file.
2. Give the coding agent **only one phase prompt at a time**.
3. Require it to inspect the actual repository before changing anything. It must use the real project structure, current models, routes, providers, Supabase schema and existing UI rather than inventing files or assuming names.
4. Require a concise implementation plan and list of files/schema changes before editing.
5. Require tests and a final report for each phase.
6. Do not proceed to the next phase until the current phase's acceptance criteria pass.
7. If a required design decision is not represented in the repository or project requirements, stop and explain the decision needed. Do not guess in a way that risks data loss or weakens security.

---

# Phase 2 — Local SQLite Database and Repository Layer

## Copy-paste implementation prompt

You are working on the existing Khata application, a Flutter/Dart project currently backed by Supabase Auth, PostgreSQL, Realtime and Storage. Implement **Phase 2 only: a durable local SQLite database and a clean repository/data-access layer**.

The objective of this phase is to make the application local-first at the persistence layer. A user must be able to read and write the supported Khata data locally without requiring a live Supabase request for every screen or operation. This phase does **not** implement the immutable event ledger, QR onboarding, peer-to-peer networking or final production cutover. Those belong to later phases. Build the foundation so those phases can be added without replacing the database again.

### 2.1 Mandatory repository inspection

Before editing:

1. Inspect the complete Flutter project structure and identify the app entry point, dependency injection/state management approach, routing, models, services, repositories (if any), Supabase initialization and all screens that read or write business data.
2. Identify every current business entity and relationship. At minimum, investigate customers, suppliers, products/items, stock, sales, sale line items, purchases, purchase line items, payments/receipts, expenses, ledgers, shop/profile data and any other entity actually present in the app.
3. Inspect the actual Supabase schema and existing query patterns available in the repository. Do not assume table names or columns.
4. Identify primary keys, foreign keys, nullable fields, numeric precision, timestamps, soft-delete behavior, status fields and existing constraints.
5. Trace the main user workflows end to end: create, read, update, delete/void, search, list, totals and reports.
6. Record the current behavior that must remain unchanged.
7. Report findings and a proposed database mapping before making changes.

Do not alter production Supabase data or schema during this phase.

### 2.2 Local database technology and lifecycle

Use SQLite through a maintained Flutter-compatible package appropriate to the project's current Flutter/Dart versions. Prefer the package already used by the repository if it is suitable. If no database package exists, evaluate a maintained option such as Drift or sqflite and select one based on migrations, transactions, type safety, testing and maintainability. Explain the choice.

Requirements:

- Store the database in the app's private application-support/documents directory using the platform's recommended path API.
- Never store the database in a public/shared directory.
- Create a single well-managed database service/provider with deterministic initialization and disposal behavior.
- Ensure concurrent calls cannot create multiple competing database instances.
- Configure foreign-key enforcement.
- Use transactions for multi-table business operations.
- Use parameterized queries; never interpolate user input into SQL.
- Add appropriate indexes for frequently filtered, joined and sorted columns.
- Store monetary values using a representation that avoids binary floating-point rounding errors. Prefer integer minor units where the currency scale is known, or a documented decimal representation. Do not silently convert financial values through `double`.
- Store timestamps consistently in UTC and convert to local display time at the UI boundary.
- Define explicit handling for booleans, enums, nullable values and JSON fields.
- Ensure database initialization failures are surfaced safely and do not leave the UI in a falsely successful state.
- Support database close/reopen and app restart without corruption.
- Do not log credentials, encryption keys, personal financial data or full sensitive records.

### 2.3 Schema design

Create a local schema that faithfully represents the existing business model and is ready for later synchronization.

For every real business table/entity, define:

- A stable primary key. Use UUIDs or another globally unique identifier suitable for creation on multiple offline devices. If the existing app uses integer IDs, design a safe migration/mapping strategy; do not assume independently generated local integers will be globally unique.
- Foreign keys and delete/update behavior.
- Required and optional fields.
- Created and updated timestamps.
- A record version or revision field if needed by the later synchronization design.
- A deletion/tombstone representation where hard deletion would make synchronization unsafe.
- Indexes supporting actual app queries.
- Unique constraints that are valid across multiple devices.
- Any shop/tenant ownership key required to isolate one shop's data from another.

Do not add speculative entities that are not part of the actual app. Do not omit existing entities simply because they are not visible on the dashboard.

Prepare schema versioning from the beginning. Add a migration mechanism that supports sequential upgrades from earlier local database versions. Migrations must be deterministic, testable and safe to retry where possible.

### 2.4 Repository and domain boundaries

Create or refactor a clear data access architecture:

- UI/widgets must not issue raw SQL.
- UI/widgets must not directly call Supabase for ordinary business CRUD after the local repository path is introduced.
- Define repositories for the actual domain areas in the project.
- Define domain/data models and explicit mapping between database rows and domain objects.
- Keep Supabase-specific code behind remote data-source interfaces/adapters.
- Keep local SQLite-specific code behind local data-source/repository implementations.
- Use dependency injection consistent with the existing project architecture.
- Provide typed results and predictable error handling. Do not swallow exceptions and return fake success values.
- Keep business calculations in an appropriate domain/service layer rather than duplicating them in widgets.
- Keep the change incremental. Avoid an unnecessary full rewrite of the UI or state-management framework.

The repository should become the stable interface used by the UI. Later phases will add event recording and synchronization behind this boundary.

### 2.5 Local-first read/write behavior

For the supported business entities:

- Reads should return local SQLite data and should not require internet connectivity.
- Creates and updates should commit locally before the UI reports success.
- Multi-row operations such as a sale with line items, stock adjustments and payment allocation must be atomic.
- If any part of an operation fails, roll back the entire transaction.
- Lists, search, filters, sorting, pagination and totals must continue to behave correctly.
- Update the UI state/streams after a successful local transaction using the state-management pattern already used in the app.
- Avoid unnecessary full-table reloads when a targeted update is possible.
- Make empty, loading, error and database-unavailable states explicit.
- Do not pretend a remote synchronization has happened. Clearly separate “saved locally” from “synchronized” status if the UI exposes sync status.

For this phase, preserve the existing Supabase integration only as a compatibility/remote adapter where needed. Do not yet remove server functionality or introduce a second conflicting source of truth.

### 2.6 Existing-data compatibility

Create a safe path to populate the local database from the currently authenticated user's existing Supabase data.

- Implement this as an explicit, idempotent import/bootstrap service, not as hidden widget-side queries.
- Import in dependency order so parent records exist before child records.
- Use stable IDs from existing records wherever possible.
- Preserve relationships, timestamps, financial precision, statuses and soft-delete semantics.
- Make repeated imports safe: a retry must not create duplicate customers, products, sales or payments.
- Handle pagination and large datasets.
- Handle partial network failure and resume safely.
- Do not mark the import complete until all required records and integrity checks have succeeded.
- Do not delete remote data.
- Do not overwrite newer local data blindly. Define and document the import precedence rules.
- If the current schema cannot be mapped safely, stop and report the exact incompatibility rather than dropping or guessing fields.

This is a compatibility/bootstrap mechanism only. The final migration and cutover are Phase 7.

### 2.7 Security and privacy

- Keep the local database inside the app sandbox.
- Do not embed Supabase service-role credentials in the client.
- Continue enforcing existing user/shop authorization on remote bootstrap calls.
- Validate shop ownership before any local data is exposed to the signed-in user.
- Do not expose one shop's data to another shop through cached state, database queries or repository reuse.
- Do not place secrets in source control, logs, crash reports or test fixtures.
- Document the database-at-rest protection decision. If encryption at rest is required by the existing threat model, propose an appropriate supported SQLite encryption approach and key lifecycle; do not invent a hard-coded key or claim encryption exists when it does not.

### 2.8 Testing requirements

Add automated tests covering at least:

1. Database creation on a clean install.
2. Database reopen after close/restart.
3. Schema version and migration from each supported prior version.
4. Foreign-key enforcement.
5. CRUD for every implemented entity.
6. UUID/global ID generation and uniqueness.
7. Monetary precision and serialization round trips.
8. UTC timestamp round trips.
9. Transaction rollback when one child insert fails.
10. Atomic sale/purchase creation with line items and related stock changes.
11. Search, filters, sorting and pagination used by the app.
12. Idempotent bootstrap/import.
13. Import pagination and retry after partial failure.
14. Isolation between two different shop IDs.
15. Repository error propagation and UI state behavior.

Use an in-memory or temporary test database. Tests must not connect to production Supabase.

### 2.9 UI integration

Migrate the existing screens incrementally to use repositories. Preserve the current visual design and user workflows unless a change is required for correctness.

Verify at least:

- Dashboard totals.
- Customer/supplier lists and details.
- Product/item and inventory screens.
- Sales and purchase creation.
- Payment/receipt entry.
- Ledger and transaction history.
- Search and reports that exist in the repository.

Do not replace working screens with placeholders. Do not remove a feature because its data path has not yet been migrated; either migrate it or clearly identify it as intentionally deferred.

### 2.10 Deliverables

At the end, provide:

- A summary of the actual repository architecture discovered.
- The selected SQLite package and reason.
- The local schema/table mapping.
- A list of files created/changed.
- Migration/versioning details.
- Repository interfaces and data flow.
- How local-first reads/writes work.
- How bootstrap/import works and its limitations.
- Tests added and exact test/build commands executed.
- Actual results, including failures. Never claim a test passed if it was not run.
- Remaining risks and blockers.
- A clear statement confirming no production data was changed.

### 2.11 Phase 2 acceptance criteria

Phase 2 is complete only when:

- The app initializes a durable local SQLite database reliably.
- Existing supported business workflows read from and write to local repositories.
- Important multi-row financial operations are atomic.
- The app can reopen and display previously saved local data offline.
- Existing Supabase data can be imported safely and idempotently through the bootstrap service.
- Shop data isolation is tested.
- Schema migrations and repository behavior have automated tests.
- No production data has been deleted or modified by the implementation.
- The project builds successfully for the supported development target, or any build blocker is explicitly documented with evidence.

**Stop after Phase 2. Do not implement the event ledger, identity redesign, QR onboarding, WebRTC or production cutover in this phase.**

---

# Phase 3 — Immutable Event Ledger and Change Capture

## Copy-paste implementation prompt

Implement **Phase 3 only: an immutable, append-only event ledger and reliable change capture** on top of the local SQLite database and repository architecture completed in Phase 2.

The purpose is to make every business change representable as a durable event. Events will later be synchronized between devices. Do not implement QR onboarding, peer-to-peer transport, WebRTC or production cutover in this phase.

### 3.1 Inspect and plan first

Inspect the Phase 2 implementation, database schema, repositories, transaction boundaries, IDs, timestamps, soft-delete rules and tests. Identify every operation that changes business state. Produce an entity/action matrix showing which events will be emitted for create, update, void/delete, payment, stock adjustment and other real operations in this app.

Do not proceed if a business mutation can bypass the repository/event-capture boundary.

### 3.2 Event model

Design a versioned event envelope. At minimum, each event must include:

- Globally unique `event_id` generated on the originating device.
- `shop_id` / tenant scope.
- Entity type and stable `entity_id`.
- Event type/action.
- Schema/event version.
- Originating `device_id` (use a temporary abstraction until Phase 4 provides final device identity).
- Actor/member identifier when available; do not invent a member identity.
- Creation timestamp in UTC.
- A logical ordering value, such as a per-device monotonic sequence, that does not depend solely on wall-clock time.
- Payload containing the minimum information required to apply the event.
- Optional causation/correlation identifiers for related operations.
- Integrity metadata sufficient to detect malformed or altered events.

Define payload schemas explicitly and version them. Avoid serializing arbitrary UI objects or entire database rows without a controlled schema.

### 3.3 Append-only ledger

Create a local event ledger table and supporting indexes.

Rules:

- Events are append-only. Normal application code must not update or delete an existing event.
- Correct a mistake by appending a compensating/correction event, not by rewriting history.
- Enforce unique event IDs.
- Preserve the original event payload and metadata.
- Separate event status/processing metadata from immutable event content. Processing status may be updated in a separate table or carefully isolated columns, but the original event must remain unchanged.
- Add integrity checks and constraints.
- Do not store secrets or plaintext credentials in events.
- Keep events scoped to the correct shop.

If retention/compaction is needed later, do not implement destructive pruning now. Document the future policy and the requirement that all authorized peers have safely acknowledged the relevant history before any compaction.

### 3.4 Atomic business mutation + event append

This is the most important requirement.

Every business mutation must update the relevant materialized tables and append its corresponding event in the **same SQLite transaction**.

Examples:

- Creating a sale and its line items.
- Recording a purchase and its line items.
- Receiving or allocating a payment.
- Updating a customer/supplier balance.
- Adjusting stock.
- Voiding or correcting a transaction.
- Updating a product or customer field.

If the business update succeeds but event insertion fails, the whole transaction must roll back. If the event is inserted but the business update fails, the whole transaction must roll back.

There must be no window where a business change exists locally but has no event, or an event exists for a change that never committed.

Refactor repositories/services so all mutation paths use a shared transaction/event-writing mechanism. Find and eliminate direct database writes that bypass it.

### 3.5 Event application and materialized state

Implement a deterministic event application layer:

- Given a valid event and a known starting state, applying it must produce the documented result.
- Applying the same event more than once must not apply its business effect more than once.
- Track processed event IDs.
- Validate shop scope, entity type, event version and payload before applying.
- Unknown future event versions must be quarantined/rejected safely, not guessed.
- Invalid events must not partially mutate business state.
- Keep materialized tables as query-friendly projections for the UI; the event ledger is the durable change history.
- Define how local-origin events and later remote-origin events enter the same application pipeline.

Do not assume events will always arrive in chronological wall-clock order.

### 3.6 Conflict and ordering foundation

This phase must prepare for multi-device concurrency without pretending to solve every conflict automatically.

- Use stable entity IDs and event IDs.
- Record origin device and per-device sequence.
- Preserve causal/correlation metadata where available.
- Define deterministic handling for independent changes.
- Identify fields/actions that can be safely merged and those that require conflict review.
- Financial transactions must never be silently overwritten by last-write-wins.
- Corrections/voids must preserve the original transaction and its audit trail.
- Do not use device wall-clock timestamps as the sole conflict-resolution mechanism.
- Document the proposed conflict policy for Phase 6, including concurrent edits to the same customer/product and concurrent financial actions.

### 3.7 Event outbox and sync readiness

Create a durable outbox/index for events that have not yet been acknowledged by the synchronization layer.

- New local events must be marked pending for synchronization.
- Pending events survive app restart and offline periods.
- Retries must be safe.
- Acknowledgement must refer to a specific event or well-defined sequence/checkpoint.
- Do not mark an event synchronized merely because it was sent to a socket or relay.
- Distinguish queued, sent, acknowledged, rejected and quarantined states.
- Ensure a crash between send and acknowledgement causes a safe retry, not data loss or duplicate business effects.

Transport is deferred to Phase 6.

### 3.8 Backfill strategy

Existing records created before event-ledger introduction need a controlled baseline strategy.

- Design a snapshot/baseline mechanism or deterministic backfill that establishes the initial state without inventing historical actions.
- Clearly distinguish imported baseline state from genuine historical user actions.
- Do not fabricate event timestamps or claim a baseline is a complete audit history.
- Ensure backfill is idempotent and scoped to the correct shop.
- Do not run it against production automatically.
- Document how Phase 7 will use it during migration.

### 3.9 Tests

Add tests for:

1. Event envelope validation and versioning.
2. Unique event IDs.
3. Append-only behavior enforced by the data layer.
4. Atomic mutation plus event insertion.
5. Rollback if event insertion fails.
6. Rollback if business mutation fails.
7. Duplicate event delivery/application.
8. Invalid and unknown-version event handling.
9. Shop isolation.
10. Stable event ordering per device.
11. Outbox persistence across restart.
12. Retry after simulated crash/failure.
13. Financial correction/void preserving history.
14. Event backfill idempotency.
15. Every business mutation path emits the expected event.

Add a test or static audit proving no supported mutation path bypasses event capture.

### 3.10 Deliverables and acceptance criteria

Report the event schema, event catalog, transaction strategy, application pipeline, outbox design, conflict policy proposal, baseline/backfill design, changed files, tests and exact command results.

Phase 3 is complete only when all supported business mutations atomically append immutable events, duplicate application is harmless, pending events survive restart, and tests demonstrate that financial history cannot be silently rewritten.

**Stop after Phase 3. Do not implement member/device management, QR, WebRTC or production cutover.**

---

# Phase 4 — Individual Identity, Shop Membership and Device Management

## Copy-paste implementation prompt

Implement **Phase 4 only: individual user identity, shop membership, roles and trusted device identity/management**.

The current application uses a shared email/password account. Replace that shared-account assumption with individual identities while preserving the shop's shared operational workspace. Do not implement QR invitation flows or peer synchronization yet; those are later phases.

### 4.1 Inspect current identity and authorization

Inspect the existing Supabase Auth integration, database policies, shop/profile model, user IDs, current shared-login assumptions, local database and event ledger.

Produce a migration and authorization plan before editing. Identify all locations where the app assumes one shared account or treats authentication as equivalent to shop membership.

### 4.2 Individual identity

- Each human member must authenticate using their own individual account.
- Use Supabase Auth or the project's established identity provider; do not build custom password storage.
- Never store raw passwords locally or in business events.
- A signed-in user is not automatically authorized to access every shop.
- Access requires an explicit active membership record for the relevant shop.
- Support a user belonging to more than one shop if the current product model requires it; do not hard-code a single global shop.
- Preserve account recovery and secure session handling using the identity provider's supported flows.
- Do not break existing users without a migration plan.

### 4.3 Shop membership model

Implement explicit membership data with fields appropriate to the actual schema, such as:

- Membership ID.
- Shop ID.
- User ID.
- Role.
- Membership status (invited, active, suspended, revoked or equivalent).
- Created/updated timestamps.
- Who granted or revoked access.
- Relevant audit metadata.

Use database constraints and authorization policies to prevent duplicate or invalid memberships.

### 4.4 Permissions and roles

The product requirement is:

**Ordinary active shop members have equal operational permissions.** They can perform the normal day-to-day Khata work allowed by the application, including viewing and creating business records and carrying out supported operational corrections.

**Only the shop administrator can:**

- Add/invite members.
- Approve or revoke member access.
- Change administrator-level roles.
- Approve, revoke or remove trusted devices.
- Change shop ownership/security settings.
- Perform other account/member/device administration actions.

Do not invent unnecessary role hierarchies. If the current product requires more than administrator/member, explain why before adding them.

Enforce authorization in the backend/RLS and domain layer, not merely by hiding buttons in the UI. Every sensitive operation must verify the active user, shop membership, role and target shop.

### 4.5 Device identity and registration

Introduce a stable per-installation device identity suitable for event provenance and peer synchronization.

- Generate a cryptographically random device identifier on first installation.
- Store device secrets in platform secure storage/keychain/keystore, not plain preferences.
- A reinstall or cleared app data must not silently impersonate a previously trusted device.
- Associate a device with a user and shop membership through an explicit registration/approval flow.
- Track device name/label, platform, app version, creation/last-seen timestamps, status and revocation metadata as appropriate.
- Avoid collecting unnecessary hardware identifiers or invasive fingerprinting.
- A device must not be trusted solely because it knows a shop ID.
- Device revocation must be enforceable and must prevent future synchronization authorization.
- Define what happens to locally stored data after a member or device is revoked. Do not automatically erase unsynchronized financial records without a safe export/recovery and administrator policy.

### 4.6 Session and local data isolation

- On sign-out, ensure cached data from the previous user/shop cannot appear to the next user.
- Support multiple shops without mixing local datasets.
- Scope all repositories, queries, event streams and sync queues by shop and authorized membership.
- Handle expired/revoked sessions gracefully.
- If a membership is suspended or revoked, block new operations requiring authorization and show a clear state.
- Do not silently discard already-created offline events. Preserve them in a restricted state for authorized recovery/transfer according to the documented policy.

### 4.7 Legacy shared-account migration

Design a migration for the existing shared account:

- Do not assume the shared account's password can be distributed to individual members.
- Define how the existing shop administrator establishes an individual account.
- Define how existing records retain their shop ownership and historical actor attribution.
- Historical records without a real individual actor must remain marked as legacy/unknown actor; do not falsely attribute them to the first new administrator.
- Provide a controlled member onboarding sequence.
- Avoid duplicate shops or duplicate business records.
- Do not delete the old account or remove its access until the migration is verified and a rollback path exists.
- Do not perform a production migration automatically.

### 4.8 Audit events

Record security-sensitive actions, including membership creation, role changes, device registration/approval, device revocation, session/security changes and shop ownership changes.

Use append-only audit semantics where practical. Do not include passwords, access tokens, private keys or recovery secrets in audit records.

### 4.9 Tests

Test:

1. Individual sign-in and sign-out behavior.
2. User without membership cannot access a shop.
3. Active member can perform allowed operational actions.
4. Ordinary member cannot perform administrator-only actions.
5. Administrator can manage members/devices.
6. Suspended/revoked member is blocked.
7. Device registration and stable identity persistence.
8. Reinstall/new device behavior.
9. Revoked device cannot be authorized for future sync.
10. Two shops remain isolated for a user who belongs to both.
11. Sign-out/sign-in does not leak cached data.
12. Legacy records preserve unknown/legacy actor attribution.
13. Backend/RLS authorization is tested, not only UI visibility.

Use test accounts and non-production environments.

### 4.10 Deliverables and acceptance criteria

Provide the identity and membership model, role matrix, device identity lifecycle, secure-storage choices, authorization/RLS changes, legacy migration plan, audit-event catalog, tests and exact results.

Phase 4 is complete only when individual identities and explicit shop membership are enforced end to end, operational permissions are equal for ordinary members, administration is restricted to the administrator, and devices have revocable identities.

**Stop after Phase 4. Do not implement QR onboarding, WebRTC or final cutover.**

---

# Phase 5 — QR Invitations, Joining and Initial Bootstrap

## Copy-paste implementation prompt

Implement **Phase 5 only: secure QR-based shop invitation, member/device joining and initial local data bootstrap** using the identity, membership and device model from Phase 4.

A member should be able to scan a QR code with another phone, authenticate as themselves, obtain administrator-authorized membership/device approval, and securely bootstrap the shop's data to their local database. QR is an onboarding mechanism, not a permanent bearer credential.

### 5.1 Inspect and plan

Inspect the Phase 2–4 implementation, current auth, membership policies, device registration, local database, event ledger, encryption/key-management design and existing navigation.

Map the exact onboarding sequence and security boundaries before coding. Do not assume a QR library or route exists; inspect the project and select a maintained compatible package if needed.

### 5.2 Invitation creation

Allow only an authorized shop administrator to create an invitation.

An invitation must be:

- Bound to one specific shop.
- Bound to a defined invitation purpose (e.g. join this shop).
- Short-lived, with an explicit expiry.
- Single-use or use-limited according to the product requirement.
- Revocable by the administrator.
- Protected by a cryptographically random, high-entropy token.
- Represented in the QR code as a compact invitation payload or opaque reference, not as a password or database dump.
- Validated server-side before membership/device approval.
- Rate-limited against guessing and abuse.

Do not put passwords, Supabase access tokens, service keys, private keys or plaintext Khata data in the QR code.

The QR code should not grant access merely because it can be photographed or forwarded. Require the joining user to authenticate and complete the appropriate approval checks.

### 5.3 QR payload and validation

Define a versioned QR payload. Include only the minimum fields needed to locate and validate the invitation, such as a protocol version and opaque invitation token/reference.

- Validate payload length and format.
- Reject malformed, expired, revoked, already-used or wrong-version invitations.
- Avoid leaking whether arbitrary shop IDs or users exist.
- Prevent replay.
- Bind redemption to the authenticated joining user and intended device/session.
- Make redemption idempotent for safe network retries.
- Never trust client-supplied role, shop ownership or approval status.

### 5.4 Joining flow

Implement a clear user journey:

1. Existing member/admin opens the invitation screen and generates a QR code.
2. New device scans the QR code.
3. App validates the invitation with the trusted backend.
4. Joining person signs in or creates their own individual account.
5. Backend verifies invitation validity and the administrator's authority.
6. Membership is created or placed into the required approval state.
7. Device is registered and approved according to the security policy.
8. The new device receives the minimum required authorization/material to join the shop's encrypted data group.
9. Initial bootstrap begins.
10. App verifies downloaded data and marks onboarding complete only after integrity checks pass.

If administrator approval must happen on the existing administrator device, implement a clear approval request/notification and confirmation flow. Do not silently grant admin privileges to the joining person.

### 5.5 Key establishment and encryption boundary

Design the join process so the new member/device can decrypt authorized shop data without exposing the shop's long-term encryption key to the signaling/relay server.

- Use established cryptographic libraries and protocols; do not invent cryptographic primitives.
- Do not transmit raw long-term private keys through Supabase.
- Keep private keys in platform secure storage where supported.
- Authenticate key exchange and bind it to the approved user, device and shop.
- Ensure a QR invitation alone is insufficient to derive or retrieve the shop encryption key.
- Document how key rotation works when a member/device is revoked.
- If the repository does not yet contain a safe, reviewed key-management design, stop at a clearly defined interface and report the blocker rather than shipping placeholder cryptography.

### 5.6 Initial data bootstrap

After authorization, transfer the initial shop dataset to the new device.

- Use the local schema and repositories from Phase 2.
- Use the event ledger/baseline model from Phase 3.
- Include the records required for a complete and consistent shop view.
- Include related records in dependency order or as a consistent snapshot.
- Include a snapshot identifier, schema version, shop ID and integrity metadata.
- Transfer encrypted payloads only.
- Verify authenticity/integrity before applying data.
- Apply the bootstrap atomically or through a staged import that cannot expose a half-imported shop as ready.
- Resume interrupted downloads safely.
- Make repeated bootstrap attempts idempotent.
- Do not overwrite local data blindly if the device already contains newer local events.
- Reconcile the bootstrap baseline with events created after the snapshot checkpoint.
- Show progress and useful retry/error states.
- Do not mark onboarding complete until validation succeeds.

### 5.7 Invitation lifecycle and administrator controls

Provide administrator controls to view pending/active/redeemed/expired/revoked invitations and to revoke an invitation. Provide member/device management consistent with Phase 4.

A revoked invitation must no longer be redeemable. A revoked member/device must not gain new access by scanning an old QR code.

### 5.8 UX and accessibility

- Explain what shop the user is joining before final confirmation.
- Show the identity/account currently signed in.
- Make permission and approval state clear.
- Handle camera permission denial and offer a clear recovery path.
- Support scanning in low light and QR framing guidance if the chosen scanner supports it.
- Never display invitation secrets in logs or analytics.
- Do not expose other shops' information during scanning or validation.

### 5.9 Tests

Test:

1. Only administrator can create invitations.
2. Token entropy/format and expiry.
3. Expired, revoked, used and malformed invitations are rejected.
4. Replay and duplicate redemption.
5. Invitation cannot be used to elevate role.
6. Joining user must authenticate individually.
7. Device approval and revocation.
8. QR payload contains no passwords, access tokens or plaintext business data.
9. Unauthorized shop access is denied.
10. Bootstrap integrity verification.
11. Interrupted bootstrap and resume.
12. Idempotent bootstrap.
13. Snapshot plus post-snapshot events produce a consistent state.
14. No partial dataset is exposed as a completed shop.
15. Key material is not available to the relay/signaling service.
16. Camera permission and scanner error states.

### 5.10 Deliverables and acceptance criteria

Report the QR payload version, invitation lifecycle, server validation, joining state machine, approval workflow, key exchange boundary, bootstrap/snapshot format, UI changes, tests and exact results.

Phase 5 is complete only when a new authenticated individual can securely join the correct shop using an administrator-authorized QR invitation, register an approved device, and obtain a verified initial local dataset without exposing plaintext business data or long-term private keys to the server.

**Stop after Phase 5. Do not implement WebRTC synchronization or final cutover.**

---

# Phase 6 — WebRTC Peer-to-Peer Synchronization

## Copy-paste implementation prompt

Implement **Phase 6 only: reliable, encrypted, multi-device synchronization using WebRTC peer-to-peer data channels**, with a secure signaling mechanism and a relay fallback where necessary.

The app must synchronize authorized shop data between devices even when members are in different locations and on different networks. Do not assume both phones are connected to the same Wi-Fi. Supabase may be used for signaling, presence, minimal device metadata and encrypted relay/fallback coordination, but must not receive plaintext business records or decryption keys.

### 6.1 Inspect and design first

Inspect the completed Phase 2–5 implementation:

- Local SQLite schema and repositories.
- Immutable event ledger and outbox.
- Event versions and deterministic application rules.
- Individual identity, shop membership and device registration.
- QR bootstrap snapshot/checkpoint format.
- Encryption/key-management interfaces.
- Existing Supabase schema, RLS and Realtime usage.

Produce a complete synchronization design and state machine before implementing transport. Identify platform support and any Flutter WebRTC package/platform constraints. Do not assume connectivity works until tested on real devices and different networks.

### 6.2 Network architecture

Implement a transport abstraction independent of business logic.

Preferred connection path:

1. Authenticated device presence/discovery.
2. Secure signaling exchange.
3. ICE candidate gathering.
4. Direct WebRTC peer connection when possible.
5. TURN relay fallback when NAT/firewall conditions prevent a direct path.
6. Retry/reconnect with backoff when no route is currently available.

Use STUN for connectivity discovery and TURN for relay where required. Do not hard-code public credentials or ship permanent TURN secrets in the client. Use short-lived credentials or a secure credential-provisioning mechanism.

The system must support devices on different mobile carriers, home broadband, office networks and changing IP addresses. Same-LAN discovery can be an optimization but must not be the only synchronization mechanism.

### 6.3 Signaling

Use an authenticated signaling channel, potentially Supabase Realtime or a dedicated signaling endpoint.

- Verify that sender and recipient devices are active, approved and members of the same shop.
- Scope every signaling message to the correct shop and device pair.
- Validate message type, size, schema and expiry.
- Do not trust client-supplied shop membership.
- Do not send business records or encryption keys through signaling.
- Expire stale offers, answers and ICE candidates.
- Prevent signaling spoofing and cross-shop connection attempts.
- Apply rate limits and abuse protection.
- Do not treat a successful signaling exchange as proof that synchronization completed.

### 6.4 Peer authentication

A successful WebRTC connection is not sufficient authorization.

- Authenticate the peer device cryptographically.
- Bind the peer identity to the approved device record, active user membership and shop.
- Use the project's established cryptographic design from Phase 5.
- Authenticate and integrity-protect application-level messages.
- Reject peers with revoked devices, revoked memberships, invalid signatures or wrong shop scope.
- Defend against replay using session identifiers, nonces and sequence/checkpoint validation.
- Do not rely only on a device name, IP address, QR token or client-provided ID.

If the Phase 5 key-management work is incomplete or unsafe, stop and report the blocker. Do not implement fake encryption or self-designed cryptography.

### 6.5 End-to-end encryption

All business synchronization payloads must be encrypted on the sender device before transport.

- Use a reviewed, maintained cryptographic library and an explicit protocol.
- Authenticate message origin and integrity.
- Ensure signaling and TURN relay operators cannot decrypt business data.
- Keep private keys and long-term secrets in secure platform storage.
- Define session-key establishment, rotation, expiry and revocation behavior.
- Include protocol versioning and authenticated metadata.
- Avoid leaking sensitive data in logs, crash reports or connection diagnostics.
- Do not claim end-to-end encryption if any server component can access plaintext or the decryption key.

### 6.6 Synchronization protocol

Build a versioned application protocol over the WebRTC data channel.

It must support message types such as:

- Handshake/authentication.
- Protocol capability/version negotiation.
- Sync request.
- Event batch.
- Event acknowledgement.
- Checkpoint/state summary.
- Snapshot request/transfer when required.
- Missing-event request.
- Anti-entropy/reconciliation exchange.
- Error/rejection/quarantine response.
- Graceful close and reconnect state.

Define maximum message and batch sizes. Chunk large transfers safely and reassemble them with integrity verification. Apply backpressure rather than loading an unbounded event history into memory.

### 6.7 Event synchronization semantics

Use the Phase 3 immutable event ledger and outbox as the source of changes.

- Send pending events in bounded batches.
- Use stable event IDs and per-device sequence values.
- Deduplicate by event ID on receipt.
- Acknowledge only after the receiving device has durably validated and committed the event.
- Persist received events before acknowledging them.
- Persist acknowledgements/checkpoints locally.
- Retry unacknowledged events after disconnect/restart.
- Do not equate “sent” with “delivered” or “delivered” with “applied”.
- Handle out-of-order and duplicate delivery.
- Detect missing sequence ranges and request retransmission.
- Do not rely solely on wall-clock timestamps.
- Keep event history sufficient for devices that reconnect after long offline periods.

### 6.8 Conflict handling

Implement the documented conflict policy from Phase 3.

- Independent events should converge deterministically.
- Concurrent changes to non-overlapping fields may be merged only where the merge rule is explicitly defined and tested.
- Conflicting edits to the same field must follow a documented deterministic policy or be surfaced for review.
- Financial transactions, payments, balances and stock movements must never be silently overwritten by last-write-wins.
- Use append-only correction/void events for financial corrections.
- Ensure the same set of valid events converges to the same materialized state regardless of delivery order, where the domain rules allow it.
- If a conflict cannot be safely resolved, quarantine it or create a visible review item; do not discard either event.

### 6.9 Checkpoints, snapshots and anti-entropy

Devices may be offline for extended periods.

- Maintain per-peer/per-device acknowledgement checkpoints.
- Detect when peers have diverged.
- Exchange compact summaries (for example, per-device sequence vectors or equivalent) to identify missing events.
- Request only missing ranges where possible.
- Use verified snapshots for new devices or peers too far behind.
- Reconcile snapshot checkpoint with events after the snapshot.
- Never prune events merely because one peer acknowledged them; define the all-authorized-device/retention policy first.
- Handle a device that has been offline for weeks/months.
- Handle devices that are revoked while offline and reconnect later.

### 6.10 Connection lifecycle and reliability

Implement robust state handling:

- Disconnected.
- Discovering/signaling.
- Connecting.
- Authenticating.
- Synchronizing.
- Up to date.
- Degraded/relay.
- Reconnecting.
- Failed/requires attention.

Requirements:

- Exponential backoff with jitter for retries.
- App foreground/background lifecycle handling.
- Network changes and IP changes.
- WebRTC data channel open/close/error handling.
- Bounded queues and memory use.
- Safe cancellation and disposal.
- No duplicate concurrent sync sessions for the same peer unless explicitly supported.
- Resume after app process termination.
- Clear UI status: offline, syncing, up to date, error or waiting for peer.
- Do not block local business operations while synchronization is unavailable.

### 6.11 Multiple peers and topology

Support a shop with more than two approved devices.

- Each device maintains its own local database and event history.
- Synchronize with authorized peers according to a defined peer-selection strategy.
- Avoid uncontrolled connection storms.
- Prevent loops from re-originating received events as new local events.
- Preserve original event origin and ID when forwarding.
- Make peer state and last successful sync observable to the user/admin.
- Define behavior when one device is permanently lost or revoked.

Do not assume one phone is always online or acts as a permanent master server.

### 6.12 TURN/STUN deployment and operations

Provide a deployment/configuration design for STUN/TURN.

- Do not hard-code insecure public TURN credentials.
- Use authenticated, expiring TURN credentials.
- Document expected ports and firewall requirements.
- Provide environment-based configuration.
- Ensure the app can distinguish direct versus relayed connectivity for diagnostics without exposing sensitive network details.
- Do not make claims of worldwide connectivity without testing representative NAT/firewall scenarios.
- If a TURN service is not deployed, document the limitation and the exact configuration required.

### 6.13 Tests and real-device validation

Automated tests must include:

1. Protocol version negotiation.
2. Peer authentication.
3. Wrong-shop peer rejection.
4. Revoked device rejection.
5. Tampered message rejection.
6. Replay rejection.
7. Event batch deduplication.
8. Durable receive-before-ack behavior.
9. Retry after dropped acknowledgement.
10. Out-of-order delivery.
11. Missing sequence detection/retransmission.
12. Offline queue persistence and resume.
13. Concurrent edits and deterministic convergence.
14. Financial conflict safety.
15. Snapshot plus incremental event reconciliation.
16. Multiple peers and event forwarding without loops.
17. Large batch chunking/backpressure.
18. Disconnect/reconnect and app restart.
19. Signaling authorization and expiry.
20. Encryption boundary verification.

Manual testing must include at least two physical devices on different networks (for example, mobile data versus a separate broadband network), plus a same-network test. Where possible, test restrictive NAT/firewall conditions and TURN fallback. Record actual results; do not simulate a successful real-world connection in a unit test and call it a device test.

### 6.14 Observability and privacy

Provide safe diagnostics:

- Connection state and duration.
- Direct versus TURN-relayed path.
- Peer device pseudonymous ID.
- Event counts and checkpoint progress.
- Error category and retry count.
- Last successful sync time.

Never log plaintext business payloads, encryption keys, invitation tokens, access tokens or private personal/financial data.

### 6.15 Deliverables and acceptance criteria

Report architecture, signaling flow, peer authentication, encryption protocol/library, message schema, sync semantics, conflict rules, checkpoints, TURN/STUN deployment needs, platform limitations, tests and real-device test evidence.

Phase 6 is complete only when authorized devices can exchange encrypted events across different networks, events are durably acknowledged and deduplicated, reconnect/retry works, offline changes converge safely, and financial conflicts cannot silently destroy history.

**Stop after Phase 6. Do not perform production migration or remove legacy server data in this phase.**

---

# Phase 7 — Migration, Validation, Production Cutover and Legacy Retirement

## Copy-paste implementation prompt

Implement **Phase 7 only: production-readiness validation, controlled migration from the current Supabase-centered implementation, staged cutover, recovery and retirement of server-readable Khata business storage**.

This is the highest-risk phase. Do not begin with destructive changes. The goal is to transition existing shops and users to the local-first, encrypted, peer-synchronized architecture while preserving every legitimate business record and maintaining a tested recovery path.

### 7.1 Mandatory preflight

Before making changes, inspect and verify the completed Phases 2–6. Produce a readiness report covering:

- Local schema and migration versions.
- Repository coverage for every business workflow.
- Event ledger completeness and baseline strategy.
- Individual identity and membership enforcement.
- Device registration/revocation.
- QR invitation and bootstrap integrity.
- Key management and end-to-end encryption.
- WebRTC direct and TURN-relayed sync.
- Offline operation and conflict handling.
- Automated test coverage.
- Platform build status.
- Production Supabase schema, RLS and storage usage as represented in the project.
- Backup/restore capabilities.

Do not access or modify production data unless the operator explicitly authorizes the exact operation and environment. Do not infer that a development environment is production or vice versa.

If a critical security, integrity, migration or sync requirement is incomplete, stop and provide a blocker report. Do not proceed to cutover.

### 7.2 Migration inventory

Create a complete inventory of all existing data and dependencies:

- Auth users and current shared-account usage.
- Shops/profiles.
- Members/roles, if any.
- Customers and suppliers.
- Products/items and inventory.
- Sales and sale items.
- Purchases and purchase items.
- Payments, receipts, balances and ledgers.
- Expenses and other financial records.
- Attachments/images/files in Supabase Storage.
- Settings, categories, units, tax/discount data and other configuration.
- Any audit/history tables or related records.

Use the actual schema. Do not omit a table because it is not visible in the main UI.

For each table/object, document record count, primary/foreign keys, dependencies, nullable fields, timestamps, financial precision, file references and migration destination.

### 7.3 Backup and restore

Before any migration:

- Take a complete, verified backup using the platform's supported process.
- Back up related Storage objects and metadata.
- Record backup time, environment, schema version and responsible operator.
- Verify that the backup can be restored to a non-production test environment.
- Record checksums/counts where appropriate.
- Protect backup files and credentials.
- Define retention and access controls.

A backup is not considered valid merely because an export command completed. Perform a restore test and compare key counts/integrity.

### 7.4 Dry-run migration tool

Build a repeatable migration utility with explicit modes:

- `inspect` — read-only inventory and compatibility analysis.
- `dry-run` — simulate mapping and report expected inserts/updates/skips/errors without writing.
- `export` — create a protected migration package.
- `import` — import into a specified local/test target.
- `verify` — compare source and destination.
- `resume` — continue a previously interrupted migration safely.

Use the project's actual tooling and conventions. Do not expose service-role credentials in a mobile app or commit them to source control.

The tool must:

- Be idempotent.
- Use stable IDs.
- Preserve relationships and financial precision.
- Process large datasets in bounded batches.
- Record progress and per-record failures.
- Resume after interruption.
- Avoid partial success being reported as full success.
- Never delete source data.
- Require explicit environment/target confirmation before writes.
- Refuse to run destructive operations by default.

### 7.5 Data mapping and import

Map every source record to the Phase 2 local schema and Phase 3 baseline/event representation.

- Preserve original IDs where safe and maintain explicit ID mappings where not.
- Preserve all foreign-key relationships.
- Preserve original created/updated timestamps where reliable.
- Preserve financial amounts exactly.
- Preserve statuses, voided/deleted flags and historical relationships.
- Preserve attachments and verify their references/checksums.
- Mark records whose historical actor is unknown as legacy/unknown; do not attribute them falsely.
- Distinguish imported baseline state from genuine historical events.
- Do not invent a complete event history when the old system did not record one.
- Do not overwrite newer local changes without an explicit reconciliation rule.
- Record all mapping exceptions.

### 7.6 Reconciliation and verification

For every shop, verify:

- Source and destination record counts by entity.
- Key totals and financial balances.
- Customer/supplier balances.
- Product stock quantities.
- Sales totals and line-item totals.
- Purchase totals and line-item totals.
- Payment allocations and outstanding amounts.
- Referential integrity.
- Duplicate IDs and duplicate business records.
- Missing attachments/files.
- Timestamp and currency precision.
- Event baseline/checkpoint consistency.
- Shop isolation.

Use independent calculations where possible. Do not verify a financial total using the same transformation code that generated it without an independent comparison.

Any unexplained discrepancy is a cutover blocker. Produce a human-readable reconciliation report.

### 7.7 Staged rollout

Use a staged rollout rather than switching every user at once.

A recommended sequence:

1. Internal development/test shop.
2. Dedicated pilot shop with explicit consent and verified backup.
3. Small controlled group of shops/devices.
4. Broader rollout after pilot acceptance.
5. General production cutover.

For each stage define:

- Entry criteria.
- Migration steps.
- Verification gates.
- Monitoring period.
- Rollback trigger.
- Responsible operator and approval.
- Exit criteria.

Do not silently enroll all existing users. Communicate required individual account setup, device registration and QR onboarding.

### 7.8 Cutover and write strategy

During transition, define one authoritative write path at every moment.

- Avoid uncontrolled dual writes to old and new systems.
- If a temporary dual-write or compatibility mode is necessary, implement an explicit, observable and tested mechanism with idempotency and reconciliation.
- Do not let the old server database and local event system independently accept conflicting financial writes without a defined merge process.
- Provide a controlled freeze/snapshot/checkpoint process where needed.
- Ensure new local events created during migration are retained and reconciled.
- Define exactly when the new architecture becomes authoritative for each pilot shop.
- Make the cutover reversible until the acceptance gate is passed.

### 7.9 Production server data minimization

Only after the new architecture is verified and accepted, prepare the retirement of server-readable business records.

The final target:

- Supabase Auth may remain for individual identity.
- Supabase may retain minimal shop/member/device metadata required for authorization.
- Supabase may provide signaling, presence and encrypted relay/fallback storage as designed.
- Business payloads stored or relayed by server components must be end-to-end encrypted.
- Server components must not possess the keys needed to decrypt business records.
- Permanent plaintext Khata business records should not remain in server-readable tables or Storage in the final architecture.

Retirement must be staged:

1. Identify all plaintext business tables, views, functions, triggers, Storage buckets, logs and backups.
2. Determine whether each item is still required for migration, legal/accounting retention or rollback.
3. Export and verify required records.
4. Disable old write paths only after the new path is authoritative.
5. Restrict access during the transition.
6. Remove or transform server-readable business data only after explicit approval and successful restore/verification.
7. Update RLS, functions, triggers, indexes, API code and Storage policies.
8. Verify that no client or server code still depends on retired plaintext paths.
9. Document retention/deletion decisions and any data that must remain for legal or operational reasons.

Do not delete backups or historical records simply to satisfy an architectural target. Retention and deletion must be deliberate, authorized and documented.

### 7.10 Rollback and disaster recovery

Define and test rollback scenarios:

- Migration import fails halfway.
- Destination verification finds discrepancies.
- Pilot users cannot sign in.
- Devices cannot establish peer connections.
- TURN/signaling service is unavailable.
- Encryption/key recovery fails.
- A device is lost or revoked.
- A new app version introduces a schema/event incompatibility.
- A shop has unsynchronized offline events during an incident.

Rollback must not destroy new local events. Provide a safe recovery/export path and a procedure for restoring the last verified state and reconciling changes created after it.

Do not promise recovery of data for which no backup or peer copy exists. State the actual recovery guarantees.

### 7.11 Operational readiness

Prepare:

- Environment configuration and secret management.
- Supabase RLS/policy review.
- TURN credential rotation and monitoring.
- App release/version compatibility policy.
- Database schema migration policy.
- Event protocol version compatibility.
- Device revocation procedure.
- Lost-device and key-rotation procedure.
- Backup and restore runbook.
- Incident response and support diagnostics.
- Privacy-safe logging.
- Monitoring for sync failures, queue age, peer availability, failed imports and integrity errors.

### 7.12 Final security review

Review the system for:

- Cross-shop data leakage.
- Unauthorized member/device access.
- Admin privilege escalation.
- Invitation replay or reuse.
- Token/key leakage.
- Plaintext business data in signaling/relay/logs.
- Weak local secret storage.
- Insecure transport configuration.
- SQL injection and unsafe query construction.
- Insecure Supabase RLS policies.
- Unvalidated event payloads.
- Replay/duplicate event application.
- Financial history alteration.
- Unbounded queues or denial-of-service risks.
- Unsafe backup/export access.
- Insecure debug/test endpoints.

Fix critical/high severity issues before production cutover. Document accepted residual risks.

### 7.13 Full regression and acceptance tests

Run and report:

1. Clean install and new shop onboarding.
2. Existing shop migration.
3. Individual member sign-in and authorization.
4. Administrator/member permission matrix.
5. QR invitation and device approval.
6. Initial bootstrap and integrity verification.
7. Offline create/update operations.
8. Two-device sync on different networks.
9. TURN fallback.
10. App restart during pending sync.
11. Duplicate/out-of-order event delivery.
12. Concurrent operational changes.
13. Financial conflict and correction behavior.
14. Member/device revocation.
15. Lost-device recovery/key rotation.
16. Backup restore.
17. Migration resume after interruption.
18. Reconciliation report accuracy.
19. Cross-shop isolation.
20. Full existing UI regression.
21. Supported Android/iOS builds and platform-specific checks.
22. Performance with realistic shop data volume.

Record actual device models, OS versions, network conditions, app build, test data size and outcomes for manual tests.

### 7.14 Final deliverables

Provide:

- Migration inventory.
- Backup/restore evidence.
- Dry-run report.
- Data mapping documentation.
- Per-shop reconciliation reports.
- Staged rollout and cutover plan.
- Rollback/disaster recovery runbook.
- Final Supabase responsibility/data-retention map.
- Security review and unresolved risks.
- Build/test commands and exact outputs.
- Release checklist.
- List of changed files, migrations and infrastructure changes.
- Explicit statement of which environments were touched.
- Explicit statement of whether production data was changed, and exactly how.

### 7.15 Phase 7 acceptance criteria

Phase 7 is complete only when:

- Existing data is backed up and restore-tested.
- Migration is repeatable, resumable and idempotent.
- Source/destination reconciliation has no unexplained financial or relational discrepancies.
- Pilot shops have completed onboarding and real-device sync validation.
- Offline events survive migration and cutover.
- Rollback and recovery procedures have been tested.
- The new architecture is authoritative for migrated shops.
- Server-readable business data is retired only after explicit approval and verified migration.
- Supabase retains only the minimal identity, authorization, signaling and encrypted-relay responsibilities approved by the architecture.
- Production readiness, security and regression gates pass.

**Never perform destructive production operations without explicit authorization for the exact environment and operation.**

---

# Cross-phase engineering rules

These rules apply to every phase:

1. **Inspect before editing.** Never invent project files, schema names, routes, state providers or package versions.
2. **One phase at a time.** Do not implement later-phase features early unless a small interface stub is required and clearly documented.
3. **Preserve existing functionality.** Do not replace complete screens with placeholders or remove existing workflows without approval.
4. **No fake completion.** Report only commands actually run and results actually observed.
5. **No destructive production changes.** Use local/test environments and explicit approvals.
6. **Financial correctness first.** Use exact monetary representation, transactions, immutable history and reconciliation.
7. **Offline-first.** Local operations must not depend on a live network.
8. **Security at every layer.** UI hiding is not authorization; enforce access in backend policies and domain services.
9. **No home-grown cryptography.** Use reviewed libraries and protocols. If key management is unresolved, stop rather than ship placeholder encryption.
10. **No plaintext server sync.** Signaling and relays must not see readable Khata records or decryption keys.
11. **Idempotency.** Imports, events, acknowledgements, retries and invitation redemption must be safe to repeat.
12. **Observable state.** Distinguish local save, queued, sent, acknowledged, applied, failed and up-to-date states.
13. **Document compatibility.** Version database schemas, event payloads, QR payloads and sync protocol messages.
14. **Test real conditions.** Unit tests are not substitutes for physical-device and different-network testing.
15. **Report blockers honestly.** Stop when a security or data-integrity assumption cannot be verified.

## Recommended phase completion report template

At the end of each phase, ask the coding agent to return:

- **Phase and status:** Complete / Partially complete / Blocked.
- **Repository findings:** What was actually present.
- **Implementation summary:** What changed and why.
- **Files changed:** Exact paths.
- **Database/API changes:** Exact migrations, tables, policies and endpoints.
- **Tests:** Test names and exact commands run.
- **Results:** Pass/fail with actual output summaries.
- **Manual verification:** Device/platform/network details where applicable.
- **Known limitations:** Anything not implemented or not verified.
- **Data safety:** Whether any existing or production data was touched.
- **Next phase readiness:** Explicit blockers that must be resolved first.

