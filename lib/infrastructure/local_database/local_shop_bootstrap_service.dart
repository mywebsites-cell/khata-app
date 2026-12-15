import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';
import '../../features/account/domain/account_repository.dart';
import '../../features/account/domain/shop_bootstrap_service.dart';
import '../../features/customers/domain/customer.dart';
import '../../features/transactions/domain/due_entry.dart';
import 'khata_database.dart';
import 'local_attachment_store.dart';
import 'local_event_baseline_service.dart';

class LocalShopBootstrapService implements ShopBootstrapService {
  LocalShopBootstrapService({
    required KhataDatabase database,
    required AccountRepository accountRepository,
    required ShopBootstrapRemoteDataSource remoteDataSource,
    required LocalAttachmentStore attachmentStore,
    required LocalEventBaselineService baselineService,
    this.pageSize = 200,
  }) : _database = database,
       _accountRepository = accountRepository,
       _remoteDataSource = remoteDataSource,
       _attachmentStore = attachmentStore,
       _baselineService = baselineService {
    if (pageSize <= 0) {
      throw ArgumentError.value(pageSize, 'pageSize', 'Must be positive.');
    }
  }

  static const _progressEntities = {
    'settings',
    'customers',
    'entries',
    'verified',
  };

  final KhataDatabase _database;
  final AccountRepository _accountRepository;
  final ShopBootstrapRemoteDataSource _remoteDataSource;
  final LocalAttachmentStore _attachmentStore;
  final LocalEventBaselineService _baselineService;
  final int pageSize;
  final Set<String> _completedShops = {};
  final Map<String, Future<ShopBootstrapResult>> _inFlight = {};

  @override
  Future<ShopBootstrapResult> bootstrap(String accountId) async {
    if (_completedShops.contains(accountId)) {
      return const ShopBootstrapResult.completed();
    }
    final active = _inFlight[accountId];
    if (active != null) return active;

    final operation = _bootstrap(accountId);
    _inFlight[accountId] = operation;
    try {
      final result = await operation;
      if (result.isComplete) _completedShops.add(accountId);
      return result;
    } finally {
      if (identical(_inFlight[accountId], operation)) {
        _inFlight.remove(accountId);
      }
    }
  }

  Future<ShopBootstrapResult> _bootstrap(String accountId) async {
    await _accountRepository.ensureAccountExists(accountId);
    try {
      if (await _isComplete(accountId)) {
        return const ShopBootstrapResult.completed();
      }
      await _importSettings(accountId);
      await _importCustomers(accountId);
      await _importEntries(accountId);
      await _verifyCustomerBalances(accountId);
      await _baselineService.establishRemoteImportBaseline(accountId);
      await _writeProgress(
        accountId,
        'verified',
        cursorId: null,
        isComplete: true,
      );
      return const ShopBootstrapResult.completed();
    } on AppException catch (error) {
      if (error.category == AppErrorCategory.network ||
          error.category == AppErrorCategory.storage) {
        return ShopBootstrapResult.incomplete(error.message);
      }
      rethrow;
    }
  }

  Future<bool> _isComplete(String accountId) async {
    final progress = await (_database.select(
      _database.bootstrapProgress,
    )..where((row) => row.shopId.equals(accountId))).get();
    final completed = progress
        .where((row) => row.isComplete)
        .map((row) => row.entity)
        .toSet();
    return completed.containsAll(_progressEntities);
  }

  Future<void> _importSettings(String accountId) async {
    final progress = await _readProgress(accountId, 'settings');
    if (progress?.isComplete == true) return;

    final remote = await _remoteDataSource.fetchSettings(accountId);
    await _database.transaction(() async {
      final local = await (_database.select(
        _database.shops,
      )..where((row) => row.id.equals(accountId))).getSingleOrNull();
      if (local == null) {
        throw const AppException(
          AppErrorCategory.database,
          'The local shop database is not initialized.',
        );
      }
      if (remote != null &&
          !local.hasLocalChanges &&
          toUtcMicros(remote.updatedAt) >= local.updatedAtUtcMicros) {
        await (_database.update(
          _database.shops,
        )..where((row) => row.id.equals(accountId))).write(
          ShopsCompanion(
            shopName: Value(remote.settings.shopName),
            countryCode: Value(remote.settings.countryCode),
            currencySymbol: Value(remote.settings.currencySymbol),
            whatsappTemplate: Value(remote.settings.whatsappTemplate),
            updatedAtUtcMicros: Value(toUtcMicros(remote.updatedAt)),
            hasLocalChanges: const Value(false),
          ),
        );
      }
      await _writeProgressInTransaction(
        accountId,
        'settings',
        cursorId: null,
        isComplete: true,
      );
    });
  }

