# Khata Application — Consolidated Architecture Refactor Report (Phases 1–7)

## Executive summary

The Khata application has been incrementally refactored from a Supabase-centric
Flutter app into a local-first, offline-capable, peer-to-peer, end-to-end
encrypted architecture — without rebuilding the UI or discarding existing
business records.

Phases 1–6 are implemented and validated by the automated suite available in
this environment. Phase 7's reusable migration tooling is implemented and
tested, while the live production cutover and real-device acceptance testing
are intentionally deferred pending explicit operator authorization and access
to physical devices/networks.

Final automated validation: `flutter analyze` clean, `flutter test` **60/60**.

## Phase summary

| Phase | Scope | Status |
|---|---|---|
| 1 | Clean architecture + repository boundaries | ✅ Complete |
| 2 | Local SQLite operational database | ✅ Complete |
| 3 | Immutable event ledger + outbox + baselines | ✅ Complete |
| 4 | Membership, devices, trusted-device identity | ✅ Complete |
| 5 | QR onboarding + key exchange + E2E crypto | ✅ Complete |
| 6 | WebRTC peer-to-peer sync + signaling | ✅ Complete (loopback-verified) |
| 7 | Migration tooling + validation readiness | ⚠️ Tooling complete; cutover gated |

## Architecture

Logical structure under `lib/`:

- `core/` — money (integer minor units), errors, logging, offline abstractions,
  secret store.
- `features/<feature>/{domain,presentation}` — repository interfaces, domain
  models, and UI. Business logic lives in domain services; UI calls repository
  interfaces, never Supabase or SQL directly.
- `infrastructure/local_database/` — Drift SQLite schema (`khata_database.dart`),
  local repositories, event ledger, bootstrap/baseline services.
- `infrastructure/supabase/` — Supabase-backed repositories, mappers, signaling,
  bootstrap remote data source.
- `infrastructure/webrtc/` — WebRTC peer transport.
- `infrastructure/security/` — X25519 + HKDF + AES-256-GCM key wrapping and
  Ed25519 signing (`CryptoKeyManager`).
- `tools/migration/` — pure-Dart migration CLI + supporting code.
- `app/` — dependency-injection composition root (`app_dependencies.dart`).

The UI continues to use the existing working data source (local SQLite for
operational records; Supabase for auth, signaling, coordination, and the
resumable initial import).

## Key invariants

- **Money** is stored and computed in integer minor units; no floating-point
  financial math.
- **Events are immutable** — SQLite triggers prevent update/delete of
  `sync_events` and `quarantined_events`; each event has a stable ID, per-device
  sequence, canonical SHA-256, and versioned envelope.
- **Financial corrections are append-only** (void events), never
  last-write-wins overwrites.
- **Anti-entropy** — devices exchange per-device sequence checkpoints and
  request only missing events; convergence is deterministic.
- **E2E encryption** — business sync payloads are AES-256-GCM encrypted under
  the shop data key and Ed25519-signed; Supabase/signaling/TURN never see
  plaintext or keys.
- **Offline-first** — local business operations do not block on connectivity;
  changes are queued in the outbox and synced when a peer is reachable.

## Validation results

- `flutter pub get` — succeeded.
- `flutter analyze` — clean ("No issues found!").
- `flutter test` — **60/60 pass**.
- `dart run tool/migration/migrate.dart help` — runs.
- Migration CLI end-to-end smoke (`import` → `verify` → `resume`) — clean.

## Files created in this session

- `lib/tools/migration/migration_target.dart`
- `lib/tools/migration/migration_reconciler.dart`
- `tool/migration/migrate.dart`
- `test/tools/migration/migration_test.dart`
- `docs/phase-6-completion-report.md`
- `docs/phase-7-completion-report.md`
- `docs/phase-1-7-consolidated-report.md`

## Files modified in this session

- `pubspec.yaml` — added `sqlite3` direct dependency.
- `lib/tools/migration/migration_types.dart` — library-directive ordering and
  exact numeric-string handling in `fromJson`.
- `lib/tools/migration/migration_source.dart` — explicit `dart:typed_data`
  import for `BytesBuilder`.
- `lib/tools/migration/migration_target.dart` — `close()` instead of deprecated
  `dispose()`; added raw `execute` helper.
- `lib/features/synchronization/domain/peer_sync_engine.dart` — (prior session)
  close-drain fix and `closeDrainTimeout`.
- `test/features/synchronization/peer_sync_engine_test.dart` — (prior session)
  broadcast loopback + idempotency/duplicate tests.

## Existing features preserved

Customer list, customer ledger/detail, add/edit customer, add due/payment
entry, balance calculation, WhatsApp deep-link template, customer photo and
receipt image handling, settings, Supabase login, and the resumable Supabase
bootstrap import all remain functional and are exercised by the existing
regression suite.

## Supabase responsibilities (final target)

- Auth (individual identity).
- Minimal shop/member/device metadata for authorization.
- Signaling and presence (`sync_signals`).
- Encrypted relay/fallback coordination.

Supabase must **not** retain a permanent readable Khata business database in
the final architecture. Retirement is staged and gated (Phase 7).

## Not completed / remaining open items

1. **Production cutover and server-data retirement** — requires explicit
   authorization and environment.
2. **Real-device acceptance tests** — two devices on different networks, TURN
   fallback, QR onboarding on hardware, app-restart-during-sync.
3. **Deployed STUN/TURN service** — only an ICE-servers configuration point
   exists today; no TURN server is deployed.
4. **Supabase numeric precision** — the migration source should fetch
   `balance::text`/`amount::text` for exact large-value precision.
5. **Local Postgres migration validation** — blocked (Docker Desktop engine
   unavailable).
6. **Migration target ↔ app Drift DB handoff** — the CLI writes a
   schema-mirroring SQLite file; wiring it into the live `KhataDatabase` uses
   the existing app-side import path or a schema-identical Drift open.

## Honest statement on testing

All claims above are backed by the automated tests that actually ran in this
environment (60 tests). Loopback integration proves protocol/crypto logic; it
does **not** prove cross-network WebRTC connectivity, NAT traversal, or
physical-device behavior. Those remain manual acceptance items for the staged
rollout.
