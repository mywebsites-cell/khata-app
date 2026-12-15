# Phase 3 Completion Report — Immutable Event Ledger

## Outcome

Phase 3 is implemented and validated within its defined scope. The existing app still uses local SQLite for operational records, Supabase Auth for login, and authenticated Supabase reads for the existing resumable bootstrap. Supported local business mutations now atomically append immutable events and durable outbox metadata. There is still no event transport or multi-device synchronization.

No Supabase schema, RLS policy, Storage bucket, credential, or production data was changed. No live Supabase account or production data was accessed for this phase.

## Event catalog

| Event | Entity | Effect |
|---|---|---|
| `customer.created` | Customer | Creates a shop-scoped customer projection, optionally after its referenced photo is received and verified. |
| `customer.updated` | Customer | Updates name, phone and, when present, the referenced photo. |
| `entry.recorded` | Entry | Appends a due/payment row and updates the customer balance in integer minor units. |
| `entry.voided` | Entry | Appends a separate void event, tombstones the original entry, and reverses its balance effect. The original amount and row remain available as history. |
| `shop.settings_updated` | Shop | Updates the shop settings projection. |

Inventory, sales, purchases, supplier records and other entities absent from the existing app were not introduced.

## Storage and transaction design

SQLite schema version 2 adds:

- `local_device_identities` and `device_sequences` for a temporary stable installation ID and per-shop monotonic logical sequences.
- `sync_events` for versioned envelopes, unique event IDs and unique shop/device/sequence positions. SQLite triggers prevent normal updates and deletes.
- `sync_event_outbox` for pending, sent, acknowledged, rejected and quarantined delivery states and retry metadata.
- `processed_events` for application outcomes, separate from immutable event content.
- `event_attachments` for event-bound content hashes and local file references.
- `shop_event_baselines` for a one-time imported-state hash and sequence vector.
- `event_entity_heads` for causal and deterministic conflict handling.
- `quarantined_events` for bounded invalid/conflicting inbound payloads.

`EventMutationCapture` wraps the local customer, settings and transaction repository mutation closures in a single Drift transaction. It appends the event, outbox row, processed row, attachment reference, sequence and entity head before commit. Tests force event insertion to fail and verify the corresponding business mutation is rolled back. Business-mutation failure also leaves no event.

Bootstrap/import writes remain a deliberate exception to operational event capture: imported state is recorded as a baseline rather than represented as fabricated historical actions. The baseline includes hashes of local customer photos and receipts without storing local file paths in the snapshot hash input.

## Receive, ordering and conflict behavior

- Event envelopes have a strict version-1 schema, size/range checks, controlled payload fields and canonical SHA-256 integrity digests.
- Events are scoped by shop; a foreign-shop event is rejected.
- Duplicate event ID plus matching digest is idempotent. A repeated ID with different content is quarantined.
- Events are applied in per-device sequence order. Gaps and missing attachment dependencies are deferred.
- Received image bytes must match the event's content type and SHA-256 reference, fit the 20 MiB limit, and pass a second hash/length check after local storage before deferred application continues.
- Due/payment events are additive and are not overwritten by conflict resolution.
- Concurrent customer/settings updates use a causal entity head where available; independent concurrent updates resolve deterministically by device ID, sequence and event ID.
- A void with a conflicting entity head is quarantined instead of silently replacing financial history.

The current authentication model is a shared Supabase login and does not identify which brother performed an action, so event `actor_id` is intentionally null. The temporary device ID is a random installation ID in the local database, not an authenticated or cryptographically protected device identity.

## Created files

- `lib/features/synchronization/domain/sync_event.dart`
- `lib/features/synchronization/domain/event_ledger_repository.dart`
- `lib/infrastructure/local_database/event_mutation_capture.dart`
- `lib/infrastructure/local_database/local_device_identity_repository.dart`
- `lib/infrastructure/local_database/local_event_baseline_service.dart`
- `lib/infrastructure/local_database/local_event_ledger_repository.dart`
- `test/infrastructure/local_database/event_ledger_test.dart`
- `docs/phase-3-completion-report.md`

## Modified files

- `pubspec.yaml`, `pubspec.lock` — direct `crypto` dependency for SHA-256.
- `lib/app/app_dependencies.dart` — injects the temporary device identity, event capture, baseline service and event ledger.
- `lib/features/synchronization/domain/device_identity_repository.dart` — clarifies the temporary Phase 3 identity.
- `lib/infrastructure/local_database/khata_database.dart`, `khata_database.g.dart` — event tables, indexes, constraints, triggers and version-1-to-2 migration.
- `lib/infrastructure/local_database/local_customer_repository.dart`
- `lib/infrastructure/local_database/local_settings_repository.dart`
- `lib/infrastructure/local_database/local_transaction_repository.dart`
- `lib/infrastructure/local_database/local_shop_bootstrap_service.dart`
- `test/app/khata_app_test.dart`
- `test/infrastructure/local_database/khata_database_test.dart`
- `test/infrastructure/local_database/local_repositories_test.dart`
- `docs/architecture.md`
- `docs/current-system-map.md`
- `docs/repository-contracts.md`
- `docs/supabase-dependencies.md`

## Validation results

- `dart run build_runner build` — succeeded; generated Drift output.
- `flutter analyze` — succeeded with no issues.
- `flutter test` — succeeded; all 41 tests passed.
- `flutter build apk --debug` — succeeded. Artifact: `build/app/outputs/flutter-apk/app-debug.apk`.

Coverage added for envelope validation/tampering, append-only enforcement, event-write rollback, business-mutation rollback, per-repository event capture, schema migration with existing customer/entry preservation, duplicate delivery, event-ID collision quarantine, shop isolation, sequence-gap handling, financial void history, deterministic concurrent edits, attachment verification/deferred application, baseline idempotency, and outbox persistence/retry across restart.

The tests use temporary or in-memory SQLite and fake attachment storage. They do not prove live Supabase authorization, physical-device behavior, multi-device transport, or production import behavior.

## Remaining constraints and risks

1. SHA-256 is unkeyed integrity detection only. It is not a signature, sender authentication, encryption or protection against a maliciously modified local database.
2. SQLite and attachment files are not application-encrypted. The temporary installation ID is stored locally and is not protected against device cloning.
3. There is no transport, peer discovery, WebRTC, signaling, anti-entropy exchange, acknowledgement exchange, QR onboarding, member management or secure device revocation.
4. Supabase remains the authentication and initial-import source. Operational events are not uploaded or reconciled.
5. A rejected/quarantined event does not advance that device's applied sequence watermark. Later events from that device can remain deferred until a future recovery/review policy repairs the gap. This is safe against silently skipping history but needs an explicit Phase 6/operations strategy.
6. Conflict resolution is deterministic for customer/settings edits but has no user-facing review UI. Conflicting financial voids are quarantined.
7. Baselines are local hashes and counts, not a transferable full snapshot or a complete historical audit log. Pagination is still not a point-in-time Supabase snapshot.
8. Events are intentionally not pruned. Any future compaction requires durable acknowledgements/checkpoints from all authorized peers and a separately designed retention policy.

## Phase boundary

Phase 3 acceptance is met for the currently supported business operations. Phase 4 can begin with the explicit requirement to replace the temporary installation identity and null actor attribution with individual membership and trusted-device identity. Do not treat Phase 3 as production-ready multi-device synchronization, and do not begin Phase 7 production cutover without the exact environment and operation authorization required by that phase.