  Future<void> _importCustomers(String accountId) async {
    var progress = await _readProgress(accountId, 'customers');
    if (progress?.isComplete == true) return;
    var cursorId = progress?.cursorId;

    while (true) {
      final page = await _remoteDataSource.fetchCustomersPage(
        accountId: accountId,
        afterId: cursorId,
        pageSize: pageSize,
      );
      _validatePageIds(page.map((customer) => customer.id), cursorId: cursorId);
      if (page.isEmpty) {
        await _writeProgress(
          accountId,
          'customers',
          cursorId: cursorId,
          isComplete: true,
        );
        return;
      }

      final photoPaths = <String, String?>{};
      final createdPaths = <String>[];
      try {
        for (final customer in page) {
          final existing = await _findCustomerRow(accountId, customer.id);
          if (existing != null && existing.hasLocalChanges) continue;

          final remoteUpdated = toUtcMicros(customer.updatedAt);
          final shouldImport =
              existing == null || remoteUpdated >= existing.updatedAtUtcMicros;
          if (!shouldImport) continue;

          if (customer.photoUrl == null) {
            photoPaths[customer.id] = null;
          } else if (existing?.photoUrl == customer.photoUrl &&
              existing?.photoPath != null) {
            photoPaths[customer.id] = existing!.photoPath;
          } else {
            final bytes = await _remoteDataSource.downloadAttachment(
              customer.photoUrl!,
            );
            final localPath = await _attachmentStore.saveImportedAttachment(
              bytes,
              stableKey:
                  'customer_${customer.id}_${toUtcMicros(customer.updatedAt)}',
            );
            photoPaths[customer.id] = localPath;
            createdPaths.add(localPath);
          }
        }

        final nextCursor = page.last.id;
        await _database.transaction(() async {
          for (final customer in page) {
            await _importCustomerInTransaction(
              accountId,
              customer,
              photoPath: photoPaths[customer.id],
            );
          }
          await _writeProgressInTransaction(
            accountId,
            'customers',
            cursorId: nextCursor,
            isComplete: false,
          );
        });
        cursorId = nextCursor;
      } catch (_) {
        await _deleteCreatedAttachments(createdPaths);
        rethrow;
      }
    }
  }

  Future<void> _importCustomerInTransaction(
    String accountId,
    Customer customer, {
    required String? photoPath,
  }) async {
    final existing = await (_database.select(
      _database.customers,
    )..where((row) => row.id.equals(customer.id))).getSingleOrNull();
    if (existing != null && existing.shopId != accountId) {
      throw const AppException(
        AppErrorCategory.authorization,
        'A customer identifier is already assigned to another shop.',
      );
    }
    if (existing?.hasLocalChanges == true) return;

    final updatedAt = toUtcMicros(customer.updatedAt);
    if (existing != null && updatedAt < existing.updatedAtUtcMicros) return;

    final photoUrl = customer.photoUrl;
    if (existing == null) {
      await _database
          .into(_database.customers)
          .insert(
            CustomersCompanion.insert(
              id: customer.id,
              shopId: accountId,
              name: customer.name,
              phone: Value(customer.phone),
              photoUrl: Value(photoUrl),
              photoPath: Value(photoPath),
              balanceMinor: Value(customer.balance.minorUnits),
              createdAtUtcMicros: toUtcMicros(customer.createdAt),
              updatedAtUtcMicros: updatedAt,
            ),
          );
    } else {
      await (_database.update(
        _database.customers,
      )..where((row) => row.id.equals(customer.id))).write(
        CustomersCompanion(
          name: Value(customer.name),
          phone: Value(customer.phone),
          photoUrl: Value(photoUrl),
          photoPath: Value(photoPath ?? existing.photoPath),
          balanceMinor: Value(customer.balance.minorUnits),
          updatedAtUtcMicros: Value(updatedAt),
          revision: Value(existing.revision + 1),
          hasLocalChanges: const Value(false),
        ),
      );
    }
  }

  Future<void> _importEntries(String accountId) async {
    final initialProgress = await _readProgress(accountId, 'entries');
    if (initialProgress?.isComplete == true) return;
    var cursorId = initialProgress?.cursorId;

    while (true) {
      final page = await _remoteDataSource.fetchEntriesPage(
        accountId: accountId,
        afterId: cursorId,
        pageSize: pageSize,
      );
      _validatePageIds(
        page.map((record) => record.entry.id),
        cursorId: cursorId,
      );
      if (page.isEmpty) {
        await _writeProgress(
          accountId,
          'entries',
          cursorId: cursorId,
          isComplete: true,
        );
        return;
      }

      final receiptPaths = <String, String?>{};
      final createdPaths = <String>[];
      try {
        for (final record in page) {
          final existing = await (_database.select(
            _database.entries,
          )..where((row) => row.id.equals(record.entry.id))).getSingleOrNull();
          if (existing != null && existing.shopId != accountId) {
            throw const AppException(
              AppErrorCategory.authorization,
              'A transaction identifier is already assigned to another shop.',
            );
          }
          if (existing?.hasLocalChanges == true) continue;
          if (existing != null) continue;

          final remoteUrl = record.entry.receiptUrl;
          if (remoteUrl == null) {
            receiptPaths[record.entry.id] = null;
            continue;
          }
          final bytes = await _remoteDataSource.downloadAttachment(remoteUrl);
          final localPath = await _attachmentStore.saveImportedAttachment(
            bytes,
            stableKey: 'entry_${record.entry.id}',
          );
          receiptPaths[record.entry.id] = localPath;
          createdPaths.add(localPath);
        }

        final nextCursor = page.last.entry.id;
        await _database.transaction(() async {
          for (final record in page) {
            await _importEntryInTransaction(
              accountId,
              record,
              receiptPath: receiptPaths[record.entry.id],
            );
          }
          await _writeProgressInTransaction(
            accountId,
            'entries',
            cursorId: nextCursor,
            isComplete: false,
          );
        });
        cursorId = nextCursor;
      } catch (_) {
        await _deleteCreatedAttachments(createdPaths);
        rethrow;
      }
    }
  }

