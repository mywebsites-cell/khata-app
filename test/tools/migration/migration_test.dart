import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/tools/migration/migration_mapper.dart';
import 'package:khata_app/tools/migration/migration_package.dart';
import 'package:khata_app/tools/migration/migration_reconciler.dart';
import 'package:khata_app/tools/migration/migration_target.dart';
import 'package:khata_app/tools/migration/migration_types.dart';

void main() {
  group('minorUnitsFromNumeric', () {
    test('converts whole, fractional and negative amounts', () {
      expect(minorUnitsFromNumeric('10'), 1000);
      expect(minorUnitsFromNumeric('10.5'), 1050);
      expect(minorUnitsFromNumeric('10.05'), 1005);
      expect(minorUnitsFromNumeric('0'), 0);
      expect(minorUnitsFromNumeric('0.01'), 1);
      expect(minorUnitsFromNumeric('-10.25'), -1025);
      expect(minorUnitsFromNumeric('+7.50'), 750);
      expect(minorUnitsFromNumeric('.5'), 50);
    });

    test('rejects more than two decimal places', () {
      expect(() => minorUnitsFromNumeric('1.234'), throwsFormatException);
    });

    test('rejects invalid input', () {
      expect(() => minorUnitsFromNumeric(''), throwsFormatException);
      expect(() => minorUnitsFromNumeric('1.2.3'), throwsFormatException);
      expect(() => minorUnitsFromNumeric('abc'), throwsFormatException);
    });
  });

  group('MigrationMapper', () {
    test('maps source rows to local minor-unit/microsecond schema', () {
      const mapper = MigrationMapper();
      final shop = mapper.mapShop(
        ShopSource(
          id: 'shop-1',
          shopName: 'Bazaar Store',
          countryCode: '92',
          currencySymbol: 'Rs.',
          whatsappTemplate: 'hi {name}',
          updatedAt: DateTime.utc(2024, 1, 2, 3, 4, 5),
        ),
      );
      expect(shop['id'], 'shop-1');
      expect(shop['updated_at_utc_micros'], DateTime.utc(2024, 1, 2, 3, 4, 5).microsecondsSinceEpoch);

      final customer = mapper.mapCustomer(
        CustomerSource(
          id: 'c-1',
          shopId: 'shop-1',
          name: 'Ali',
          phone: '03001234567',
          photoUrl: 'https://example.test/photo.jpg',
          balance: '-120.50',
          createdAt: DateTime.utc(2024, 1, 1),
          updatedAt: DateTime.utc(2024, 1, 2),
        ),
      );
      expect(customer['balance_minor'], -12050);
      expect(customer['created_at_utc_micros'], DateTime.utc(2024, 1, 1).microsecondsSinceEpoch);

      final entry = mapper.mapEntry(
        EntrySource(
          id: 'e-1',
          shopId: 'shop-1',
          customerId: 'c-1',
          type: 'due',
          amount: '1500.00',
          note: 'groceries',
          receiptUrl: null,
          createdAt: DateTime.utc(2024, 2, 1),
          createdBy: null,
        ),
      );
      expect(entry['amount_minor'], 150000);
      expect(entry['type'], 'due');
    });
  });

  group('MigrationPackageCodec', () {
    test('round-trips a package and verifies integrity', () async {
      final temp = await Directory.systemTemp.createTemp('khata_pkg_');
      addTearDown(() => temp.delete(recursive: true));
      final package = _samplePackage();
      await const MigrationPackageCodec().write(
        temp,
        [package],
        sourceDescription: 'test',
      );

      final read = await const MigrationPackageCodec().read(temp);
      expect(read.keys, ['shop-1']);
      expect(read['shop-1']!.customers.length, 1);
      expect(read['shop-1']!.entries.length, 2);
      expect(read['shop-1']!.attachments.length, 2);

      // Tamper with a data file and confirm verification fails.
      final dataFile = File('${temp.path}${Platform.pathSeparator}shop-1.json');
      final tampered = (await dataFile.readAsString()).replaceFirst(
        'Ali',
        'Bob',
      );
      await dataFile.writeAsString(tampered);
      expect(
        () => const MigrationPackageCodec().verifyIntegrity(temp),
        throwsA(isA<FileSystemException>()),
      );
    });
  });

  group('MigrationImporter + MigrationReconciler', () {
    test('imports cleanly and reconciles without discrepancies', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      final package = _samplePackage();
      final result = MigrationImporter(target: target).import(package);
      expect(result.hasErrors, isFalse);
      expect(result.plan.insertedCustomers, ['c-1']);
      expect(result.plan.insertedEntries, hasLength(2));

      final report = const MigrationReconciler().reconcile(package, target);
      expect(report.isClean, isTrue, reason: report.summarize());
      expect(report.destinationCustomerCount, 1);
      expect(report.destinationEntryCount, 2);
      // balance -120.50 -> -12050; due 1500.00 -> 150000; paid 20.50 -> 2050.
      expect(report.destinationBalanceTotal, -12050);
      expect(report.destinationDueTotal, 150000);
      expect(report.destinationPaidTotal, 2050);
    });

    test('re-import is idempotent (upsert, no duplicate rows)', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      final package = _samplePackage();
      MigrationImporter(target: target).import(package);
      MigrationImporter(target: target).import(package);

      final report = const MigrationReconciler().reconcile(package, target);
      expect(report.destinationCustomerCount, 1);
      expect(report.destinationEntryCount, 2);
      expect(report.isClean, isTrue, reason: report.summarize());
    });

    test('resume skips entities already marked complete', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      final package = _samplePackage();
      // Simulate a prior completed customers phase.
      target.markProgress('shop-1', 'settings', isComplete: true);
      target.markProgress('shop-1', 'customers', isComplete: true);
      target.markProgress('shop-1', 'entries', isComplete: true);

      final result = MigrationImporter(target: target).import(package);
      expect(result.plan.skippedCustomers, ['c-1']);
      expect(result.plan.skippedEntries, hasLength(2));
      expect(result.hasErrors, isFalse);
    });

    test('importer rejects orphaned entries and reconciler flags duplicates', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      // Duplicate customer id + an entry referencing a missing customer.
      final package = ShopMigrationPackage(
        shop: _shop,
        customers: [
          _customer,
          _customer,
        ],
        entries: [
          _due,
          EntrySource(
            id: 'e-orphan',
            shopId: 'shop-1',
            customerId: 'missing',
            type: 'paid',
            amount: '5.00',
            note: null,
            receiptUrl: null,
            createdAt: DateTime.utc(2024, 2, 2),
            createdBy: null,
          ),
        ],
        attachments: const {},
      );
      final result = MigrationImporter(target: target).import(package);
      // The orphaned entry violates the foreign key and is recorded as an
      // error rather than silently inserted.
      expect(result.hasErrors, isTrue);
      expect(
        result.plan.errors.join('\n'),
        contains('e-orphan'),
      );

      final report = const MigrationReconciler().reconcile(package, target);
      expect(report.duplicateCustomerIds, ['c-1']);
      expect(report.isClean, isFalse);
    });

    test('reconciler detects dangling entries when FK is bypassed', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      // Import only the customer.
      MigrationImporter(target: target).import(
        ShopMigrationPackage(
          shop: _shop,
          customers: [_customer],
          entries: const [],
          attachments: const {},
        ),
      );

      // Bypass FK enforcement to plant a dangling entry.
      target.execute('PRAGMA foreign_keys = OFF');
      target.execute(
        'INSERT INTO entries (id, shop_id, customer_id, type, amount_minor, '
        'created_at_utc_micros) VALUES (?, ?, ?, ?, ?, ?)',
        [
          'e-orphan',
          'shop-1',
          'missing',
          'paid',
          500,
          DateTime.utc(2024, 2, 2).microsecondsSinceEpoch,
        ],
      );
      target.execute('PRAGMA foreign_keys = ON');

      final report = const MigrationReconciler().reconcile(
        _samplePackage(),
        target,
      );
      expect(report.orphanedEntryIds, contains('e-orphan'));
      expect(report.referentialIntegrityOk, isFalse);
    });

    test('reconciler flags missing attachment references', () {
      final target = MigrationTargetDatabase.inMemory();
      target.createSchema();
      addTearDown(target.dispose);

      final package = ShopMigrationPackage(
        shop: _shop,
        customers: [
          CustomerSource(
            id: 'c-1',
            shopId: 'shop-1',
            name: 'Ali',
            phone: '03001234567',
            photoUrl: 'https://example.test/missing.jpg',
            balance: '0',
            createdAt: DateTime.utc(2024, 1, 1),
            updatedAt: DateTime.utc(2024, 1, 1),
          ),
        ],
        entries: const [],
        attachments: const {},
      );
      MigrationImporter(target: target).import(package);

      final report = const MigrationReconciler().reconcile(package, target);
      expect(report.missingAttachmentUrls, ['https://example.test/missing.jpg']);
      expect(report.isClean, isFalse);
    });
  });
}

