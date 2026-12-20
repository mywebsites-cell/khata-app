import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/errors/app_exception.dart';
import 'package:khata_app/features/attachments/domain/attachment_payload.dart';
import 'package:khata_app/features/synchronization/domain/event_ledger_repository.dart';
import 'package:khata_app/features/synchronization/domain/sync_event.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';
import 'package:khata_app/infrastructure/local_database/event_mutation_capture.dart';
import 'package:khata_app/infrastructure/local_database/khata_database.dart';
import 'package:khata_app/infrastructure/local_database/local_attachment_store.dart';
import 'package:khata_app/infrastructure/local_database/local_device_identity_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_event_baseline_service.dart';
import 'package:khata_app/infrastructure/local_database/local_event_ledger_repository.dart';
import 'package:path/path.dart' as path;

void main() {
  test('validates versioned envelopes and detects payload tampering', () {
    final event = _customerCreatedEvent();
    final roundTrip = SyncEvent.fromJson(event.toJson());
    expect(roundTrip.hasValidIntegrity, isTrue);

    final tampered = event.toJson()
      ..['payload'] = {'name': 'Altered', 'phone': ''};
    expect(() => SyncEvent.fromJson(tampered), throwsFormatException);

    final unsupported = event.toJson()..['schema_version'] = 99;
    expect(() => SyncEvent.fromJson(unsupported), throwsFormatException);
  });

  test(
    'local mutation and event append commit or roll back together',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await _insertShop(database, 'shop-1');
      final capture = _capture(database);

      await capture.capture<void>(
        shopId: 'shop-1',
        mutation: () async {
          await database
              .into(database.customers)
              .insert(
                CustomersCompanion.insert(
                  id: 'customer-ok',
                  shopId: 'shop-1',
                  name: 'Ali Store',
                  createdAtUtcMicros: 10,
                  updatedAtUtcMicros: 10,
                ),
              );
        },
        eventFor: (_) => _customerDraft('customer-ok'),
      );
      expect(await database.select(database.syncEvents).get(), hasLength(1));
      expect(
        await database.select(database.syncEventOutbox).get(),
        hasLength(1),
      );
      expect(
        (await database.select(database.deviceSequences).getSingle())
            .lastSequence,
        1,
      );
      await expectLater(
        capture.capture<void>(
          shopId: 'shop-1',
          mutation: () async {
            throw const AppException(
              AppErrorCategory.validation,
              'Simulated business failure.',
            );
          },
          eventFor: (_) => _customerDraft('customer-not-written'),
        ),
        throwsA(isA<AppException>()),
      );
      expect(await database.select(database.syncEvents).get(), hasLength(1));

      await database.customStatement('''
      CREATE TRIGGER reject_test_events
      BEFORE INSERT ON sync_events
      BEGIN
        SELECT RAISE(ABORT, 'test event failure');
      END
    ''');
      await expectLater(
        capture.capture<void>(
          shopId: 'shop-1',
          mutation: () async {
            await database
                .into(database.customers)
                .insert(
                  CustomersCompanion.insert(
                    id: 'customer-rolled-back',
                    shopId: 'shop-1',
                    name: 'Should roll back',
                    createdAtUtcMicros: 11,
                    updatedAtUtcMicros: 11,
                  ),
                );
          },
          eventFor: (_) => _customerDraft('customer-rolled-back'),
        ),
        throwsA(anything),
      );
      expect(
        await (database.select(
          database.customers,
        )..where((row) => row.id.equals('customer-rolled-back'))).get(),
        isEmpty,
      );
      expect(await database.select(database.syncEvents).get(), hasLength(1));
      expect(
        (await database.select(database.deviceSequences).getSingle())
            .lastSequence,
        1,
      );
    },
  );

  test('ledger rows are append-only and acknowledge is shop scoped', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await _insertShop(database, 'shop-1');
    await _insertShop(database, 'shop-2');
    final repository = LocalEventLedgerRepository(
      database,
      _FakeAttachmentStore(),
    );
    await _capture(database).capture<SyncEvent>(
      shopId: 'shop-1',
      mutation: () async => _customerCreatedEvent(),
      eventFor: (_) => _customerDraft('customer-1'),
    );
    final event = await database.select(database.syncEvents).getSingle();

    await expectLater(
      database.customStatement(
        "UPDATE sync_events SET payload_json = '{}' WHERE event_id = '${event.eventId}'",
      ),
      throwsA(anything),
    );
    await expectLater(
      (database.delete(
        database.syncEvents,
      )..where((row) => row.eventId.equals(event.eventId))).go(),
      throwsA(anything),
    );
    await expectLater(
      repository.acknowledge('shop-2', event.eventId),
      throwsA(isA<AppException>()),
    );
    await repository.markSent('shop-1', event.eventId);
    expect(
      (await repository.pendingEvents('shop-1')).single.eventId,
      event.eventId,
    );
    await repository.acknowledge('shop-1', event.eventId);
    await repository.acknowledge('shop-1', event.eventId);
    expect(
      (await database.select(database.syncEventOutbox).getSingle()).status,
      'acknowledged',
    );
  });

  test(
    'remote receive is ordered, duplicate-safe, and preserves void history',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await _insertShop(database, 'shop-1');
      await _insertCustomer(database, 'shop-1', 'customer-1');
      final repository = LocalEventLedgerRepository(
        database,
        _FakeAttachmentStore(),
      );
      final recorded = _entryRecordedEvent(
        eventId: 'event-entry',
        sequence: 1,
        amountMinor: 1250,
      );
      final voided = _entryVoidedEvent(
        eventId: 'event-void',
        sequence: 2,
        causationId: recorded.eventId,
      );

      expect(
        await repository.receiveEventJson(
          'shop-1',
          jsonEncode(voided.toJson()),
        ),
        EventApplicationOutcome.deferred,
      );
      expect(
        await repository.receiveEventJson(
          'shop-1',
          jsonEncode(recorded.toJson()),
        ),
        EventApplicationOutcome.applied,
      );
      expect(
        await repository.receiveEventJson(
          'shop-1',
          jsonEncode(recorded.toJson()),
        ),
        EventApplicationOutcome.duplicate,
      );
      expect(await repository.applyDeferredEvents('shop-1'), 0);

      final customer = await database.select(database.customers).getSingle();
      final entry = await database.select(database.entries).getSingle();
      expect(customer.balanceMinor, 0);
      expect(entry.amountMinor, 1250);
      expect(entry.deletedAtUtcMicros, isNotNull);
      expect(await database.select(database.syncEvents).get(), hasLength(2));
      expect(
        (await database.select(database.deviceSequences).getSingle())
            .lastSequence,
        2,
      );
    },
  );

  test(
    'invalid versions and event ID collisions are quarantined; other-shop events are rejected',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await _insertShop(database, 'shop-1');
      await _insertShop(database, 'shop-2');
      final repository = LocalEventLedgerRepository(
        database,
        _FakeAttachmentStore(),
      );
      final event = _customerCreatedEvent();
      final unsupported = event.toJson()..['schema_version'] = 99;

      expect(
        await repository.receiveEventJson('shop-1', jsonEncode(unsupported)),
        EventApplicationOutcome.quarantined,
      );
      expect(
        await repository.receiveEventJson('shop-2', jsonEncode(event.toJson())),
        EventApplicationOutcome.rejected,
      );
      expect(
        await repository.receiveEventJson('shop-1', jsonEncode(event.toJson())),
        EventApplicationOutcome.applied,
      );
      final collidingEvent = SyncEvent.create(
        eventId: event.eventId,
        shopId: event.shopId,
        entityType: event.entityType,
        entityId: event.entityId,
        eventType: event.eventType,
        deviceId: event.deviceId,
        createdAt: event.createdAtUtc,
        sequence: 2,
        payload: {'name': 'Different payload', 'phone': ''},
      );
      expect(
        await repository.receiveEventJson(
          'shop-1',
          jsonEncode(collidingEvent.toJson()),
        ),
        EventApplicationOutcome.quarantined,
      );
      expect(
        await database.select(database.quarantinedEvents).get(),
        hasLength(2),
      );
      expect(await database.select(database.customers).get(), hasLength(1));
    },
  );

  test(
    'received attachments are hash-checked before deferred event application',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'khata_event_attachment_',
      );
      final store = _FakeAttachmentStore(directory);
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      addTearDown(() => directory.delete(recursive: true));
      await _insertShop(database, 'shop-1');
      final repository = LocalEventLedgerRepository(database, store);
      final bytes = Uint8List.fromList([0xff, 0xd8, 0xff, 0x00]);
      final attachmentEvent = SyncEvent.create(
        eventId: 'event-customer-photo',
        shopId: 'shop-1',
        entityType: SyncEntityType.customer,
        entityId: 'customer-photo',
        eventType: SyncEventType.customerCreated,
        deviceId: 'remote-device',
        createdAt: DateTime.utc(2026, 1, 1),
        sequence: 1,
        payload: {
          'name': 'Photo Customer',
          'phone': '',
          'attachment_id': 'photo-1',
          'attachment_sha256': sha256.convert(bytes).toString(),
          'attachment_content_type': 'image/jpeg',
        },
      );

      expect(
        await repository.receiveEventJson(
          'shop-1',
          jsonEncode(attachmentEvent.toJson()),
        ),
        EventApplicationOutcome.deferred,
      );
      await expectLater(
        repository.receiveAttachment(
          shopId: 'shop-1',
          eventId: attachmentEvent.eventId,
          attachmentId: 'photo-1',
          contentType: 'image/jpeg',
          bytes: Uint8List.fromList([1, 2, 3]),
        ),
        throwsA(isA<AppException>()),
      );
      expect(await database.select(database.customers).get(), isEmpty);

      await repository.receiveAttachment(
        shopId: 'shop-1',
        eventId: attachmentEvent.eventId,
        attachmentId: 'photo-1',
        contentType: 'image/jpeg',
        bytes: bytes,
      );
      final customer = await database.select(database.customers).getSingle();
      expect(customer.photoPath, isNotNull);
      expect(
        await database.select(database.eventAttachments).get(),
        hasLength(1),
      );
    },
  );

  test(
    'concurrent customer updates converge by stable device ordering',
    () async {
      final firstArrival = await _resolveConcurrentUpdates(
        reverseArrival: false,
      );
      final secondArrival = await _resolveConcurrentUpdates(
        reverseArrival: true,
      );
      expect(firstArrival, 'Change from device B');
      expect(secondArrival, firstArrival);
    },
  );

  test('outbox retry state survives database restart', () async {
    final directory = await Directory.systemTemp.createTemp(
      'khata_event_outbox_',
    );
    final databaseFile = File(path.join(directory.path, 'khata.sqlite'));
    var database = KhataDatabase(NativeDatabase(databaseFile));

    try {
      await _insertShop(database, 'shop-1');
      var repository = LocalEventLedgerRepository(
        database,
        _FakeAttachmentStore(),
      );
      await _capture(database).capture<void>(
        shopId: 'shop-1',
        mutation: () async {},
        eventFor: (_) => _customerDraft('customer-1'),
      );
      final event = await database.select(database.syncEvents).getSingle();
      await repository.markSent('shop-1', event.eventId);
      await database.close();

      database = KhataDatabase(NativeDatabase(databaseFile));
      repository = LocalEventLedgerRepository(database, _FakeAttachmentStore());
      expect(
        (await repository.pendingEvents('shop-1')).single.eventId,
        event.eventId,
      );
      expect(
        (await database.select(database.syncEventOutbox).getSingle())
            .attemptCount,
        1,
      );
      await repository.acknowledge('shop-1', event.eventId);
      expect(await repository.pendingEvents('shop-1'), isEmpty);
    } finally {
      await database.close();
      await directory.delete(recursive: true);
    }
  });

  test(
    'baseline creation is idempotent and does not fabricate events',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'khata_baseline_attachment_',
      );
      final photoFile = File(path.join(directory.path, 'photo.jpg'));
      await photoFile.writeAsBytes([0xff, 0xd8, 0xff], flush: true);
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      addTearDown(() => directory.delete(recursive: true));
      await _insertShop(database, 'shop-1');
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(
              id: 'customer-1',
              shopId: 'shop-1',
              name: 'Ali Store',
              photoPath: Value(photoFile.path),
              createdAtUtcMicros: 1,
              updatedAtUtcMicros: 1,
            ),
          );
      final service = LocalEventBaselineService(database);

      await service.establishRemoteImportBaseline('shop-1');
      await service.establishRemoteImportBaseline('shop-1');
      final baselines = await database
          .select(database.shopEventBaselines)
          .get();
      expect(baselines, hasLength(1));
      expect(baselines.single.customerCount, 1);
      expect(baselines.single.snapshotSha256, hasLength(64));
      expect(await database.select(database.syncEvents).get(), isEmpty);
    },
  );
}