  Future<void> _importEntryInTransaction(
    String accountId,
    BootstrapEntry record, {
    required String? receiptPath,
  }) async {
    final existing = await (_database.select(
      _database.entries,
    )..where((row) => row.id.equals(record.entry.id))).getSingleOrNull();
    if (existing != null && existing.shopId != accountId) {
      throw const AppException(
        AppErrorCategory.authorization,
        'A transaction identifier is already assigned to another shop.',
      );
    }
    if (existing != null) return;

    await _database
        .into(_database.entries)
        .insert(
          EntriesCompanion.insert(
            id: record.entry.id,
            shopId: accountId,
            customerId: record.customerId,
            type: record.entry.type.name,
            amountMinor: record.entry.amount.minorUnits,
            note: Value(record.entry.note),
            receiptUrl: Value(record.entry.receiptUrl),
            receiptPath: Value(receiptPath),
            createdAtUtcMicros: toUtcMicros(record.entry.createdAt),
            createdBy: Value(record.entry.createdBy),
          ),
        );
  }

  Future<void> _verifyCustomerBalances(String accountId) async {
    final customers =
        await (_database.select(_database.customers)..where(
              (row) =>
                  row.shopId.equals(accountId) &
                  row.deletedAtUtcMicros.isNull() &
                  row.hasLocalChanges.equals(false),
            ))
            .get();
    for (final customer in customers) {
      final entries =
          await (_database.select(_database.entries)..where(
                (row) =>
                    row.shopId.equals(accountId) &
                    row.customerId.equals(customer.id) &
                    row.deletedAtUtcMicros.isNull() &
                    row.hasLocalChanges.equals(false),
              ))
              .get();
      var calculatedBalance = 0;
      for (final entry in entries) {
        calculatedBalance += entry.type == EntryType.due.name
            ? entry.amountMinor
            : -entry.amountMinor;
      }
      if (calculatedBalance != customer.balanceMinor) {
        throw const AppException(
          AppErrorCategory.businessRule,
          'The imported customer balance does not match its transaction history. '
          'Import is paused to protect financial data.',
        );
      }
    }
  }

  Future<LocalCustomer?> _findCustomerRow(String accountId, String id) async {
    final row = await (_database.select(
      _database.customers,
    )..where((customer) => customer.id.equals(id))).getSingleOrNull();
    if (row != null && row.shopId != accountId) {
      throw const AppException(
        AppErrorCategory.authorization,
        'A customer identifier is already assigned to another shop.',
      );
    }
    return row;
  }

  Future<BootstrapProgressData?> _readProgress(
    String accountId,
    String entity,
  ) {
    return (_database.select(_database.bootstrapProgress)..where(
          (row) => row.shopId.equals(accountId) & row.entity.equals(entity),
        ))
        .getSingleOrNull();
  }

  Future<void> _writeProgress(
    String accountId,
    String entity, {
    required String? cursorId,
    required bool isComplete,
  }) {
    return _database.transaction(
      () => _writeProgressInTransaction(
        accountId,
        entity,
        cursorId: cursorId,
        isComplete: isComplete,
      ),
    );
  }

  Future<void> _writeProgressInTransaction(
    String accountId,
    String entity, {
    required String? cursorId,
    required bool isComplete,
  }) async {
    await _database
        .into(_database.bootstrapProgress)
        .insertOnConflictUpdate(
          BootstrapProgressCompanion.insert(
            shopId: accountId,
            entity: entity,
            cursorId: Value(cursorId),
            isComplete: Value(isComplete),
            updatedAtUtcMicros: DateTime.now().toUtc().microsecondsSinceEpoch,
          ),
        );
  }

  void _validatePageIds(Iterable<String> ids, {required String? cursorId}) {
    var previous = cursorId;
    var count = 0;
    for (final id in ids) {
      if (previous != null && id.compareTo(previous) <= 0) {
        throw const AppException(
          AppErrorCategory.database,
          'The remote import returned records out of order. Import is paused.',
        );
      }
      previous = id;
      count++;
    }
    if (count > pageSize) {
      throw const AppException(
        AppErrorCategory.database,
        'The remote import returned an invalid page. Import is paused.',
      );
    }
  }

  Future<void> _deleteCreatedAttachments(List<String> paths) async {
    for (final localPath in paths) {
      try {
        await _attachmentStore.deleteAttachment(localPath);
      } catch (error, stackTrace) {
        AppLogger.error(
          operation: 'bootstrap.cleanup_attachment',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
