import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/security/secret_store.dart';
import 'package:khata_app/features/synchronization/domain/event_ledger_repository.dart';
import 'package:khata_app/features/synchronization/domain/peer_sync_engine.dart';
import 'package:khata_app/features/synchronization/domain/peer_transport.dart';
import 'package:khata_app/features/synchronization/domain/sync_event.dart';
import 'package:khata_app/features/synchronization/domain/sync_message_codec.dart';
import 'package:khata_app/features/synchronization/domain/sync_session.dart';
import 'package:khata_app/infrastructure/security/crypto_key_manager.dart';

void main() {
  test('two devices converge over a loopback transport', () async {
    final env = await _SyncEnv.create();
    final event = _customerCreatedEvent(
      eventId: 'event-1',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Ali Store',
    );
    env.ledgerA.seed(event);

    final results = await env.runSession();

    expect(results.a.isSuccessful, isTrue);
    expect(results.b.isSuccessful, isTrue);
    expect(results.b.appliedCount, 1);
    expect(env.ledgerB.hasApplied(event.eventId), isTrue);
    expect(env.ledgerA.acked(event.eventId), isTrue);
  });

  test('anti-entropy is bidirectional in one session', () async {
    final env = await _SyncEnv.create();
    final fromA = _customerCreatedEvent(
      eventId: 'event-a',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Store A',
    );
    final fromB = _customerCreatedEvent(
      eventId: 'event-b',
      deviceId: 'device-b',
      sequence: 1,
      name: 'Store B',
    );
    env.ledgerA.seed(fromA);
    env.ledgerB.seed(fromB);

    await env.runSession();

    expect(env.ledgerA.hasApplied(fromB.eventId), isTrue);
    expect(env.ledgerB.hasApplied(fromA.eventId), isTrue);
  });

  test('re-sync of already-converged devices is a no-op', () async {
    final env = await _SyncEnv.create();
    final event = _customerCreatedEvent(
      eventId: 'event-1',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Ali Store',
    );
    env.ledgerA.seed(event);

    await env.runSession();
    final second = await env.runSession();

    expect(second.a.isSuccessful, isTrue);
    expect(second.b.isSuccessful, isTrue);
    expect(second.b.appliedCount, 0);
    expect(second.b.duplicateCount, 0);
    expect(env.ledgerB.hasApplied(event.eventId), isTrue);
  });

  test('duplicate events are counted but not re-applied', () async {
    final env = await _SyncEnv.create();
    final event = _customerCreatedEvent(
      eventId: 'event-1',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Ali Store',
    );
    env.ledgerA.seed(event);
    // B already has the event applied but reports no checkpoint (e.g. a device
    // restored from backup), forcing A to re-send it via anti-entropy.
    env.ledgerB.markApplied(event);
    env.ledgerB.reportEmptyCheckpoints = true;

    final results = await env.runSession();

    expect(results.a.isSuccessful, isTrue);
    expect(results.b.isSuccessful, isTrue);
    expect(results.b.appliedCount, 0);
    expect(results.b.duplicateCount, 1);
    expect(env.ledgerB.hasApplied(event.eventId), isTrue);
  });

  test('large attachments are chunked and reassembled', () async {
    final env = await _SyncEnv.create();
    final bytes = Uint8List.fromList(
      List.generate(peerSyncAttachmentChunkBytes + 7, (i) => i % 251),
    );
    final event = _customerCreatedEventWithAttachment(
      eventId: 'event-photo',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Photo Store',
      attachmentId: 'photo-1',
      contentType: 'image/jpeg',
      bytes: bytes,
    );
    env.ledgerA.seed(event);
    env.ledgerA.storeAttachment(
      eventId: event.eventId,
      attachmentId: 'photo-1',
      bytes: bytes,
    );

    final results = await env.runSession();

    expect(results.b.isSuccessful, isTrue);
    expect(env.ledgerB.hasApplied(event.eventId), isTrue);
    final received = await env.ledgerB.readAttachment(
      shopId: 'shop-1',
      eventId: event.eventId,
      attachmentId: 'photo-1',
    );
    expect(received, isNotNull);
    expect(
      sha256.convert(received!).toString(),
      sha256.convert(bytes).toString(),
    );
  });

  test('tampered frames are rejected', () async {
    final env = await _SyncEnv.create();
    final tampering = _TamperingTransport(env.transportB);
    env.transportA.peer = tampering;

    final engineB = env.buildEngineB();
    final result = await engineB.run(env.transportB);

    expect(result.isSuccessful, isFalse);
    expect(result.error, isA<SyncProtocolException>());
  });

  test('replayed frames are rejected as stale', () async {
    final env = await _SyncEnv.create();
    final duplicating = _DuplicatingTransport(env.transportB);
    env.transportA.peer = duplicating;

    final engineB = env.buildEngineB();
    final result = await engineB.run(env.transportB);

    expect(result.isSuccessful, isFalse);
    expect(result.error, isA<SyncProtocolException>());
  });

  test('a peer with an unregistered signing key is rejected', () async {
    final env = await _SyncEnv.create();
    // Configure B with a public key that does not match the key A signs with.
    final engineB = env.buildEngineB(
      peerEd25519PublicKey: 'bm90LWEtcmVhbC1rZXk=',
    );

    final result = await engineB.run(env.transportB);

    expect(result.isSuccessful, isFalse);
    expect(result.error, isA<SyncProtocolException>());
  });

  test('a rejected event remains pending on its source device', () async {
    final env = await _SyncEnv.create();
    final event = _customerCreatedEvent(
      eventId: 'event-rejected',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Rejected Store',
    );
    env.ledgerA.seed(event);
    env.ledgerB.forcedOutcome = EventApplicationOutcome.rejected;

    final results = await env.runSession();

    expect(results.a.isSuccessful, isFalse);
    expect(env.ledgerA.acked(event.eventId), isFalse);
  });
}

