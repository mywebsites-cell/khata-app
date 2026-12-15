# Repository Contracts

Feature-domain interfaces remain the stable boundary between the UI and persistence implementations. Screens receive interfaces through Provider and do not depend on Drift/Supabase-specific types.

## Active contracts and implementations

### `AuthRepository`

Observes application identity, exposes the current identity, and supports sign-in, sign-up and sign-out. Active implementation: `SupabaseAuthRepository`.

### `AccountRepository`

`ensureAccountExists(accountId)` initializes the local `shops` row. Active implementation: `LocalAccountRepository`.

### `CustomerRepository`

Streams customers and individual customer records; creates/updates a customer and optional image. Active implementation: `LocalCustomerRepository`, which scopes queries by shop and persists photo files through `LocalAttachmentRepository`.

### `TransactionRepository`

Streams due/payment history, records an entry, and tombstones a deleted entry. Active implementation: `LocalTransactionRepository`. Entry writes and balance updates run in one SQLite transaction.

### `SettingsRepository`

Streams and updates shop settings locally. Active implementation: `LocalSettingsRepository`.

### `AttachmentRepository`

Saves a customer photo or transaction receipt. Active implementation: `LocalAttachmentRepository`; image bytes are stored in the application's private support directory. The contract does not expose file-system paths to the UI for writes.

### `ShopBootstrapService`

Imports existing remote shop settings, customers, ledger entries, and photos/receipts into local storage. `LocalShopBootstrapService` owns sequencing, progress, conflict precedence, and balance verification. `SupabaseShopBootstrapRemoteDataSource` owns remote query/Storage details.

## Error, time and amount handling

- `AppException` categorizes authentication, authorization, validation, database, network, storage, business-rule and unexpected errors.
- `LocalDatabaseErrorMapper` logs operation/type diagnostics and maps storage/database errors without returning fake success.
- `SupabaseErrorMapper` isolates remote bootstrap failures.
- `Money` uses integer minor units with the checked-in Supabase `numeric(14,2)` bound.
- SQLite timestamps use UTC epoch microseconds; presentation formatting converts to display strings.

## Import behavior

Bootstrap uses account-scoped keyset pagination by stable record ID, imports parent customers before entries, stores per-entity cursors transactionally, preserves IDs, and retries incomplete imports. Local changes take precedence. Completion follows a customer-balance/entry-history check.

There is no remote snapshot token, so writes made to Supabase while pagination is underway may not be reflected consistently. Later synchronization/bootstrap reconciliation must handle that case.

## Event ledger contract

`EventLedgerRepository` exposes shop-scoped pending events, sent-attempt recording, explicit acknowledgement, validated event receive, attachment receive, and deferred-event application. Its active implementation is `LocalEventLedgerRepository`.

`EventMutationCapture` is injected into the local customer, settings and transaction repositories. It runs the business mutation and appends the immutable event, outbox row, processed-event row, optional attachment reference, per-device sequence and entity head in one SQLite transaction. Failure of either the business mutation or event append rolls the whole operation back. The bootstrap service is an intentional exception: imported rows are baseline state, not user-generated actions.

Events are stored separately from mutable outbox/processing metadata. Pending events include `pending` and `sent` states so a crash after a send results in retry. Only an explicit event acknowledgement changes the delivery state to `acknowledged`. Receiving the same event ID and digest is idempotent; an event-ID collision with different content is quarantined. Device sequence gaps are deferred, and an event requiring a missing image remains deferred until the matching content hash has been verified and stored.

Financial events never overwrite another financial event. A due/payment adds an immutable entry and adjusts the materialized balance; a void appends a separate event and soft-deletes the original entry while reversing its balance effect. Concurrent customer/settings changes resolve deterministically by causal head, then device ID/sequence/event ID. Conflicting voids are quarantined. This is a conflict foundation, not a full human conflict-review interface.

The event actor remains null while the product uses one shared Supabase login; the temporary installation identity is not a human identity. SHA-256 is an unkeyed integrity digest only, not a signature or encryption.

Do not claim that local events reach Supabase or another phone. Transport, independent member/device identity, event signatures/encryption, anti-entropy, QR onboarding and peer synchronization remain future phases.

No supplier, inventory, sales, purchase, or reporting repositories were added because those models/workflows are absent from the actual application schema and UI.