Future<String> _resolveConcurrentUpdates({required bool reverseArrival}) async {
  final database = KhataDatabase(NativeDatabase.memory());
  try {
    await _insertShop(database, 'shop-1');
    await _insertCustomer(database, 'shop-1', 'customer-1');
    final repository = LocalEventLedgerRepository(
      database,
      _FakeAttachmentStore(),
    );
    final deviceA = _customerUpdatedEvent(
      eventId: 'event-update-a',
      deviceId: 'device-a',
      name: 'Change from device A',
    );
    final deviceB = _customerUpdatedEvent(
      eventId: 'event-update-b',
      deviceId: 'device-b',
      name: 'Change from device B',
    );
    final ordered = reverseArrival ? [deviceB, deviceA] : [deviceA, deviceB];
    for (final event in ordered) {
      await repository.receiveEventJson('shop-1', jsonEncode(event.toJson()));
    }
    return (await database.select(database.customers).getSingle()).name;
  } finally {
    await database.close();
  }
}

SyncEvent _customerCreatedEvent() => SyncEvent.create(
  eventId: 'event-customer',
  shopId: 'shop-1',
  entityType: SyncEntityType.customer,
  entityId: 'customer-1',
  eventType: SyncEventType.customerCreated,
  deviceId: 'device-remote',
  createdAt: DateTime.utc(2026, 1, 1),
  sequence: 1,
  payload: {'name': 'Ali Store', 'phone': '03001234567'},
);