/// A self-contained two-device test harness using real cryptography and an
/// in-memory loopback transport.
class _SyncEnv {
  _SyncEnv._({
    required this.ledgerA,
    required this.ledgerB,
    required this.transportA,
    required this.transportB,
    required this.keyManagerA,
    required this.keyManagerB,
    required this.publicKeyA,
    required this.publicKeyB,
  });

  final _MemoryLedger ledgerA;
  final _MemoryLedger ledgerB;
  final _LoopbackTransport transportA;
  final _LoopbackTransport transportB;
  final CryptoKeyManager keyManagerA;
  final CryptoKeyManager keyManagerB;
  final String publicKeyA;
  final String publicKeyB;

  static const shopId = 'shop-1';

  static Future<_SyncEnv> create() async {
    final storeA = InMemorySecretStore();
    final storeB = InMemorySecretStore();
    final keyManagerA = CryptoKeyManager(storeA);
    final keyManagerB = CryptoKeyManager(storeB);
    // Share one shop data key so encrypted bodies decrypt on both devices.
    final sharedKey = await keyManagerA.getOrCreateShopDataKey(shopId);
    await storeB.write('khata.crypto.shop.$shopId', base64Encode(sharedKey));
    final publicKeyA = await keyManagerA.currentEd25519PublicKey();
    final publicKeyB = await keyManagerB.currentEd25519PublicKey();

    final transportA = _LoopbackTransport();
    final transportB = _LoopbackTransport();
    transportA.peer = transportB;
    transportB.peer = transportA;

    return _SyncEnv._(
      ledgerA: _MemoryLedger(),
      ledgerB: _MemoryLedger(),
      transportA: transportA,
      transportB: transportB,
      keyManagerA: keyManagerA,
      keyManagerB: keyManagerB,
      publicKeyA: publicKeyA,
      publicKeyB: publicKeyB,
    );
  }

