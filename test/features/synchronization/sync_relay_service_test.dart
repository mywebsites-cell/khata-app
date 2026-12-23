import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/security/secret_store.dart';
import 'package:khata_app/features/synchronization/domain/event_ledger_repository.dart';
import 'package:khata_app/features/synchronization/domain/shop_key_manager.dart';
import 'package:khata_app/features/synchronization/domain/sync_event.dart';
import 'package:khata_app/features/synchronization/domain/sync_relay_repository.dart';
import 'package:khata_app/features/synchronization/domain/sync_relay_service.dart';
import 'package:khata_app/features/synchronization/domain/shop_sync_snapshot.dart';
import 'package:khata_app/infrastructure/security/crypto_key_manager.dart';

void main() {
  late CryptoKeyManager keyManager;

  setUp(() {
    keyManager = CryptoKeyManager(InMemorySecretStore());
  });

  test('uploads event envelopes encrypted and leaves them retryable', () async {
    final event = _customerEvent();
    final ledger = _MemoryLedger(events: [event]);
    final relay = _MemoryRelay();
    final service = SyncRelayService(
      ledger: ledger,
      keyManager: keyManager,
      relay: relay,
      snapshotStore: _MemorySnapshotStore(),
    );

    final result = await service.runOnce(
      shopId: event.shopId,
      deviceId: event.deviceId,
    );

    expect(result.sent, 1);
    expect(ledger.sent, [event.eventId]);
    final encrypted = relay.uploaded.single.payload;
    expect(jsonEncode(encrypted.toJson()), isNot(contains('Customer name')));
    expect(
      utf8.decode(await keyManager.decryptForShop(event.shopId, encrypted)),
      jsonEncode(event.toJson()),
    );
  });

  test('applies and acknowledges valid incoming events', () async {
    final event = _customerEvent();
    final encrypted = await keyManager.encryptForShop(
      event.shopId,
      utf8.encode(jsonEncode(event.toJson())),
    );
    final relay = _MemoryRelay(
      incoming: [
        EncryptedRelayEvent(
          eventId: event.eventId,
          senderDeviceId: event.deviceId,
          sequence: event.sequence,
          payload: encrypted,
          createdAt: event.createdAtUtc,
        ),
      ],
    );
    final ledger = _MemoryLedger();
    final service = SyncRelayService(
      ledger: ledger,
      keyManager: keyManager,
      relay: relay,
      snapshotStore: _MemorySnapshotStore(),
    );

    final result = await service.runOnce(
      shopId: event.shopId,
      deviceId: 'device-receiver',
    );

    expect(result.received, 1);
    expect(result.applied, 1);
    expect(
      ledger.received.map((item) => item.eventId),
      everyElement(event.eventId),
    );
    expect(relay.acknowledged, [event.eventId]);
  });

  test('a stale device applies and acknowledges the latest snapshot', () async {
    final document = ShopSnapshotDocument(
      shopId: 'shop-1',
      sequenceVector: const {'device-sender': 1},
      state: const {},
      attachments: const [],
    );
    final encrypted = await keyManager.encryptForShop(
      'shop-1',
      utf8.encode(jsonEncode(document.toJson())),
    );
    final operations = <String>[];
    final relay = _MemoryRelay()
      ..operations = operations
      ..snapshot = ShopSyncSnapshot(
        snapshotId: 'snapshot-current',
        generation: 4,
        sequenceVector: document.sequenceVector,
        payload: encrypted,
        requiresSnapshot: true,
      );
    final store = _MemorySnapshotStore(operations: operations);
    final service = SyncRelayService(
      ledger: _MemoryLedger(
        events: [_customerEvent(deviceId: 'device-returning')],
      ),
      keyManager: keyManager,
      relay: relay,
      snapshotStore: store,
    );

    final result = await service.runOnce(
      shopId: 'shop-1',
      deviceId: 'device-returning',
    );

    expect(store.appliedDocuments, 1);
    expect(store.applied?.snapshotId, 'snapshot-current');
    expect(relay.acknowledgedSnapshots, ['snapshot-current']);
    expect(result.snapshotApplied, isTrue);
    expect(
      operations.indexOf('event-upload'),
      lessThan(operations.indexOf('snapshot-applied')),
    );
    expect(relay.cleanupQueueRuns, 1);
  });

  test('does not acknowledge an event that remains deferred', () async {
    final event = _customerEvent();
    final encrypted = await keyManager.encryptForShop(
      event.shopId,
      utf8.encode(jsonEncode(event.toJson())),
    );
    final relay = _MemoryRelay(
      incoming: [
        EncryptedRelayEvent(
          eventId: event.eventId,
          senderDeviceId: event.deviceId,
          sequence: event.sequence,
          payload: encrypted,
          createdAt: event.createdAtUtc,
        ),
      ],
    );
    final service = SyncRelayService(
      ledger: _MemoryLedger(outcome: EventApplicationOutcome.deferred),
      keyManager: keyManager,
      relay: relay,
      snapshotStore: _MemorySnapshotStore(),
    );

    await service.runOnce(shopId: event.shopId, deviceId: 'device-receiver');

    expect(relay.acknowledged, isEmpty);
  });

  test(
    'does not acknowledge an event until its attachment is available',
    () async {
      final attachment = Uint8List.fromList([1, 2, 3]);
      final event = _customerEvent(
        payload: {
          'name': 'Customer name',
          'phone': '123',
          'attachment_id': 'photo-1',
          'attachment_sha256': sha256.convert(attachment).toString(),
          'attachment_content_type': 'image/jpeg',
        },
      );
      final encrypted = await keyManager.encryptForShop(
        event.shopId,
        utf8.encode(jsonEncode(event.toJson())),
      );
      final relay = _MemoryRelay(
        incoming: [
          EncryptedRelayEvent(
            eventId: event.eventId,
            senderDeviceId: event.deviceId,
            sequence: event.sequence,
            payload: encrypted,
            createdAt: event.createdAtUtc,
          ),
        ],
      );
      final service = SyncRelayService(
        ledger: _MemoryLedger(),
        keyManager: keyManager,
        relay: relay,
        snapshotStore: _MemorySnapshotStore(),
      );

      await service.runOnce(shopId: event.shopId, deviceId: 'device-receiver');

      expect(relay.acknowledged, isEmpty);
    },
  );

  test('rejects relay metadata that disagrees with encrypted event', () async {
    final event = _customerEvent();
    final encrypted = await keyManager.encryptForShop(
      event.shopId,
      utf8.encode(jsonEncode(event.toJson())),
    );
    final relay = _MemoryRelay(
      incoming: [
        EncryptedRelayEvent(
          eventId: 'different-event',
          senderDeviceId: event.deviceId,
          sequence: event.sequence,
          payload: encrypted,
          createdAt: event.createdAtUtc,
        ),
      ],
    );
    final service = SyncRelayService(
      ledger: _MemoryLedger(),
      keyManager: keyManager,
      relay: relay,
      snapshotStore: _MemorySnapshotStore(),
    );

    await expectLater(
      service.runOnce(shopId: event.shopId, deviceId: 'device-receiver'),
      throwsFormatException,
    );
    expect(relay.acknowledged, isEmpty);
  });
}

