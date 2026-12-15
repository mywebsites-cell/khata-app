import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/money.dart';
import '../../features/account/domain/account_repository.dart';
import '../../features/attachments/domain/attachment_payload.dart';
import '../../features/customers/domain/customer.dart';
import '../../features/customers/domain/customer_repository.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'khata_database.dart';
import 'local_attachment_repository.dart';
import 'local_database_error_mapper.dart';
import 'event_mutation_capture.dart';

class LocalCustomerRepository implements CustomerRepository {
  LocalCustomerRepository({
    required KhataDatabase database,
    required AccountRepository accountRepository,
    required LocalAttachmentRepository attachmentRepository,
    required EventMutationCapture eventCapture,
  }) : _database = database,
       _accountRepository = accountRepository,
       _attachmentRepository = attachmentRepository,
       _eventCapture = eventCapture;

  static const _uuid = Uuid();

  final KhataDatabase _database;
  final AccountRepository _accountRepository;
  final LocalAttachmentRepository _attachmentRepository;
  final EventMutationCapture _eventCapture;

  @override
  Stream<List<Customer>> watchCustomers(String accountId) {
    final customers =
        (_database.select(_database.customers)
              ..where(
                (customer) =>
                    customer.shopId.equals(accountId) &
                    customer.deletedAtUtcMicros.isNull(),
              )
              ..orderBy([
                (customer) => OrderingTerm(
                  expression: customer.updatedAtUtcMicros,
                  mode: OrderingMode.desc,
                ),
              ]))
            .watch()
            .map((rows) => rows.map(_toDomain).toList());
    return LocalDatabaseErrorMapper.protectStream<List<Customer>>(
      operation: 'local_customers.watch',
      fallbackMessage: 'Unable to load saved customers.',
      stream: customers,
    );
  }

  @override
  Stream<Customer?> watchCustomer(String accountId, String customerId) {
    final customer =
        (_database.select(_database.customers)..where(
              (row) =>
                  row.shopId.equals(accountId) &
                  row.id.equals(customerId) &
                  row.deletedAtUtcMicros.isNull(),
            ))
            .watchSingleOrNull()
            .map((row) => row == null ? null : _toDomain(row));
    return LocalDatabaseErrorMapper.protectStream<Customer?>(
      operation: 'local_customers.watch_one',
      fallbackMessage: 'Unable to load this saved customer.',
      stream: customer,
    );
  }

  @override
  Future<String> saveCustomer({
    required String accountId,
    String? customerId,
    required String name,
    required String phone,
    AttachmentPayload? photo,
    String? existingPhotoUrl,
  }) {
    return LocalDatabaseErrorMapper.protect<String>(
      operation: 'local_customers.save',
      fallbackMessage: 'Unable to save the customer on this device.',
      action: () async {
        final normalizedName = name.trim();
        final normalizedPhone = phone.trim();
        if (normalizedName.isEmpty) {
          throw const AppException(
            AppErrorCategory.validation,
            'Customer name is required.',
          );
        }
        await _accountRepository.ensureAccountExists(accountId);

        final id = customerId ?? _uuid.v4();
        String? createdPhotoPath;
        try {
          if (photo != null) {
            createdPhotoPath = await _attachmentRepository.uploadCustomerPhoto(
              accountId: accountId,
              customerId: id,
              payload: photo,
            );
          }
          final now = DateTime.now().toUtc().microsecondsSinceEpoch;
          var wasCreated = false;
          await _eventCapture.capture<String>(
            shopId: accountId,
            mutation: () async {
              final existing =
                  await (_database.select(_database.customers)..where(
                        (row) =>
                            row.id.equals(id) & row.shopId.equals(accountId),
                      ))
                      .getSingleOrNull();
              if (customerId != null &&
                  (existing == null || existing.deletedAtUtcMicros != null)) {
                throw const AppException(
                  AppErrorCategory.businessRule,
                  'This customer is no longer available on this device.',
                );
              }

              final localPhotoPath = createdPhotoPath ?? existing?.photoPath;
              final remotePhotoUrl = photo != null
                  ? null
                  : existing?.photoUrl ?? existingPhotoUrl;
              if (existing == null) {
                wasCreated = true;
                await _database
                    .into(_database.customers)
                    .insert(
                      CustomersCompanion.insert(
                        id: id,
                        shopId: accountId,
                        name: normalizedName,
                        phone: Value(normalizedPhone),
                        photoUrl: Value(remotePhotoUrl),
                        photoPath: Value(localPhotoPath),
                        createdAtUtcMicros: now,
                        updatedAtUtcMicros: now,
                        hasLocalChanges: const Value(true),
                      ),
                    );
              } else {
                await (_database.update(_database.customers)..where(
                      (row) => row.id.equals(id) & row.shopId.equals(accountId),
                    ))
                    .write(
                      CustomersCompanion(
                        name: Value(normalizedName),
                        phone: Value(normalizedPhone),
                        photoUrl: Value(remotePhotoUrl),
                        photoPath: Value(localPhotoPath),
                        updatedAtUtcMicros: Value(now),
                        revision: Value(existing.revision + 1),
                        hasLocalChanges: const Value(true),
                      ),
                    );
              }
              return id;
            },
            eventFor: (_) => SyncEventDraft(
              entityType: SyncEntityType.customer,
              entityId: id,
              eventType: wasCreated
                  ? SyncEventType.customerCreated
                  : SyncEventType.customerUpdated,
              createdAt: DateTime.fromMicrosecondsSinceEpoch(now, isUtc: true),
              payload: {'name': normalizedName, 'phone': normalizedPhone},
              attachment: photo == null
                  ? null
                  : EventAttachmentDraft(
                      localPath: createdPhotoPath!,
                      bytes: photo.bytes,
                      contentType: photo.contentType,
                    ),
            ),
          );
          return id;
        } catch (_) {
          if (createdPhotoPath != null) {
            await _attachmentRepository.deleteAttachment(createdPhotoPath);
          }
          rethrow;
        }
      },
    );
  }

  Customer _toDomain(LocalCustomer row) {
    return Customer(
      id: row.id,
      name: row.name,
      phone: row.phone,
      photoUrl: row.photoUrl,
      photoPath: row.photoPath,
      balance: Money.fromMinorUnits(row.balanceMinor),
      createdAt: fromUtcMicros(row.createdAtUtcMicros),
      updatedAt: fromUtcMicros(row.updatedAtUtcMicros),
    );
  }
}
