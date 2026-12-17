# Current System Map

## Application entry and navigation

- `lib/main.dart`: initializes Supabase, opens the shared local Drift database, builds `AppDependencies`, and hosts `_AuthGate` plus `_ShopBootstrapGate`.
- `_AuthGate`: observes `AuthRepository.authStateChanges`; unauthenticated users see `LoginScreen`.
- `_MembershipGate`: lists the signed-in user's shops, creates a shop, or opens `JoinShopScreen` to scan/paste an administrator invitation.
- `_ShopBootstrapGate`: registers the installation and public keys, waits for device approval and the shop key, imports existing shop data, and starts `SyncService` for a ready device.
- Navigation remains `MaterialPageRoute`; there is no centralized named-route table.

## Screen-to-contract dependency map

| Screen | Domain contracts | Main behavior |
|---|---|---|
| `LoginScreen` | `AuthRepository` | Email/password sign-up and sign-in. |
| `CustomerListScreen` | `AuthRepository`, `CustomerRepository`, `SettingsRepository`, `SyncService` | Stream local customers/settings, filter, show receivable total, request/show peer-sync status, sign out, navigate. |
| `CustomerDetailScreen` | `CustomerRepository`, `TransactionRepository` | Stream local customer/ledger, show balances/images, WhatsApp actions, delete/tombstone entry. |
| `AddEditCustomerScreen` | `CustomerRepository` | Validate and locally create/update customer and optional local photo. |
| `AddEntryScreen` | `AuthRepository`, `TransactionRepository` | Validate amount and locally record due/payment and optional receipt. |
| `SettingsScreen` | `SettingsRepository` | Locally read/update shop settings; administrators can open `ShopTeamScreen`. |
| `JoinShopScreen` | `InvitationRepository` | Scan or paste a single-use invitation and redeem it for the signed-in account. |
| `ShopTeamScreen` | `MembershipRepository`, `InvitationRepository`, `TrustedDeviceRepository`, `KeyExchangeRepository`, `ShopKeyManager` | Create/revoke invitations, list/remove members, approve/revoke devices, and share the shop key to approved devices. |

`CustomerAvatar` supports private local image paths and existing remote URLs. Screens do not import `SupabaseClient`, Drift tables, or issue raw SQL.

## Active infrastructure map

| Implementation | Data source | Responsibility |
|---|---|---|
| `SupabaseAuthRepository` | Supabase Auth | Sign-up/sign-in/sign-out and session identity. |
| `LocalAccountRepository` | Drift `shops` | Initialize a local shop row keyed by authenticated account ID. |
| `LocalCustomerRepository` | Drift `customers`; local attachment files | Shop-scoped reactive reads and local customer create/update. |
| `LocalTransactionRepository` | Drift `entries` and `customers` | Reactive ledger reads; atomic local entry/tombstone plus materialized balance update. |
| `LocalSettingsRepository` | Drift `shops` | Local settings reads and updates. |
| `LocalAttachmentRepository` | Private app-support files | Save new and imported customer/receipt images. |
| `SupabaseShopBootstrapRemoteDataSource` | Supabase `shops`, `customers`, `entries`, Storage `photos` | Authenticated keyset-paginated bootstrap reads and attachment download. |
| `SupabaseMembershipRepository` / `SupabaseInvitationRepository` | Supabase RPCs | Shop creation/joining and administrator membership/invitation actions. |
| `SupabaseTrustedDeviceRepository` / `SupabaseKeyExchangeRepository` | Supabase RPCs | Device approval, public-key publishing, and encrypted shop-key wrapping. |
| `SyncService` | Local event ledger, Supabase signaling, `PeerTransportFactory` | Device discovery, retries, inbound/outbound sessions, and sync status. |
| `WebRtcPeerTransportFactory` | Supabase Realtime signaling + WebRTC | Direct data-channel transport for encrypted peer messages. |

Legacy Supabase CRUD repositories remain in source/tests but are no longer active operational repository bindings.

## Local database and relations

`lib/infrastructure/local_database/khata_database.dart` defines version 2:

- `shops`: account ID and shop settings.
- `customers`: customer details, balance in minor units, remote photo URL/local file path, UTC timestamps, revision, tombstone, and local-change marker.
- `entries`: shop/customer IDs, due/paid type, amount in minor units, note, receipt URL/local path, UTC timestamp, revision, tombstone, and local-change marker.
- `bootstrap_progress`: shop/entity cursor and completion state.
- `local_device_identities`, `device_sequences`: temporary per-installation identity and per-shop logical event ordering.
- `sync_events`, `sync_event_outbox`, `processed_events`: immutable change envelopes, mutable delivery state, and application outcomes.
- `event_attachments`: event-bound content hashes and local attachment references.
- `shop_event_baselines`: idempotent imported-state hash and sequence vector.
- `event_entity_heads`: deterministic causal/conflict heads.
- `quarantined_events`: bounded records of invalid or conflicting inbound events.

SQLite foreign keys are enabled. A composite `(customer_id, shop_id)` foreign key prevents an entry from referencing a customer belonging to another shop. Customer/entry queries include the authenticated shop ID.

## Data flow and offline boundary

1. Supabase Auth restores or changes the current session.
2. The bootstrap gate uses that authenticated account ID to initialize its local shop.
3. Bootstrap reads existing remote settings/customers/entries in dependency order, preserving IDs and progress. Customer balances are checked against imported ledger entries before successful completion.
4. The UI reads and writes local repositories, and changes update Drift streams immediately. Operational customer, settings, due/payment and void writes atomically append a typed event and pending outbox row.
5. Inbound events are shop/version/payload/integrity checked, ordered per device, deduplicated and applied to materialized tables in local SQLite. Missing sequence prerequisites or verified attachment bytes defer application. Conflicts/invalid events are rejected or quarantined.
6. When the app is running and approved peers are available, devices exchange missing events and attachments directly. Events not yet acknowledged remain durable in the local outbox and can retry when peers reconnect.

Images are copied from Supabase Storage to a local private attachment directory during bootstrap. Newly captured images are stored there directly. Existing public URLs remain in model/database rows for compatibility.

## Financial calculation rules

- A due increases the customer balance; a payment decreases it.
- The list total includes positive balances only.
- Local entry creation and deletion/tombstoning update the customer balance in the same SQLite transaction.
- Money uses integer minor units with a maximum matching PostgreSQL `numeric(14,2)`.
- Imported balances are reconciled against imported entries before bootstrap completion.

## Known limitations

- Peer sync requires both devices online with the app in the foreground; background delivery is not guaranteed.
- STUN is configured, but no TURN relay is deployed. Some NAT/firewall networks will prevent direct peer connections.
- Supabase is not a durable event backup. If every device holding local records or the shop key is lost, records may be unrecoverable.
- Revocation stops future authorized sync but cannot erase data or keys already copied to a device.
- Event hashes are unkeyed SHA-256 integrity checks, not signatures or authentication.
- Bootstrap pagination is resumable but is not a consistent PostgreSQL snapshot; concurrent remote changes can race.
- SQLite is not application-encrypted.
- Migrations through `0005` were applied to staging; `0006_device_onboarding.sql` must be applied before exercising the new join/device flow.
- Loopback tests verify sync protocol behavior but do not validate cross-network WebRTC, live Supabase authorization, or physical-device behavior.
- No supplier, inventory, sales, purchase or expense data model exists in the inspected project and none was added.