final _shop = ShopSource(
  id: 'shop-1',
  shopName: 'Bazaar Store',
  countryCode: '92',
  currencySymbol: 'Rs.',
  whatsappTemplate: 'hi {name}',
  updatedAt: DateTime.utc(2024, 1, 2),
);

final _customer = CustomerSource(
  id: 'c-1',
  shopId: 'shop-1',
  name: 'Ali',
  phone: '03001234567',
  photoUrl: 'https://example.test/photo.jpg',
  balance: '-120.50',
  createdAt: DateTime.utc(2024, 1, 1),
  updatedAt: DateTime.utc(2024, 1, 2),
);

final _due = EntrySource(
  id: 'e-1',
  shopId: 'shop-1',
  customerId: 'c-1',
  type: 'due',
  amount: '1500.00',
  note: 'groceries',
  receiptUrl: 'https://example.test/receipt.jpg',
  createdAt: DateTime.utc(2024, 2, 1),
  createdBy: null,
);

final _paid = EntrySource(
  id: 'e-2',
  shopId: 'shop-1',
  customerId: 'c-1',
  type: 'paid',
  amount: '20.50',
  note: 'partial',
  receiptUrl: null,
  createdAt: DateTime.utc(2024, 2, 2),
  createdBy: 'ahmadafridi979',
);

ShopMigrationPackage _samplePackage() => ShopMigrationPackage(
  shop: _shop,
  customers: [_customer],
  entries: [_due, _paid],
  attachments: {
    'https://example.test/photo.jpg': AttachmentSource(
      key: 'https://example.test/photo.jpg',
      sha256:
          '0000000000000000000000000000000000000000000000000000000000000000',
      bytes: utf8.encode('fake-photo'),
    ),
    'https://example.test/receipt.jpg': AttachmentSource(
      key: 'https://example.test/receipt.jpg',
      sha256:
          '0000000000000000000000000000000000000000000000000000000000000000',
      bytes: utf8.encode('fake-receipt'),
    ),
  },
);
