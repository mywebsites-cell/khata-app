import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/features/synchronization/domain/event_ledger_repository.dart';
import 'package:khata_app/features/synchronization/domain/sync_event.dart';
import 'package:khata_app/features/synchronization/domain/shop_sync_snapshot.dart';
import 'package:khata_app/infrastructure/local_database/khata_database.dart';
import 'package:khata_app/infrastructure/local_database/local_attachment_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_event_ledger_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_shop_sync_snapshot_store.dart';
import 'package:drift/drift.dart' show Value;

void main() {
  test('applies a snapshot and exports the resulting state', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final store = LocalShopSyncSnapshotStore(
      database,
      LocalAttachmentRepository(),
    );

    await store.applyShop(
      _snapshot(
        vector: const {'device-a': 2},
        customerName: 'Ali',
        customerId: 'customer-1',
        entries: [
          {
            'id': 'entry-1',
            'customer_id': 'customer-1',
            'type': 'due',
            'amount_minor': 500,
            'note': null,
            'receipt_url': null,
            'receipt_attachment_id': null,
            'created_at_utc_micros': 10,
            'created_by': null,
            'revision': 1,
            'deleted_at_utc_micros': null,
          },
        ],
      ),
      snapshotId: 'snapshot-1',
    );

    final customer = await database.select(database.customers).getSingle();
    final entry = await database.select(database.entries).getSingle();
    expect(customer.name, 'Ali');
    expect(customer.balanceMinor, 500);
    expect(entry.amountMinor, 500);
    expect(
      (await database.select(database.deviceSequences).getSingle())
          .lastSequence,
      2,
    );
    final oldEvent = _customerUpdate(
      eventId: 'snapshot-covered-event',
      deviceId: 'device-a',
      sequence: 1,
      name: 'Old name',
    );
    final ledger = LocalEventLedgerRepository(
      database,
      LocalAttachmentRepository(),
    );
    expect(
      await ledger.receiveEventJson('shop-1', jsonEncode(oldEvent.toJson())),
      EventApplicationOutcome.duplicate,
    );

    final exported = await store.exportShop('shop-1');
    expect(exported.sequenceVector, {'device-a': 2});
    expect(exported.state['customers'], hasLength(1));
    expect(exported.state['entries'], hasLength(1));
  });

  test(
    'preserves local outbox edits while importing a newer snapshot',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await _insertShop(database);
      await database
          .into(database.localDeviceIdentities)
          .insert(
            LocalDeviceIdentitiesCompanion.insert(
              id: const Value(1),
              deviceId: 'device-local',
              createdAtUtcMicros: 1,
            ),
          );
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(
              id: 'customer-1',
              shopId: 'shop-1',
              name: 'Offline edit',
              phone: const Value('111'),
              createdAtUtcMicros: 1,
              updatedAtUtcMicros: 2,
              hasLocalChanges: const Value(true),
            ),
          );

      final localEvent = _customerUpdate(
        eventId: 'local-event',
        deviceId: 'device-local',
        sequence: 1,
        name: 'Offline edit',
      );
      await _insertEvent(database, localEvent, outboxStatus: 'sent');
      final remoteHead = _customerUpdate(
        eventId: 'remote-event',
        deviceId: 'device-remote',
        sequence: 1,
        name: 'Server edit',
      );

      final store = LocalShopSyncSnapshotStore(
        database,
        LocalAttachmentRepository(),
      );
      await store.applyShop(
        _snapshot(
          vector: const {'device-remote': 1},
          customerName: 'Server edit',
          customerId: 'customer-1',
          head: remoteHead,
        ),
        snapshotId: 'snapshot-2',
      );

      final customer = await database.select(database.customers).getSingle();
      expect(customer.name, 'Offline edit');
      final head = await database.select(database.eventEntityHeads).getSingle();
      expect(head.eventId, 'local-event');
      final pending = await (database.select(
        database.syncEventOutbox,
      )..where((row) => row.eventId.equals('local-event'))).getSingle();
      expect(pending.status, 'sent');
    },
  );

  test('reconciles sent edits already covered by the snapshot', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await _insertShop(database);
    await database
        .into(database.localDeviceIdentities)
        .insert(
          LocalDeviceIdentitiesCompanion.insert(
            id: const Value(1),
            deviceId: 'device-local',
            createdAtUtcMicros: 1,
          ),
        );
    await database
        .into(database.customers)
        .insert(
          CustomersCompanion.insert(
            id: 'customer-1',
            shopId: 'shop-1',
            name: 'Local sent edit',
            phone: const Value('111'),
            createdAtUtcMicros: 1,
            updatedAtUtcMicros: 2,
          ),
        );
    await _insertEvent(
      database,
      _customerUpdate(
        eventId: 'local-event',
        deviceId: 'device-local',
        sequence: 1,
        name: 'Local sent edit',
      ),
      outboxStatus: 'sent',
    );

    final remoteHead = _customerUpdate(
      eventId: 'remote-event',
      deviceId: 'device-remote',
      sequence: 1,
      name: 'Newer snapshot edit',
    );
    final store = LocalShopSyncSnapshotStore(
      database,
      LocalAttachmentRepository(),
    );
    await store.applyShop(
      _snapshot(
        vector: const {'device-local': 1, 'device-remote': 1},
        customerName: 'Newer snapshot edit',
        customerId: 'customer-1',
        head: remoteHead,
      ),
      snapshotId: 'snapshot-3',
    );

    final customer = await database.select(database.customers).getSingle();
    expect(customer.name, 'Newer snapshot edit');
    final outbox = await (database.select(
      database.syncEventOutbox,
    )..where((row) => row.eventId.equals('local-event'))).getSingle();
    expect(outbox.status, 'acknowledged');
  });
}