SyncEventDraft _customerDraft(String customerId) => SyncEventDraft(
  entityType: SyncEntityType.customer,
  entityId: customerId,
  eventType: SyncEventType.customerCreated,
  createdAt: DateTime.utc(2026, 1, 1),
  payload: {'name': 'Ali Store', 'phone': '03001234567'},
);

SyncEvent _entryRecordedEvent({
  required String eventId,
  required int sequence,
  required int amountMinor,
}) => SyncEvent.create(
  eventId: eventId,
  shopId: 'shop-1',
  entityType: SyncEntityType.entry,
  entityId: 'entry-1',
  eventType: SyncEventType.entryRecorded,
  deviceId: 'remote-device',
  createdAt: DateTime.utc(2026, 1, 1, 0, sequence),
  sequence: sequence,
  payload: {
    'customer_id': 'customer-1',
    'type': EntryType.due.name,
    'amount_minor': amountMinor,
  },
);

SyncEvent _entryVoidedEvent({
  required String eventId,
  required int sequence,
  required String causationId,
}) => SyncEvent.create(
  eventId: eventId,
  shopId: 'shop-1',
  entityType: SyncEntityType.entry,
  entityId: 'entry-1',
  eventType: SyncEventType.entryVoided,
  deviceId: 'remote-device',
  createdAt: DateTime.utc(2026, 1, 1, 0, sequence),
  sequence: sequence,
  payload: {'entry_id': 'entry-1'},
  causationId: causationId,
);

