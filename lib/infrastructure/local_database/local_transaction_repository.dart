import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/money.dart';
import '../../features/attachments/domain/attachment_payload.dart';
import '../../features/transactions/domain/due_entry.dart';
import '../../features/transactions/domain/transaction_repository.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'khata_database.dart';
import 'local_attachment_repository.dart';
import 'local_database_error_mapper.dart';
import 'event_mutation_capture.dart';

class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository({
    required KhataDatabase database,
    required LocalAttachmentRepository attachmentRepository,
    required EventMutationCapture eventCapture,
  }) : _database = database,
       _attachmentRepository = attachmentRepository,
       _eventCapture = eventCapture;

  static const _uuid = Uuid();

  final KhataDatabase _database;
  final LocalAttachmentRepository _attachmentRepository;
  final EventMutationCapture _eventCapture;

  @override
  Stream<List<DueEntry>> watchEntries(String accountId, String customerId) {
    final entries =
        (_database.select(_database.entries)
              ..where(
                (entry) =>
                    entry.shopId.equals(accountId) &
                    entry.customerId.equals(customerId) &
                    entry.deletedAtUtcMicros.isNull(),
              )
              ..orderBy([
                (entry) => OrderingTerm(
                  expression: entry.createdAtUtcMicros,
                  mode: OrderingMode.desc,
                ),
              ]))
            .watch()
            .map((rows) => rows.map(_toDomain).toList());
    return LocalDatabaseErrorMapper.protectStream<List<DueEntry>>(
      operation: 'local_transactions.watch',
      fallbackMessage: 'Unable to load saved transaction history.',
      stream: entries,
    );
  }

  @override
  Future<void> recordEntry({
    required String accountId,
    required String customerId,
    required EntryType type,
    required Money amount,
    String? note,
    AttachmentPayload? receipt,
    String? createdBy,
  }) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'local_transactions.record',
      fallbackMessage: 'Unable to save the record on this device.',
      action: () async {
        if (!amount.isPositive || amount.minorUnits > maxMoneyMinorUnits) {
          throw const AppException(
            AppErrorCategory.validation,
            'Enter a valid amount greater than zero.',
          );
        }

        final entryId = _uuid.v4();
        String? receiptPath;
        try {
          if (receipt != null) {
            receiptPath = await _attachmentRepository.uploadReceipt(
              accountId: accountId,
              customerId: customerId,
              entryId: entryId,
              payload: receipt,
            );
          }
          final now = DateTime.now().toUtc().microsecondsSinceEpoch;
          await _eventCapture.capture<bool>(
            shopId: accountId,
            mutation: () async {
              final customer =
                  await (_database.select(_database.customers)..where(
                        (row) =>
                            row.id.equals(customerId) &
                            row.shopId.equals(accountId) &
                            row.deletedAtUtcMicros.isNull(),
                      ))
                      .getSingleOrNull();
              if (customer == null) {
                throw const AppException(
                  AppErrorCategory.businessRule,
                  'This customer is no longer available on this device.',
                );
              }

              final delta = type == EntryType.due
                  ? amount.minorUnits
                  : -amount.minorUnits;
              final updatedBalance = customer.balanceMinor + delta;
              if (updatedBalance.abs() > maxMoneyMinorUnits) {
                throw const AppException(
                  AppErrorCategory.validation,
                  'This record would exceed the supported balance range.',
                );
              }

              await _database
                  .into(_database.entries)
                  .insert(
                    EntriesCompanion.insert(
                      id: entryId,
                      shopId: accountId,
                      customerId: customerId,
                      type: type.name,
                      amountMinor: amount.minorUnits,
                      note: Value(
                        note?.trim().isNotEmpty == true ? note!.trim() : null,
                      ),
                      receiptPath: Value(receiptPath),
                      createdAtUtcMicros: now,
                      createdBy: Value(createdBy),
                      hasLocalChanges: const Value(true),
                    ),
                  );
              await (_database.update(_database.customers)..where(
                    (row) =>
                        row.id.equals(customerId) &
                        row.shopId.equals(accountId),
                  ))
                  .write(
                    CustomersCompanion(
                      balanceMinor: Value(updatedBalance),
                      updatedAtUtcMicros: Value(now),
                      revision: Value(customer.revision + 1),
                      hasLocalChanges: const Value(true),
                    ),
                  );
              return true;
            },
            eventFor: (_) => SyncEventDraft(
              entityType: SyncEntityType.entry,
              entityId: entryId,
              eventType: SyncEventType.entryRecorded,
              createdAt: DateTime.fromMicrosecondsSinceEpoch(now, isUtc: true),
              payload: {
                'customer_id': customerId,
                'type': type.name,
                'amount_minor': amount.minorUnits,
                'note': note?.trim().isNotEmpty == true ? note!.trim() : null,
              },
              attachment: receipt == null
                  ? null
                  : EventAttachmentDraft(
                      localPath: receiptPath!,
                      bytes: receipt.bytes,
                      contentType: receipt.contentType,
                    ),
            ),
          );
        } catch (_) {
          if (receiptPath != null) {
            await _attachmentRepository.deleteAttachment(receiptPath);
          }
          rethrow;
        }
      },
    );
  }

  @override
  Future<void> deleteEntry({
    required String accountId,
    required DueEntry entry,
  }) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'local_transactions.delete',
      fallbackMessage: 'Unable to remove the record on this device.',
      action: () async {
        late int deletedAtUtcMicros;
        await _eventCapture.capture<Entry>(
          shopId: accountId,
          mutation: () async {
            final storedEntry =
                await (_database.select(_database.entries)..where(
                      (row) =>
                          row.id.equals(entry.id) &
                          row.shopId.equals(accountId) &
                          row.deletedAtUtcMicros.isNull(),
                    ))
                    .getSingleOrNull();
            if (storedEntry == null) {
              throw const AppException(
                AppErrorCategory.businessRule,
                'This record is no longer available on this device.',
              );
            }

            final customer =
                await (_database.select(_database.customers)..where(
                      (row) =>
                          row.id.equals(storedEntry.customerId) &
                          row.shopId.equals(accountId) &
                          row.deletedAtUtcMicros.isNull(),
                    ))
                    .getSingleOrNull();
            if (customer == null) {
              throw const AppException(
                AppErrorCategory.businessRule,
                'This customer is no longer available on this device.',
              );
            }

            final amount = storedEntry.type == EntryType.paid.name
                ? storedEntry.amountMinor
                : -storedEntry.amountMinor;
            final updatedBalance = customer.balanceMinor + amount;
            if (updatedBalance.abs() > maxMoneyMinorUnits) {
              throw const AppException(
                AppErrorCategory.database,
                'The record cannot be removed because the balance is invalid.',
              );
            }

            final now = DateTime.now().toUtc().microsecondsSinceEpoch;
            deletedAtUtcMicros = now;
            await (_database.update(
              _database.entries,
            )..where((row) => row.id.equals(storedEntry.id))).write(
              EntriesCompanion(
                deletedAtUtcMicros: Value(now),
                revision: Value(storedEntry.revision + 1),
                hasLocalChanges: const Value(true),
              ),
            );
            await (_database.update(_database.customers)..where(
                  (row) =>
                      row.id.equals(storedEntry.customerId) &
                      row.shopId.equals(accountId),
                ))
                .write(
                  CustomersCompanion(
                    balanceMinor: Value(updatedBalance),
                    updatedAtUtcMicros: Value(now),
                    revision: Value(customer.revision + 1),
                    hasLocalChanges: const Value(true),
                  ),
                );
            return storedEntry;
          },
          eventFor: (storedEntry) => SyncEventDraft(
            entityType: SyncEntityType.entry,
            entityId: storedEntry.id,
            eventType: SyncEventType.entryVoided,
            createdAt: DateTime.fromMicrosecondsSinceEpoch(
              deletedAtUtcMicros,
              isUtc: true,
            ),
            payload: {'entry_id': storedEntry.id},
          ),
        );
      },
    );
  }

  DueEntry _toDomain(Entry row) {
    return DueEntry(
      id: row.id,
      type: EntryType.fromString(row.type),
      amount: Money.fromMinorUnits(row.amountMinor),
      note: row.note,
      receiptUrl: row.receiptUrl,
      receiptPath: row.receiptPath,
      createdAt: fromUtcMicros(row.createdAtUtcMicros),
      createdBy: row.createdBy,
    );
  }
}
