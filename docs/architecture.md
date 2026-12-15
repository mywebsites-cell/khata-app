# Khata Application Architecture

## Phase 3 architecture

The existing Flutter app now uses local SQLite (through Drift) for operational shop data. Supabase Auth remains active, and Supabase PostgreSQL/Storage are used by an explicit first-run/resume bootstrap adapter to import existing records and images. Ordinary customer, transaction, settings and attachment operations go through local repositories.

Phase 3 adds an append-only local event ledger, atomic local mutation capture, a durable outbox, baseline metadata, and a validated event application pipeline. No event transport, QR onboarding, individual member identity, device key management, peer-to-peer synchronization, or end-to-end encryption is implemented. Events remain on the device until a later phase supplies transport. Do not treat this as a multi-device production cutover.

## Dependency direction

```text
Presentation (screens/widgets)
        |
        v
Feature domain models and repository interfaces
        |
        v
Local Drift repositories <---- Supabase bootstrap remote data source
        |
        v
Atomic event capture -> immutable ledger/outbox -> event application
        |                                                    |
        v                                                    v
Private SQLite + local files                   Materialized SQLite projections

Supabase AuthRepository remains the authentication adapter.
Supabase PostgreSQL/Storage are read only by the explicit bootstrap adapter.
```

`lib/main.dart` initializes Supabase Auth and opens the shared local database. `lib/app/app_dependencies.dart` binds feature repository contracts to local implementations and provides `LocalShopBootstrapService` with `SupabaseShopBootstrapRemoteDataSource`. The UI continues to depend on feature contracts, not on Drift or Supabase query APIs.

## Local data model

`lib/infrastructure/local_database/khata_database.dart` defines schema version 2:

- `shops`: local shop settings, keyed by authenticated account ID.
- `customers`: existing customer fields, exact integer-minor-unit balance, remote photo URL plus private local photo path, timestamps, revision, tombstone and local-change marker.
- `entries`: due/payment records, exact integer-minor-unit amount, receipt URL plus local path, timestamps, revision, tombstone and local-change marker.
- `bootstrap_progress`: per-shop, per-entity resumable import cursor and completion marker.
- `local_device_identities`: one temporary stable random device ID per installation.
- `device_sequences`: last local/received logical sequence per shop and device.
- `sync_events`: versioned event envelope and immutable payload, unique by event ID and by shop/device/sequence.
- `sync_event_outbox`: pending/sent/acknowledged/rejected/quarantined delivery state, retry count and timestamps.
- `processed_events`: per-event application outcome and processed time.
- `event_attachments`: content type, SHA-256, byte length and app-private local path for a referenced attachment.
- `shop_event_baselines`: idempotent imported-state hash and device sequence vector; does not invent historical actions.
- `event_entity_heads`: latest causal/conflict-resolution head for a shop-scoped entity.
- `quarantined_events`: bounded raw invalid/conflicting event payloads and reason codes.

Foreign keys, a composite customer/shop relationship constraint, and indexes support shop-scoped ledger/list queries. UTC timestamps are stored as epoch microseconds. The version 1 to 2 upgrade is non-destructive; each later schema version will need its own explicit Drift migration.

Money uses integer minor units and respects PostgreSQL `numeric(14,2)` bounds. Balances are materialized locally and updated in the same SQLite transaction as entry creation/deletion. Received due/payment/void events update entries and balances in one transaction. The import verifies imported customer balances against their entry history before declaring completion.

## Repository ownership

- `LocalAccountRepository`: initializes a local shop row.
- `LocalCustomerRepository`: shop-scoped reactive reads and local create/update, with local photo files.
- `LocalTransactionRepository`: reactive ledger reads and atomic local record/tombstone operations with balance updates.
- `LocalSettingsRepository`: local settings reads and updates.
- `LocalAttachmentRepository`: stores new and imported images under the app's private application-support directory.
- `EventMutationCapture`: wraps each supported local customer, settings, due/payment and void mutation with event/outbox/sequence/head writes in the same SQLite transaction. Attachment files are hash-verified before event metadata is committed.
- `LocalEventLedgerRepository`: shop-scoped pending/retry/acknowledgement state, event validation and quarantine, ordered idempotent projection application, and hash-checked attachment reception.
- `LocalEventBaselineService`: creates one idempotent local baseline marker after successful bootstrap, including a deterministic state hash, attachment content hashes and a device sequence vector.
- `LocalDeviceIdentityRepository`: persists the temporary per-installation ID required to assign local event sequences.
- `SupabaseAuthRepository`: existing email/password authentication and session observation.
- `SupabaseShopBootstrapRemoteDataSource`: shop-scoped, keyset-paginated reads from the existing `shops`, `customers` and `entries` tables and downloads from the existing `photos` bucket.

`AppDependencies` selects these implementations. Existing Supabase CRUD repositories remain in the codebase for compatibility/tests, but are no longer bound as the active operational repositories.

## Bootstrap and readiness gate

After authentication, `_ShopBootstrapGate` invokes `ShopBootstrapService`. The service initializes the local shop, imports settings, customers, then entries in stable ID order, stores page progress transactionally, downloads photos/receipts into private local files, and checks customer balances. Existing stable IDs are preserved. A local record marked as changed is not overwritten; newer local customer records also take precedence.

Network/storage interruption leaves the import incomplete and resumable. The gate offers retry and an explicit continue-with-local-data choice that warns the user the import may be incomplete. A paginated import is not a remote snapshot: concurrent server changes can race with the import. Reconciliation belongs to a later synchronization phase.

## Security and privacy

SQLite and attachment files are kept in the platform's private application-support area. SQLite is **not application-encrypted**; protection depends on the operating system's device encryption and sandbox. No encryption key is hard-coded or claimed. The bootstrap adapter uses the user's authenticated Supabase client, filters by account ID, validates returned ownership fields, and relies on the existing server authorization/RLS. No service-role key is used.

No Supabase schema, RLS policy, Storage bucket, credential, or production data was changed for Phases 2 or 3. This was not a live-backend authorization test.

## Event and conflict rules

Events use a strict, versioned action payload schema and canonical SHA-256 integrity digest. The digest detects accidental/malformed changes; it is unkeyed and provides no authentication, signature, encryption, or protection against a malicious local database. The shared Supabase login does not identify an individual actor, so `actor_id` remains null rather than inventing a staff identity.

Financial records are appended as independent due/payment events; a void is a new event and tombstones the original entry while retaining its amount and history. Concurrent customer/settings edits use a deterministic entity-head order based on causal parent when available, otherwise stable device ID, sequence, and event ID. A void that conflicts with an unexpected entity head is quarantined rather than silently overwriting history.

Bootstrap/import writes remain outside the operational event-capture transaction by design and are represented by a one-time baseline, not fabricated historical events. Every current supported operational write path is wrapped by `EventMutationCapture`; future business mutation features must use the same boundary.

## Future phase seams and limits

The feature repository interfaces remain the stable UI boundary. Phase 3 provides durable events and processing metadata but does not send them anywhere. Pending and sent events survive restart and remain retryable until explicit acknowledgement. Attachments are represented by event-bound checksums; received attachments are stored and verified before deferred event effects can apply.

Phase 4 must replace the temporary device identity and null actor with authenticated member/device identity and authorization. Phase 5 must add encryption/key handling; Phase 6 must add anti-entropy and peer transport. Until then, the event log is local-only, SQLite and local files are not application-encrypted, and SHA-256 must not be treated as a security signature.