ShopSnapshotDocument _snapshot({
  required Map<String, int> vector,
  required String customerName,
  required String customerId,
  List<Map<String, Object?>> entries = const [],
  SyncEvent? head,
}) {
  return ShopSnapshotDocument(
    shopId: 'shop-1',
    sequenceVector: vector,
    state: {
      'shop': {
        'id': 'shop-1',
        'shop_name': 'Test shop',
        'country_code': '92',
        'currency_symbol': 'Rs.',
        'whatsapp_template': 'Hello {name}',
        'updated_at_utc_micros': 1,
        'revision': 1,
      },
      'customers': [
        {
          'id': customerId,
          'name': customerName,
          'phone': '111',
          'photo_url': null,
          'photo_attachment_id': null,
          'balance_minor': 0,
          'created_at_utc_micros': 1,
          'updated_at_utc_micros': 2,
          'revision': 1,
          'deleted_at_utc_micros': null,
        },
      ],
      'entries': entries,
      'event_heads': [
        if (head != null)
          {
            'entity_type': 'customer',
            'entity_id': customerId,
            'device_id': head.deviceId,
            'sequence': head.sequence,
            'event_id': head.eventId,
            'event': head.toJson(),
          },
      ],
    },
    attachments: const [],
  );
}

SyncEvent _customerUpdate({
  required String eventId,
  required String deviceId,
  required int sequence,
  required String name,
}) => SyncEvent.create(
  eventId: eventId,
  shopId: 'shop-1',
  entityType: SyncEntityType.customer,
  entityId: 'customer-1',
  eventType: SyncEventType.customerUpdated,
  deviceId: deviceId,
  createdAt: DateTime.utc(2025),
  sequence: sequence,
  payload: {'name': name, 'phone': '111'},
);

Future<void> _insertShop(KhataDatabase database) => database
    .into(database.shops)
    .insert(ShopsCompanion.insert(id: 'shop-1', updatedAtUtcMicros: 1));

Future<void> _insertEvent(
  KhataDatabase database,
  SyncEvent event, {
  required String outboxStatus,
}) async {
  await database
      .into(database.syncEvents)
      .insert(
        SyncEventsCompanion.insert(
          eventId: event.eventId,
          shopId: event.shopId,
          entityType: event.entityType.name,
          entityId: event.entityId,
          eventType: event.eventType.value,
          schemaVersion: event.schemaVersion,
          deviceId: event.deviceId,
          createdAtUtcMicros: event.createdAtUtc.microsecondsSinceEpoch,
          sequence: event.sequence,
          payloadJson: jsonEncode(event.payload),
          integritySha256: event.integritySha256,
        ),
      );
  await database
      .into(database.syncEventOutbox)
      .insert(
        SyncEventOutboxCompanion.insert(
          eventId: event.eventId,
          status: Value(outboxStatus),
        ),
      );
  await database
      .into(database.processedEvents)
      .insert(
        ProcessedEventsCompanion.insert(
          eventId: event.eventId,
          shopId: event.shopId,
          processedAtUtcMicros: event.createdAtUtc.microsecondsSinceEpoch,
        ),
      );
  await database
      .into(database.deviceSequences)
      .insert(
        DeviceSequencesCompanion.insert(
          shopId: event.shopId,
          deviceId: event.deviceId,
          lastSequence: event.sequence,
        ),
      );
  await database
      .into(database.eventEntityHeads)
      .insert(
        EventEntityHeadsCompanion.insert(
          shopId: event.shopId,
          entityType: event.entityType.name,
          entityId: event.entityId,
          deviceId: event.deviceId,
          sequence: event.sequence,
          eventId: event.eventId,
        ),
      );
}