  PeerSyncEngine buildEngineA({String sessionId = 'session-1'}) {
    return PeerSyncEngine(
      shopId: shopId,
      myDeviceId: 'device-a',
      myEd25519PublicKey: publicKeyA,
      peerDeviceId: 'device-b',
      peerEd25519PublicKey: publicKeyB,
      ledger: ledgerA,
      keyManager: keyManagerA,
      isInitiator: true,
      sessionId: sessionId,
      messageTimeout: const Duration(seconds: 5),
    );
  }

  PeerSyncEngine buildEngineB({
    String sessionId = 'session-1',
    String? peerEd25519PublicKey,
  }) {
    return PeerSyncEngine(
      shopId: shopId,
      myDeviceId: 'device-b',
      myEd25519PublicKey: publicKeyB,
      peerDeviceId: 'device-a',
      peerEd25519PublicKey: peerEd25519PublicKey ?? publicKeyA,
      ledger: ledgerB,
      keyManager: keyManagerB,
      isInitiator: false,
      sessionId: sessionId,
      messageTimeout: const Duration(seconds: 5),
    );
  }

  Future<({SyncSessionResult a, SyncSessionResult b})> runSession() async {
    final engineA = buildEngineA();
    final engineB = buildEngineB();
    final results = await Future.wait([
      engineA.run(transportA),
      engineB.run(transportB),
    ]);
    return (a: results[0], b: results[1]);
  }
}

/// A minimal in-memory event ledger for exercising the sync engine protocol.
class _MemoryLedger implements EventLedgerRepository {
  final Map<String, SyncEvent> _events = {};
  final Map<String, String> _outbox = {};
  final Map<String, Uint8List> _attachments = {};

  @override
  Stream<void> watchEventAppends(String shopId) => const Stream<void>.empty();

  /// When true, [deviceSequenceCheckpoints] reports no progress, simulating a
  /// device whose checkpoint index was lost while its events remain applied.
  bool reportEmptyCheckpoints = false;
  EventApplicationOutcome? forcedOutcome;

  void seed(SyncEvent event) {
    _events[event.eventId] = event;
    _outbox[event.eventId] = 'pending';
  }

  void markApplied(SyncEvent event) {
    _events[event.eventId] = event;
    _outbox[event.eventId] = 'acknowledged';
  }

  void storeAttachment({
    required String eventId,
    required String attachmentId,
    required Uint8List bytes,
  }) {
    _attachments['$eventId:$attachmentId'] = bytes;
  }

  bool hasApplied(String eventId) => _events.containsKey(eventId);

  bool acked(String eventId) => _outbox[eventId] == 'acknowledged';

  @override
  Future<void> acknowledge(String shopId, String eventId) async {
    _outbox[eventId] = 'acknowledged';
  }

  @override
  Future<int> applyDeferredEvents(String shopId) async => 0;

  @override
  Future<Map<String, int>> deviceSequenceCheckpoints(String shopId) async {
    if (reportEmptyCheckpoints) return <String, int>{};
    final checkpoints = <String, int>{};
    for (final event in _events.values) {
      if (event.shopId != shopId) continue;
      final current = checkpoints[event.deviceId] ?? 0;
      if (event.sequence > current) {
        checkpoints[event.deviceId] = event.sequence;
      }
    }
    return checkpoints;
  }

  @override
  Future<List<SyncEvent>> eventsSince(
    String shopId,
    String deviceId,
    int afterSequence, {
    int limit = 100,
  }) async {
    final result =
        _events.values
            .where(
              (event) =>
                  event.shopId == shopId &&
                  event.deviceId == deviceId &&
                  event.sequence > afterSequence,
            )
            .toList()
          ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return result.take(limit).toList();
  }

  @override
  Future<void> markSent(String shopId, String eventId) async {
    _outbox[eventId] = 'sent';
  }

  @override
  Future<List<SyncEvent>> pendingEvents(
    String shopId, {
    int limit = 100,
  }) async {
    return _events.values
        .where(
          (event) =>
              event.shopId == shopId &&
              (_outbox[event.eventId] == 'pending' ||
                  _outbox[event.eventId] == 'sent'),
        )
        .toList();
  }

