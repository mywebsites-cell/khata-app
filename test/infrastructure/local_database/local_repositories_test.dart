import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/errors/app_exception.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/features/account/domain/shop_bootstrap_service.dart';
import 'package:khata_app/features/customers/domain/customer.dart';
import 'package:khata_app/features/settings/domain/shop_settings.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';
import 'package:khata_app/infrastructure/local_database/khata_database.dart';
import 'package:khata_app/infrastructure/local_database/local_account_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_attachment_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_customer_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_device_identity_repository.dart';
import 'package:khata_app/infrastructure/local_database/event_mutation_capture.dart';
import 'package:khata_app/infrastructure/local_database/local_event_baseline_service.dart';
import 'package:khata_app/infrastructure/local_database/local_settings_repository.dart';
import 'package:khata_app/infrastructure/local_database/local_shop_bootstrap_service.dart';
import 'package:khata_app/infrastructure/local_database/local_transaction_repository.dart';

void main() {
  test('local customer CRUD remains isolated by shop', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final accountRepository = LocalAccountRepository(database);
    final repository = LocalCustomerRepository(
      database: database,
      accountRepository: accountRepository,
      attachmentRepository: LocalAttachmentRepository(),
      eventCapture: _eventCapture(database),
    );

    final customerId = await repository.saveCustomer(
      accountId: 'shop-1',
      name: ' Ali Store ',
      phone: ' 03001234567 ',
    );
    await repository.saveCustomer(
      accountId: 'shop-1',
      customerId: customerId,
      name: 'Ali General Store',
      phone: '03001234567',
    );
    await repository.saveCustomer(
      accountId: 'shop-2',
      name: 'Other Shop',
      phone: '',
    );

    final shopOneCustomers = await repository.watchCustomers('shop-1').first;
    final shopTwoCustomers = await repository.watchCustomers('shop-2').first;
    expect(shopOneCustomers, hasLength(1));
    expect(shopOneCustomers.single.id, customerId);
    expect(shopOneCustomers.single.name, 'Ali General Store');
    expect(shopOneCustomers.single.phone, '03001234567');
    expect(shopTwoCustomers, hasLength(1));
    expect(shopTwoCustomers.single.id, isNot(customerId));
    final events = await database.select(database.syncEvents).get();
    expect(events.where((event) => event.shopId == 'shop-1'), hasLength(2));
    expect(events.where((event) => event.shopId == 'shop-2'), hasLength(1));
    expect(
      events.map((event) => event.eventType),
      unorderedEquals([
        'customer.created',
        'customer.updated',
        'customer.created',
      ]),
    );
  });

  test(
    'local settings can be updated and read without a remote source',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final accountRepository = LocalAccountRepository(database);
      final repository = LocalSettingsRepository(
        database: database,
        accountRepository: accountRepository,
        eventCapture: _eventCapture(database),
      );

      await repository.updateSettings(
        'shop-1',
        const ShopSettings(shopName: 'Local Shop', currencySymbol: 'PKR'),
      );

      final settings = await repository.watchSettings('shop-1').first;
      expect(settings.shopName, 'Local Shop');
      expect(settings.currencySymbol, 'PKR');
      final events = await database.select(database.syncEvents).get();
      expect(events, hasLength(1));
      expect(events.single.eventType, 'shop.settings_updated');
    },
  );
  test(
    'local transaction record and delete update balance atomically',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await _seedCustomer(database);
      final repository = LocalTransactionRepository(
        database: database,
        attachmentRepository: LocalAttachmentRepository(),
        eventCapture: _eventCapture(database),
      );

      await repository.recordEntry(
        accountId: 'shop-1',
        customerId: 'customer-1',
        type: EntryType.due,
        amount: Money.parse('12.50'),
      );
      expect(
        (await database.select(database.customers).getSingle()).balanceMinor,
        1250,
      );
      final storedEntry = await database.select(database.entries).getSingle();

      await repository.deleteEntry(
        accountId: 'shop-1',
        entry: DueEntry(
          id: storedEntry.id,
          type: EntryType.due,
          amount: Money.fromMinorUnits(storedEntry.amountMinor),
          createdAt: DateTime.now(),
        ),
      );

      expect(
        (await database.select(database.customers).getSingle()).balanceMinor,
        0,
      );
      expect(
        (await database.select(database.entries).getSingle())
            .deletedAtUtcMicros,
        isNotNull,
      );
      final events = await database.select(database.syncEvents).get();
      expect(events, hasLength(2));
      expect(
        events.map((event) => event.eventType),
        containsAll(['entry.recorded', 'entry.voided']),
      );
    },
  );

  test(
    'shop bootstrap resumes after a network failure without duplicates',
    () async {
      final database = KhataDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final accountRepository = LocalAccountRepository(database);
      final remote = _FakeBootstrapRemoteDataSource();
      final service = LocalShopBootstrapService(
        database: database,
        accountRepository: accountRepository,
        remoteDataSource: remote,
        attachmentStore: LocalAttachmentRepository(),
        baselineService: LocalEventBaselineService(database),
        pageSize: 1,
      );

      final firstAttempt = await service.bootstrap('shop-1');
      expect(firstAttempt.isComplete, isFalse);
      expect(await database.select(database.customers).get(), hasLength(2));
      expect(await database.select(database.entries).get(), isEmpty);

      final retry = await service.bootstrap('shop-1');
      expect(retry.isComplete, isTrue);
      expect(await database.select(database.customers).get(), hasLength(2));
      expect(await database.select(database.entries).get(), hasLength(1));
      expect(remote.customerPageCalls, 3);
      expect(
        (await database.select(database.shops).getSingle()).shopName,
        'Imported shop',
      );

      await service.bootstrap('shop-1');
      expect(remote.customerPageCalls, 3);
      expect(await database.select(database.entries).get(), hasLength(1));
    },
  );
}