SyncEvent _customerEvent({
  Map<String, Object?> payload = const {
    'name': 'Customer name',
    'phone': '123',
  },
  String deviceId = 'device-sender',
}) => SyncEvent.create(
  eventId: 'event-1',
  shopId: 'shop-1',
  entityType: SyncEntityType.customer,
  entityId: 'customer-1',
  eventType: SyncEventType.customerCreated,
  deviceId: deviceId,
  createdAt: DateTime.utc(2025),
  sequence: 1,
  payload: payload,
);

class _MemoryLedger implements EventLedgerRepository {
  _MemoryLedger({
    this.events = const [],
    this.outcome = EventApplicationOutcome.applied,
  });

  final List<SyncEvent> events;
  final EventApplicationOutcome outcome;
  final sent = <String>[];
  final received = <SyncEvent>[];
  final _receivedIds = <String>{};

  @override
  Stream<void> watchEventAppends(String shopId) => const Stream<void>.empty();

  @override
  Future<void> acknowledge(String shopId, String eventId) async {}

  @override
  Future<int> applyDeferredEvents(String shopId) async => 0;

  @override
  Future<Map<String, int>> deviceSequenceCheckpoints(String shopId) async => {};

  @override
  Future<List<SyncEvent>> eventsSince(
    String shopId,
    String deviceId,
    int afterSequence, {
    int limit = 100,
  }) async => [];

  @override
  Future<void> markSent(String shopId, String eventId) async {
    sent.add(eventId);
  }

  @override
  Future<List<SyncEvent>> pendingEvents(
    String shopId, {
    int limit = 100,
  }) async => events;

