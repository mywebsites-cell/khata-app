import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/infrastructure/local_database/khata_database.dart';
import 'package:path/path.dart' as path;

void main() {
  test('creates the versioned schema and enables foreign keys', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    expect(database.schemaVersion, 3);
    final foreignKeys = await database
        .customSelect('PRAGMA foreign_keys')
        .getSingle();
    expect(foreignKeys.read<int>('foreign_keys'), 1);
    expect(await database.select(database.shops).get(), isEmpty);
  });

  test(
    'upgrades a version 1 database without losing existing records',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'khata_db_migration_test_',
      );
      final databaseFile = File(path.join(directory.path, 'khata.sqlite'));
      var database = KhataDatabase(NativeDatabase(databaseFile));

      try {
        await _insertShop(database, 'shop-legacy');
        await database
            .into(database.customers)
            .insert(
              CustomersCompanion.insert(
                id: 'customer-legacy',
                shopId: 'shop-legacy',
                name: 'Legacy Customer',
                balanceMinor: const Value(1250),
                createdAtUtcMicros: 10,
                updatedAtUtcMicros: 20,
              ),
            );
        await database
            .into(database.entries)
            .insert(
              EntriesCompanion.insert(
                id: 'entry-legacy',
                shopId: 'shop-legacy',
                customerId: 'customer-legacy',
                type: 'due',
                amountMinor: 1250,
                createdAtUtcMicros: 10,
              ),
            );

        await database.customStatement('DROP TRIGGER sync_events_no_update');
        await database.customStatement('DROP TRIGGER sync_events_no_delete');
        await database.customStatement(
          'DROP TRIGGER quarantined_events_no_update',
        );
        await database.customStatement(
          'DROP TRIGGER quarantined_events_no_delete',
        );
        for (final table in [
          'event_entity_heads',
          'event_attachments',
          'sync_event_outbox',
          'processed_events',
          'quarantined_events',
          'shop_event_baselines',
          'sync_events',
          'device_sequences',
          'local_device_identities',
        ]) {
          await database.customStatement('DROP TABLE $table');
        }
        await database.customStatement('PRAGMA user_version = 1');
        await database.close();

        database = KhataDatabase(NativeDatabase(databaseFile));
        final customer = await database.select(database.customers).getSingle();
        expect(database.schemaVersion, 3);
        expect(customer.name, 'Legacy Customer');
        expect(customer.balanceMinor, 1250);
        expect(
          (await database.select(database.entries).getSingle()).id,
          'entry-legacy',
        );
        expect(await database.select(database.syncEvents).get(), isEmpty);
        expect(await database.select(database.deviceSequences).get(), isEmpty);
      } finally {
        await database.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test('persists records across closing and reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp('khata_db_test_');
    final databaseFile = File(path.join(directory.path, 'khata.sqlite'));
    var database = KhataDatabase(NativeDatabase(databaseFile));

    try {
      await _insertShop(database, 'shop-1');
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion.insert(
              id: 'customer-1',
              shopId: 'shop-1',
              name: 'Ali Store',
              balanceMinor: const Value(1250),
              createdAtUtcMicros: 100,
              updatedAtUtcMicros: 100,
            ),
          );
      await database.close();

      database = KhataDatabase(NativeDatabase(databaseFile));
      final customer = await database.select(database.customers).getSingle();
      expect(customer.name, 'Ali Store');
      expect(customer.balanceMinor, 1250);
    } finally {
      await database.close();
      await directory.delete(recursive: true);
    }
  });

  test('composite foreign key prevents cross-shop customer entries', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await _insertShop(database, 'shop-1');
    await _insertShop(database, 'shop-2');
    await database
        .into(database.customers)
        .insert(
          CustomersCompanion.insert(
            id: 'customer-1',
            shopId: 'shop-1',
            name: 'Ali Store',
            createdAtUtcMicros: 100,
            updatedAtUtcMicros: 100,
          ),
        );

    await expectLater(
      database
          .into(database.entries)
          .insert(
            EntriesCompanion.insert(
              id: 'entry-1',
              shopId: 'shop-2',
              customerId: 'customer-1',
              type: 'due',
              amountMinor: 100,
              createdAtUtcMicros: 100,
            ),
          ),
      throwsA(anything),
    );
    expect(await database.select(database.entries).get(), isEmpty);
  });
}

Future<void> _insertShop(KhataDatabase database, String shopId) {
  return database
      .into(database.shops)
      .insert(ShopsCompanion.insert(id: shopId, updatedAtUtcMicros: 100));
}