  @override
  Future<Uint8List?> readAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) async {
    return _attachments['$eventId:$attachmentId'];
  }

  @override
  Future<void> receiveAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required String contentType,
    required Uint8List bytes,
  }) async {
    _attachments['$eventId:$attachmentId'] = bytes;
  }

  @override
  Future<EventApplicationOutcome> receiveEventJson(
    String shopId,
    String rawEventJson,
  ) async {
    final forcedOutcome = this.forcedOutcome;
    if (forcedOutcome != null) return forcedOutcome;
    final event = SyncEvent.fromJson(
      Map<String, Object?>.from(jsonDecode(rawEventJson) as Map),
    );
    if (event.shopId != shopId) return EventApplicationOutcome.rejected;
    if (_events.containsKey(event.eventId)) {
      return EventApplicationOutcome.duplicate;
    }
    _events[event.eventId] = event;
    _outbox[event.eventId] = 'acknowledged';
    return EventApplicationOutcome.applied;
  }
}

class _LoopbackTransport implements PeerTransport {
  final _messages = StreamController<Uint8List>.broadcast();
  final _states = StreamController<PeerTransportState>.broadcast();

  _LoopbackTransport? peer;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Stream<PeerTransportState> get states => _states.stream;

  @override
  PeerTransportState get state => PeerTransportState.connected;

  @override
  bool get isRelayed => false;

  @override
  Future<void> send(Uint8List bytes) async {
    peer!._messages.add(bytes);
  }

  @override
  Future<void> close() async {
    if (!_messages.isClosed) await _messages.close();
    if (!_states.isClosed) await _states.close();
  }
}

/// Forwards frames to its peer after corrupting the first frame.
class _TamperingTransport extends _LoopbackTransport {
  _TamperingTransport(this.target);

  final _LoopbackTransport target;
  var _tampered = false;

  @override
  Future<void> send(Uint8List bytes) async {
    if (!_tampered) {
      _tampered = true;
      final corrupted = Uint8List.fromList(bytes);
      corrupted[0] ^= 0xff;
      target._messages.add(corrupted);
      return;
    }
    target._messages.add(bytes);
  }
}

/// Forwards every frame twice, simulating a replay attack.
class _DuplicatingTransport extends _LoopbackTransport {
  _DuplicatingTransport(this.target);

  final _LoopbackTransport target;

  @override
  Future<void> send(Uint8List bytes) async {
    target._messages.add(bytes);
    target._messages.add(Uint8List.fromList(bytes));
  }
}

SyncEvent _customerCreatedEvent({
  required String eventId,
  required String deviceId,
  required int sequence,
  required String name,
}) {
  return SyncEvent.create(
    eventId: eventId,
    shopId: 'shop-1',
    entityType: SyncEntityType.customer,
    entityId: 'customer-$sequence',
    eventType: SyncEventType.customerCreated,
    deviceId: deviceId,
    createdAt: DateTime.utc(2026, 1, 1, 0, sequence),
    sequence: sequence,
    payload: {'name': name, 'phone': '03001234567'},
  );
}

SyncEvent _customerCreatedEventWithAttachment({
  required String eventId,
  required String deviceId,
  required int sequence,
  required String name,
  required String attachmentId,
  required String contentType,
  required Uint8List bytes,
}) {
  return SyncEvent.create(
    eventId: eventId,
    shopId: 'shop-1',
    entityType: SyncEntityType.customer,
    entityId: 'customer-$sequence',
    eventType: SyncEventType.customerCreated,
    deviceId: deviceId,
    createdAt: DateTime.utc(2026, 1, 1, 0, sequence),
    sequence: sequence,
    payload: {
      'name': name,
      'phone': '03001234567',
      'attachment_id': attachmentId,
      'attachment_sha256': sha256.convert(bytes).toString(),
      'attachment_content_type': contentType,
    },
  );
}
