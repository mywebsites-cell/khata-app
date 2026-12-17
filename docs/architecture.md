# Khata Application Architecture

## Current architecture

The existing Flutter app now uses local SQLite (through Drift) for operational shop data. Supabase Auth remains active, and Supabase PostgreSQL/Storage are used by an explicit first-run/resume bootstrap adapter to import existing records and images. Ordinary customer, transaction, settings and attachment operations go through local repositories.

Operational changes are captured in an append-only local event ledger and durable outbox. Individual user accounts join the same shop through administrator-created QR invitations. Approved devices exchange encrypted events and attachment chunks over WebRTC; Supabase hosts membership, device approval, public/wrapped key exchange, and signaling, not the durable store for peer-synced business changes.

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
        |                                                    ^
        v                                                    |
Encrypted WebRTC peer transport <---- Supabase Realtime signaling
        |
        v
Private SQLite + local files on each approved device

Supabase AuthRepository remains the authentication adapter.
Supabase PostgreSQL/Storage are read only by the explicit bootstrap adapter.
```

`lib/main.dart` initializes Supabase Auth, opens the local database, performs device/key onboarding, and starts a per-shop `SyncService` for ready devices. `lib/app/app_dependencies.dart` binds feature repository contracts to local implementations and provides the bootstrap, membership, invitation, trusted-device, key-exchange, signaling, and peer-transport services. The UI continues to depend on feature contracts, not on Drift or raw SQL.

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

After authentication, `_MembershipGate` lets the user create or join a shop. `_ShopBootstrapGate` registers the installation, publishes its public keys, ensures the device is approved and has the shop key, then invokes `ShopBootstrapService` to import any existing remote settings/customers/entries. Once ready, `SyncService` listens for offers and periodically attempts peer synchronization while the app is running. Existing stable IDs are preserved during bootstrap.

Network/storage interruption leaves the import incomplete and resumable. The gate offers retry and an explicit continue-with-local-data choice that warns the user the import may be incomplete. A paginated import is not a remote snapshot: concurrent server changes can race with the import.

## Security and privacy

SQLite and attachment files are kept in the platform's private application-support area. SQLite is **not application-encrypted**; protection depends on the operating system's device encryption and sandbox. Peer payloads use AES-GCM and Ed25519 authentication; the shop key is wrapped to approved device keys. Supabase signaling carries SDP/ICE metadata only. The bootstrap adapter uses the authenticated client, filters by shop ID, validates returned ownership fields, and relies on server authorization/RLS. No service-role key is used.

No Supabase schema, RLS policy, Storage bucket, credential, or production data was changed for Phases 2 or 3. This was not a live-backend authorization test.

## Event and conflict rules

Events use a strict, versioned action payload schema and canonical SHA-256 integrity digest. The digest detects accidental/malformed changes; the authenticated peer protocol supplies signatures and encryption. Individual user accounts distinguish members, while device IDs provide per-installation ordering.

Financial records are appended as independent due/payment events; a void is a new event and tombstones the original entry while retaining its amount and history. Concurrent customer/settings edits use a deterministic entity-head order based on causal parent when available, otherwise stable device ID, sequence, and event ID. A void that conflicts with an unexpected entity head is quarantined rather than silently overwriting history.

Bootstrap/import writes remain outside the operational event-capture transaction by design and are represented by a one-time baseline, not fabricated historical events. Every current supported operational write path is wrapped by `EventMutationCapture`; future business mutation features must use the same boundary.

## Current limits and rollout gates

Peer sync requires two approved devices to be online together with the app in the foreground. Background delivery is not guaranteed. The current WebRTC configuration has STUN but no TURN relay, so some carrier/firewall/NAT combinations will fail. Supabase is not a durable event backup: losing all devices that hold a shop's event history or key can make records unrecoverable. Revocation prevents future authorized sync but cannot erase data already copied to a device. Apply migration `0006_device_onboarding.sql` before testing these flows on staging, then complete the two-device checklist in `docs/multi-device-sync-runbook.md` before production use.
