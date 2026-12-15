# Phase 6 Completion Report — WebRTC Peer-to-Peer Synchronization

## Outcome

Phase 6 is implemented within its defined scope: a versioned, end-to-end
encrypted application protocol carried over WebRTC data channels, with an
authenticated Supabase Realtime signaling path and a TURN-relay fallback
configuration point. The existing UI, local SQLite operational store, immutable
event ledger, membership/device model and encryption layer from Phases 2–5 are
preserved and wired together through the dependency-injection composition root.

No production Supabase schema, RLS policy, Storage bucket, credential, or
production data was changed. No live multi-device, different-network, or
real-device TURN test was performed (see "Validation limits" below).

## Architecture

The synchronization stack is layered so transport, protocol and business rules
remain independent:

- `PeerTransport` / `PeerTransportFactory` — transport abstraction.
- `WebRtcPeerTransport` / `WebRtcPeerTransportFactory` — `flutter_webrtc`
  implementation (data channels, ICE, connection-state callbacks).
- `RemoteCoordinationService` / `SupabaseRemoteCoordinationService` — signaling
  and presence over the `sync_signals` table via Supabase Realtime
  `onPostgresChanges` and the `send_sync_signal` RPC.
- `SyncMessageCodec` — frame encode/decode; handshake messages are
  Ed25519-signed plaintext, all other messages are AES-256-GCM encrypted under
  the shop data key and Ed25519-signed.
- `PeerSyncEngine` — the peer connection state machine (handshake,
  anti-entropy, event batching, attachment chunking, durable receive-before-ack,
  graceful close).
- `SyncService` — orchestration for one shop: discovery, dialing, inbound
  offers, retry with backoff/jitter, and observable status.

## Protocol behavior

- Initiator sends `hello`; responder verifies the peer's server-registered
  Ed25519 public key before replying `hello_ack`. Unregistered/revoked peers and
  wrong-shop peers are rejected.
- Both sides exchange `sync_request` checkpoint vectors; the responder computes
  missing events via `eventsSince` and streams bounded `event_batch` messages
  (≤50 events) followed by chunked `attachment_chunk` transfers.
- `event_ack` is emitted by the receiver only after durable local commit;
  duplicate event IDs are counted but never re-applied.
- Replay and tamper protection: session IDs, per-device sequence validation,
  canonical SHA-256 integrity digests, and Ed25519 signatures.
- Graceful `close` handshake is followed by a bounded drain window
  (`closeDrainTimeout`, default 1 s) so trailing acknowledgements are processed.

## Key files

- `lib/features/synchronization/domain/sync_message.dart`
- `lib/features/synchronization/domain/sync_message_codec.dart`
- `lib/features/synchronization/domain/sync_protocol.dart`
- `lib/features/synchronization/domain/peer_transport.dart`
- `lib/features/synchronization/domain/peer_sync_engine.dart`
- `lib/features/synchronization/domain/sync_service.dart`
- `lib/infrastructure/webrtc/webrtc_peer_transport.dart`
- `lib/infrastructure/supabase/supabase_remote_coordination_service.dart`
- `test/features/synchronization/peer_sync_engine_test.dart`

## Fixes applied in this session

- **Ack drain bug** — `PeerSyncEngine` exited its message loop as soon as both
  sides sent `close`, dropping trailing `eventAck` messages. Fixed with
  `_drainTrailingMessages()` and a `closeDrainTimeout` parameter.
- **Re-sync idempotency test** — the second sync of already-converged devices is
  correctly a no-op; the test was rewritten to assert that, and a separate
  forced-duplicate test was added.
- **Loopback transport reuse** — `_LoopbackTransport` used single-subscription
  streams that failed on the second `run()`; switched to broadcast controllers.

## Validation results

- `flutter analyze` — clean ("No issues found!").
- `flutter test` — 49/49 tests pass, including 8 peer-sync integration tests
  over real cryptography and an in-memory loopback transport:
  bidirectional convergence, anti-entropy, idempotent re-sync, duplicate-event
  handling, large-attachment chunking, tampered-frame rejection, replay
  rejection, and unregistered-peer rejection.

## Validation limits

The following were **not** performed in this environment and remain open
acceptance items before production use:

1. Two physical devices on different networks (mobile data vs broadband).
2. TURN relay fallback with a deployed TURN server (no TURN service is
   deployed; the transport exposes an ICE-servers configuration point only).
3. Restrictive NAT/firewall traversal.
4. Signaling authorization and expiry against live Supabase Realtime.
5. App restart during a pending sync session on a physical device.

Do not treat the loopback integration tests as proof of cross-network
connectivity.

## Remaining risks

- No deployed STUN/TURN service; same-LAN and open-NAT paths work without it,
  but symmetric-NAT traversal requires a TURN deployment and short-lived
  credential provisioning.
- Signaling authorization depends on Supabase RLS/RPC and was not exercised
  against live infrastructure.
- Event pruning/retention is intentionally deferred; the all-authorized-device
  acknowledgement policy is not yet defined.

## Phase boundary

Phase 6 acceptance is met for the protocol, encryption and state-machine logic
that can be verified without physical devices and live network infrastructure.
Real-device, different-network, and TURN validation must be completed during
Phase 7's staged rollout before production cutover.