SyncEvent _customerUpdatedEvent({
  required String eventId,
  required String deviceId,
  required String name,
}) => SyncEvent.create(
  eventId: eventId,
  shopId: 'shop-1',
  entityType: SyncEntityType.customer,
  entityId: 'customer-1',
  eventType: SyncEventType.customerUpdated,
  deviceId: deviceId,
  createdAt: DateTime.utc(2026, 1, 1),
  sequence: 1,
  payload: {'name': name, 'phone': ''},
);

EventMutationCapture _capture(KhataDatabase database) => EventMutationCapture(
  database: database,
  deviceIdentityRepository: LocalDeviceIdentityRepository(database),
);

Future<void> _insertShop(KhataDatabase database, String shopId) {
  return database
      .into(database.shops)
      .insert(ShopsCompanion.insert(id: shopId, updatedAtUtcMicros: 1));
}

Future<void> _insertCustomer(
  KhataDatabase database,
  String shopId,
  String customerId,
) async {
  await database
      .into(database.customers)
      .insert(
        CustomersCompanion.insert(
          id: customerId,
          shopId: shopId,
          name: 'Ali Store',
          createdAtUtcMicros: 1,
          updatedAtUtcMicros: 1,
        ),
      );
}

class _FakeAttachmentStore implements LocalAttachmentStore {
  _FakeAttachmentStore([this.directory]);

  final Directory? directory;

  @override
  Future<String> saveAttachment(AttachmentPayload payload) {
    throw UnimplementedError();
  }

  @override
  Future<String> saveImportedAttachment(
    Uint8List bytes, {
    required String stableKey,
    String contentType = 'image/jpeg',
  }) async {
    final extension = switch (contentType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final file = File(path.join(directory!.path, '$stableKey.$extension'));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<void> deleteAttachment(String localPath) async {
    final file = File(localPath);
    if (await file.exists()) await file.delete();
  }
}