  @override
  Future<Uint8List?> readAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) async => null;

  @override
  Future<EventApplicationOutcome> receiveEventJson(
    String shopId,
    String rawEventJson,
  ) async {
    final raw = jsonDecode(rawEventJson) as Map<String, Object?>;
    final event = SyncEvent.fromJson(raw);
    received.add(event);
    if (!_receivedIds.add(event.eventId) &&
        outcome == EventApplicationOutcome.applied) {
      return EventApplicationOutcome.duplicate;
    }
    return outcome;
  }

  @override
  Future<void> receiveAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required String contentType,
    required Uint8List bytes,
  }) async {}
}

class _MemoryRelay implements SyncRelayRepository {
  _MemoryRelay({this.incoming = const []});

  final List<EncryptedRelayEvent> incoming;
  List<String>? operations;
  ShopSyncSnapshot? snapshot;
  final uploaded = <EncryptedRelayEvent>[];
  final acknowledged = <String>[];
  final acknowledgedSnapshots = <String>[];
  final snapshotAttachments = <String, Uint8List>{};
  final _acknowledged = <String>{};
  int cleanupQueueRuns = 0;

  @override
  Future<List<String>> acknowledgeSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required int generation,
  }) async {
    acknowledgedSnapshots.add(snapshotId);
    return [];
  }

  @override
  Future<ShopSyncSnapshot> fetchSnapshot({
    required String shopId,
    required String deviceId,
  }) async {
    operations?.add('snapshot-fetch');
    return snapshot ??
        const ShopSyncSnapshot(
          snapshotId: null,
          generation: null,
          sequenceVector: {},
          payload: null,
          requiresSnapshot: false,
        );
  }

  @override
  Future<Uint8List?> downloadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required String attachmentId,
  }) async => snapshotAttachments['$snapshotId:$attachmentId'];

  @override
  Future<int> processStorageCleanupQueue({
    required String shopId,
    required String deviceId,
    int limit = 20,
  }) async {
    cleanupQueueRuns++;
    return 0;
  }

  @override
  Future<PublishedShopSnapshot> publishSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required Map<String, int> sequenceVector,
    required EncryptedPayload payload,
  }) async => const PublishedShopSnapshot(generation: 1);

  @override
  Future<void> acknowledgeEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
  }) async {
    acknowledged.add(eventId);
    _acknowledged.add(eventId);
  }

  @override
  Future<Uint8List?> downloadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) async => null;

  @override
  Future<List<EncryptedRelayEvent>> fetchPendingEvents({
    required String shopId,
    required String deviceId,
    int limit = 100,
  }) async => incoming
      .where(
        (event) =>
            event.senderDeviceId != deviceId &&
            !_acknowledged.contains(event.eventId),
      )
      .take(limit)
      .toList();

  @override
  Future<void> uploadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required Uint8List encryptedBytes,
  }) async {}

  @override
  Future<void> uploadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required ShopSnapshotAttachment attachment,
    required Uint8List encryptedBytes,
  }) async {
    snapshotAttachments['$snapshotId:${attachment.id}'] = encryptedBytes;
  }

  @override
  Future<bool> uploadEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
    required int sequence,
    required EncryptedPayload payload,
  }) async {
    operations?.add('event-upload');
    uploaded.add(
      EncryptedRelayEvent(
        eventId: eventId,
        senderDeviceId: deviceId,
        sequence: sequence,
        payload: payload,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    return true;
  }

  @override
  Stream<void> watchShopEvents(String shopId) => const Stream.empty();
}

class _MemorySnapshotStore implements ShopSnapshotStore {
  _MemorySnapshotStore({this.operations});

  final List<String>? operations;
  AppliedShopSnapshot? applied;
  Map<String, int> sequenceVector = const {};
  int appliedDocuments = 0;

  @override
  Future<void> applyShop(
    ShopSnapshotDocument snapshot, {
    required String snapshotId,
  }) async {
    appliedDocuments++;
    operations?.add('snapshot-applied');
    sequenceVector = snapshot.sequenceVector;
  }

  @override
  Future<ShopSnapshotDocument> exportShop(String shopId) async =>
      ShopSnapshotDocument(
        shopId: shopId,
        sequenceVector: sequenceVector,
        state: const {},
        attachments: const [],
      );

  @override
  Future<AppliedShopSnapshot?> lastApplied(String shopId) async => applied;

  @override
  Future<void> markApplied(
    String shopId,
    String snapshotId,
    int generation,
  ) async {
    applied = AppliedShopSnapshot(
      snapshotId: snapshotId,
      generation: generation,
    );
  }

  @override
  Future<void> eraseShop(String shopId) async {
    applied = null;
    sequenceVector = const {};
  }
}