EventMutationCapture _eventCapture(KhataDatabase database) {
  return EventMutationCapture(
    database: database,
    deviceIdentityRepository: LocalDeviceIdentityRepository(database),
  );
}

Future<void> _seedCustomer(
  KhataDatabase database, {
  String shopId = 'shop-1',
  String customerId = 'customer-1',
}) async {
  await database
      .into(database.shops)
      .insert(ShopsCompanion.insert(id: shopId, updatedAtUtcMicros: 1));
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

class _FakeBootstrapRemoteDataSource implements ShopBootstrapRemoteDataSource {
  final List<Customer> _customers = [
    Customer(
      id: 'customer-a',
      name: 'Ali Store',
      phone: '03001234567',
      balance: Money.fromMinorUnits(1250),
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    ),
    Customer(
      id: 'customer-b',
      name: 'Sara Store',
      phone: '03007654321',
      balance: Money.zero,
      createdAt: DateTime.utc(2026, 1, 2),
      updatedAt: DateTime.utc(2026, 1, 2),
    ),
  ];

  final List<BootstrapEntry> _entries = [
    BootstrapEntry(
      customerId: 'customer-a',
      entry: DueEntry(
        id: 'entry-a',
        type: EntryType.due,
        amount: Money.fromMinorUnits(1250),
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    ),
  ];

  int customerPageCalls = 0;
  bool _failEntryFetch = true;

  @override
  Future<ShopSettingsSnapshot?> fetchSettings(String accountId) async {
    return ShopSettingsSnapshot(
      settings: const ShopSettings(shopName: 'Imported shop'),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  @override
  Future<List<Customer>> fetchCustomersPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  }) async {
    customerPageCalls++;
    return _customers
        .where(
          (customer) => afterId == null || customer.id.compareTo(afterId) > 0,
        )
        .take(pageSize)
        .toList();
  }

  @override
  Future<List<BootstrapEntry>> fetchEntriesPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  }) async {
    if (_failEntryFetch) {
      _failEntryFetch = false;
      throw const AppException(
        AppErrorCategory.network,
        'Network unavailable.',
      );
    }
    return _entries
        .where(
          (entry) => afterId == null || entry.entry.id.compareTo(afterId) > 0,
        )
        .take(pageSize)
        .toList();
  }

  @override
  Future<Uint8List> downloadAttachment(String publicUrl) async {
    throw UnimplementedError('The fixture has no attachments.');
  }
}
