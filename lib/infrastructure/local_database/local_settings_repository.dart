import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../features/account/domain/account_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/domain/shop_settings.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'event_mutation_capture.dart';
import 'khata_database.dart';
import 'local_database_error_mapper.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository({
    required KhataDatabase database,
    required AccountRepository accountRepository,
    required EventMutationCapture eventCapture,
  }) : _database = database,
       _accountRepository = accountRepository,
       _eventCapture = eventCapture;

  final KhataDatabase _database;
  final AccountRepository _accountRepository;
  final EventMutationCapture _eventCapture;

  @override
  Stream<ShopSettings> watchSettings(String accountId) {
    final settings =
        (_database.select(
          _database.shops,
        )..where((shop) => shop.id.equals(accountId))).watchSingleOrNull().map(
          (row) => row == null
              ? const ShopSettings()
              : ShopSettings(
                  shopName: row.shopName,
                  countryCode: row.countryCode,
                  currencySymbol: row.currencySymbol,
                  whatsappTemplate: row.whatsappTemplate,
                ),
        );
    return LocalDatabaseErrorMapper.protectStream<ShopSettings>(
      operation: 'local_settings.watch',
      fallbackMessage: 'Unable to load saved shop settings.',
      stream: settings,
    );
  }

  @override
  Future<void> updateSettings(String accountId, ShopSettings settings) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'local_settings.update',
      fallbackMessage: 'Unable to save shop settings on this device.',
      action: () async {
        await _accountRepository.ensureAccountExists(accountId);
        final updatedAtUtcMicros = DateTime.now()
            .toUtc()
            .microsecondsSinceEpoch;
        await _eventCapture.capture<bool>(
          shopId: accountId,
          mutation: () async {
            final existing = await (_database.select(
              _database.shops,
            )..where((shop) => shop.id.equals(accountId))).getSingleOrNull();
            if (existing == null) {
              throw const AppException(
                AppErrorCategory.database,
                'Unable to save shop settings on this device.',
              );
            }
            await (_database.update(
              _database.shops,
            )..where((shop) => shop.id.equals(accountId))).write(
              ShopsCompanion(
                shopName: Value(settings.shopName),
                countryCode: Value(settings.countryCode),
                currencySymbol: Value(settings.currencySymbol),
                whatsappTemplate: Value(settings.whatsappTemplate),
                updatedAtUtcMicros: Value(updatedAtUtcMicros),
                revision: Value(existing.revision + 1),
                hasLocalChanges: const Value(true),
              ),
            );
            return true;
          },
          eventFor: (_) => SyncEventDraft(
            entityType: SyncEntityType.shop,
            entityId: accountId,
            eventType: SyncEventType.shopSettingsUpdated,
            createdAt: DateTime.fromMicrosecondsSinceEpoch(
              updatedAtUtcMicros,
              isUtc: true,
            ),
            payload: {
              'shop_name': settings.shopName,
              'country_code': settings.countryCode,
              'currency_symbol': settings.currencySymbol,
              'whatsapp_template': settings.whatsappTemplate,
            },
          ),
        );
      },
    );
  }
}
