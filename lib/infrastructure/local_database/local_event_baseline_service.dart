import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'khata_database.dart';
import 'local_database_error_mapper.dart';

class LocalEventBaselineService {
  LocalEventBaselineService(this._database);

  static const _uuid = Uuid();

  final KhataDatabase _database;

  Future<void> establishRemoteImportBaseline(String shopId) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'event_baseline.establish',
      fallbackMessage: 'Unable to verify the local import baseline.',
      action: () => _database.transaction(() async {
        final existing = await (_database.select(
          _database.shopEventBaselines,
        )..where((row) => row.shopId.equals(shopId))).getSingleOrNull();
        if (existing != null) return;

        final shop = await (_database.select(
          _database.shops,
        )..where((row) => row.id.equals(shopId))).getSingle();
        final customers =
            await (_database.select(_database.customers)
                  ..where((row) => row.shopId.equals(shopId))
                  ..orderBy([(row) => OrderingTerm.asc(row.id)]))
                .get();
        final entries =
            await (_database.select(_database.entries)
                  ..where((row) => row.shopId.equals(shopId))
                  ..orderBy([(row) => OrderingTerm.asc(row.id)]))
                .get();
        final deviceSequences =
            await (_database.select(_database.deviceSequences)
                  ..where((row) => row.shopId.equals(shopId))
                  ..orderBy([(row) => OrderingTerm.asc(row.deviceId)]))
                .get();
        final sequenceVector = {
          for (final row in deviceSequences) row.deviceId: row.lastSequence,
        };
        final attachmentRows = await (_database.select(
          _database.syncEvents,
        )..where((row) => row.shopId.equals(shopId))).get();
        final eventIds = attachmentRows.map((row) => row.eventId).toList();
        final attachments = eventIds.isEmpty
            ? <EventAttachmentData>[]
            : await (_database.select(_database.eventAttachments)
                    ..where((row) => row.eventId.isIn(eventIds))
                    ..orderBy([
                      (row) => OrderingTerm.asc(row.eventId),
                      (row) => OrderingTerm.asc(row.attachmentId),
                    ]))
                  .get();
        final localAttachmentHashes = <Map<String, Object?>>[];
        for (final customer in customers) {
          final localPath = customer.photoPath;
          if (localPath != null) {
            localAttachmentHashes.add(
              await _hashLocalAttachment('customer', customer.id, localPath),
            );
          }
        }
        for (final entry in entries) {
          final localPath = entry.receiptPath;
          if (localPath != null) {
            localAttachmentHashes.add(
              await _hashLocalAttachment('entry', entry.id, localPath),
            );
          }
        }
        final snapshot = {
          'shop': {
            'id': shop.id,
            'shop_name': shop.shopName,
            'country_code': shop.countryCode,
            'currency_symbol': shop.currencySymbol,
            'whatsapp_template': shop.whatsappTemplate,
            'updated_at_utc_micros': shop.updatedAtUtcMicros,
          },
          'customers': customers
              .map(
                (row) => {
                  'id': row.id,
                  'name': row.name,
                  'phone': row.phone,
                  'photo_url': row.photoUrl,
                  'balance_minor': row.balanceMinor,
                  'created_at_utc_micros': row.createdAtUtcMicros,
                  'updated_at_utc_micros': row.updatedAtUtcMicros,
                  'revision': row.revision,
                  'deleted_at_utc_micros': row.deletedAtUtcMicros,
                },
              )
              .toList(growable: false),
          'entries': entries
              .map(
                (row) => {
                  'id': row.id,
                  'customer_id': row.customerId,
                  'type': row.type,
                  'amount_minor': row.amountMinor,
                  'note': row.note,
                  'receipt_url': row.receiptUrl,
                  'created_at_utc_micros': row.createdAtUtcMicros,
                  'created_by': row.createdBy,
                  'revision': row.revision,
                  'deleted_at_utc_micros': row.deletedAtUtcMicros,
                },
              )
              .toList(growable: false),
          'device_sequences': sequenceVector,
          'event_attachments': attachments
              .map(
                (row) => {
                  'event_id': row.eventId,
                  'attachment_id': row.attachmentId,
                  'content_type': row.contentType,
                  'sha256': row.sha256,
                  'byte_length': row.byteLength,
                },
              )
              .toList(growable: false),
          'local_attachments': localAttachmentHashes,
        };
        final snapshotHash = sha256
            .convert(utf8.encode(jsonEncode(snapshot)))
            .toString();
        final now = DateTime.now().toUtc().microsecondsSinceEpoch;
        await _database
            .into(_database.shopEventBaselines)
            .insert(
              ShopEventBaselinesCompanion.insert(
                shopId: shopId,
                baselineId: _uuid.v4(),
                source: 'remote_import',
                schemaVersion: currentSyncEventVersion,
                createdAtUtcMicros: now,
                snapshotSha256: snapshotHash,
                customerCount: customers.length,
                entryCount: entries.length,
                deviceSequenceVectorJson: jsonEncode(sequenceVector),
              ),
            );
      }),
    );
  }

  Future<Map<String, Object?>> _hashLocalAttachment(
    String entityType,
    String entityId,
    String localPath,
  ) async {
    final file = File(localPath);
    if (!await file.exists()) {
      throw const AppException(
        AppErrorCategory.storage,
        'An imported local image is missing. Import cannot be verified.',
      );
    }
    return {
      'entity_type': entityType,
      'entity_id': entityId,
      'sha256': (await sha256.bind(file.openRead()).first).toString(),
      'byte_length': await file.length(),
    };
  }
}
