import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/event_ledger_repository.dart';
import '../../features/synchronization/domain/sync_event.dart';
import '../../features/transactions/domain/due_entry.dart';
import 'khata_database.dart';
import 'local_attachment_store.dart';
import 'local_database_error_mapper.dart';

class LocalEventLedgerRepository implements EventLedgerRepository {
  LocalEventLedgerRepository(this._database, this._attachmentStore);

  static const _uuid = Uuid();

  final KhataDatabase _database;
  final LocalAttachmentStore _attachmentStore;

  @override
  Stream<void> watchEventAppends(String shopId) {
    return (_database.select(_database.syncEvents)
          ..where((row) => row.shopId.equals(shopId))
          ..orderBy([(row) => OrderingTerm.desc(row.createdAtUtcMicros)])
          ..limit(1))
        .watch()
        .map((_) {});
  }

  @override
  Future<List<SyncEvent>> pendingEvents(String shopId, {int limit = 100}) {
    if (limit <= 0 || limit > 1000) {
      throw ArgumentError.value(limit, 'limit', 'Must be between 1 and 1000.');
    }
    return LocalDatabaseErrorMapper.protect<List<SyncEvent>>(
      operation: 'event_ledger.pending',
      fallbackMessage: 'Unable to load pending changes.',
      action: () async {
        final rows =
            await (_database.select(_database.syncEvents).join([
                    innerJoin(
                      _database.syncEventOutbox,
                      _database.syncEventOutbox.eventId.equalsExp(
                        _database.syncEvents.eventId,
                      ),
                    ),
                  ])
                  ..where(
                    _database.syncEvents.shopId.equals(shopId) &
                        _database.syncEventOutbox.status.isIn([
                          'pending',
                          'sent',
                        ]),
                  )
                  ..orderBy([
                    OrderingTerm.asc(_database.syncEvents.deviceId),
                    OrderingTerm.asc(_database.syncEvents.sequence),
                  ])
                  ..limit(limit))
                .get();
        return rows
            .map((row) {
              final event = _fromData(row.readTable(_database.syncEvents));
              if (!event.hasValidIntegrity) {
                throw const AppException(
                  AppErrorCategory.database,
                  'A saved change failed its integrity check.',
                );
              }
              return event;
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Map<String, int>> deviceSequenceCheckpoints(String shopId) {
    return LocalDatabaseErrorMapper.protect<Map<String, int>>(
      operation: 'event_ledger.checkpoints',
      fallbackMessage: 'Unable to load synchronization state.',
      action: () async {
        final rows = await (_database.select(
          _database.deviceSequences,
        )..where((row) => row.shopId.equals(shopId))).get();
        return {for (final row in rows) row.deviceId: row.lastSequence};
      },
    );
  }

  @override
  Future<List<SyncEvent>> eventsSince(
    String shopId,
    String deviceId,
    int afterSequence, {
    int limit = 100,
  }) {
    if (limit <= 0 || limit > 1000) {
      throw ArgumentError.value(limit, 'limit', 'Must be between 1 and 1000.');
    }
    return LocalDatabaseErrorMapper.protect<List<SyncEvent>>(
      operation: 'event_ledger.events_since',
      fallbackMessage: 'Unable to load missing changes.',
      action: () async {
        final rows =
            await (_database.select(_database.syncEvents)
                  ..where(
                    (row) =>
                        row.shopId.equals(shopId) &
                        row.deviceId.equals(deviceId) &
                        row.sequence.isBiggerThanValue(afterSequence),
                  )
                  ..orderBy([(row) => OrderingTerm.asc(row.sequence)])
                  ..limit(limit))
                .get();
        return rows
            .map((row) {
              final event = _fromData(row);
              if (!event.hasValidIntegrity) {
                throw const AppException(
                  AppErrorCategory.database,
                  'A saved change failed its integrity check.',
                );
              }
              return event;
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<void> markSent(String shopId, String eventId) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'event_ledger.mark_sent',
      fallbackMessage: 'Unable to update change delivery status.',
      action: () async {
        final now = DateTime.now().toUtc().microsecondsSinceEpoch;
        await _database.transaction(() async {
          final row =
              await (_database.select(_database.syncEventOutbox)
                    ..where((outbox) => outbox.eventId.equals(eventId)))
                  .getSingleOrNull();
          final event =
              await (_database.select(_database.syncEvents)..where(
                    (stored) =>
                        stored.eventId.equals(eventId) &
                        stored.shopId.equals(shopId),
                  ))
                  .getSingleOrNull();
          if (event == null) {
            throw const AppException(
              AppErrorCategory.authorization,
              'This change does not belong to the selected shop.',
            );
          }
          if (row == null ||
              (row.status != 'pending' && row.status != 'sent')) {
            throw const AppException(
              AppErrorCategory.businessRule,
              'This change is not available for delivery.',
            );
          }
          await (_database.update(
            _database.syncEventOutbox,
          )..where((outbox) => outbox.eventId.equals(eventId))).write(
            SyncEventOutboxCompanion(
              status: const Value('sent'),
              attemptCount: Value(row.attemptCount + 1),
              lastAttemptAtUtcMicros: Value(now),
              lastErrorCode: const Value(null),
            ),
          );
        });
      },
    );
  }

  @override
  Future<void> acknowledge(String shopId, String eventId) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'event_ledger.acknowledge',
      fallbackMessage: 'Unable to acknowledge the delivered change.',
      action: () async {
        final now = DateTime.now().toUtc().microsecondsSinceEpoch;
        final event =
            await (_database.select(_database.syncEvents)..where(
                  (stored) =>
                      stored.eventId.equals(eventId) &
                      stored.shopId.equals(shopId),
                ))
                .getSingleOrNull();
        if (event == null) {
          throw const AppException(
            AppErrorCategory.authorization,
            'This change does not belong to the selected shop.',
          );
        }
        final changed =
            await (_database.update(_database.syncEventOutbox)..where(
                  (outbox) =>
                      outbox.eventId.equals(eventId) &
                      outbox.status.isIn(['pending', 'sent']),
                ))
                .write(
                  SyncEventOutboxCompanion(
                    status: const Value('acknowledged'),
                    acknowledgedAtUtcMicros: Value(now),
                  ),
                );
        if (changed == 0) {
          final existing =
              await (_database.select(_database.syncEventOutbox)
                    ..where((outbox) => outbox.eventId.equals(eventId)))
                  .getSingleOrNull();
          if (existing?.status == 'acknowledged') return;
          throw const AppException(
            AppErrorCategory.businessRule,
            'This change has no pending delivery to acknowledge.',
          );
        }
      },
    );
  }

  @override
  Future<Uint8List?> readAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) {
    return LocalDatabaseErrorMapper.protect<Uint8List?>(
      operation: 'event_ledger.read_attachment',
      fallbackMessage: 'Unable to load a local image.',
      action: () async {
        final row =
            await (_database.select(_database.eventAttachments)..where(
                  (attachment) =>
                      attachment.eventId.equals(eventId) &
                      attachment.attachmentId.equals(attachmentId),
                ))
                .getSingleOrNull();
        if (row == null) return null;
        final event =
            await (_database.select(_database.syncEvents)..where(
                  (stored) =>
                      stored.eventId.equals(eventId) &
                      stored.shopId.equals(shopId),
                ))
                .getSingleOrNull();
        if (event == null) return null;
        final file = File(row.localPath);
        if (!await file.exists()) return null;
        final bytes = await file.readAsBytes();
        if (sha256.convert(bytes).toString() != row.sha256) {
          throw const AppException(
            AppErrorCategory.database,
            'A saved image failed its integrity check.',
          );
        }
        return bytes;
      },
    );
  }

  @override
  Future<void> receiveAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required String contentType,
    required Uint8List bytes,
  }) {
    return LocalDatabaseErrorMapper.protect<void>(
      operation: 'event_ledger.receive_attachment',
      fallbackMessage: 'Unable to save a received image.',
      action: () async {
        if (bytes.isEmpty || bytes.length > maximumSyncAttachmentBytes) {
          throw const AppException(
            AppErrorCategory.validation,
            'The received image is empty or exceeds the supported size.',
          );
        }
        final eventRow =
            await (_database.select(_database.syncEvents)..where(
                  (row) =>
                      row.eventId.equals(eventId) & row.shopId.equals(shopId),
                ))
                .getSingleOrNull();
        if (eventRow == null) {
          throw const AppException(
            AppErrorCategory.businessRule,
            'The image does not have a matching saved change.',
          );
        }
        final event = _fromData(eventRow);
        final expectedAttachmentId = event.payload['attachment_id'];
        final expectedHash = event.payload['attachment_sha256'];
        final expectedContentType = event.payload['attachment_content_type'];
        final receivedHash = sha256.convert(bytes).toString();
        if (expectedAttachmentId != attachmentId ||
            expectedHash != receivedHash ||
            expectedContentType != contentType) {
          throw const AppException(
            AppErrorCategory.validation,
            'The received image does not match its saved change.',
          );
        }

        final existing =
            await (_database.select(_database.eventAttachments)..where(
                  (row) =>
                      row.eventId.equals(eventId) &
                      row.attachmentId.equals(attachmentId),
                ))
                .getSingleOrNull();
        if (existing != null) {
          if (existing.sha256 != receivedHash ||
              existing.byteLength != bytes.length ||
              existing.contentType != contentType) {
            throw const AppException(
              AppErrorCategory.database,
              'A saved image failed its integrity check.',
            );
          }
          await applyDeferredEvents(shopId);
          return;
        }

        final stableKey = sha256
            .convert(utf8.encode('$eventId:$attachmentId'))
            .toString();
        final localPath = await _attachmentStore.saveImportedAttachment(
          bytes,
          stableKey: stableKey,
          contentType: contentType,
        );
        try {
          final savedFile = File(localPath);
          if (!await savedFile.exists() ||
              await savedFile.length() != bytes.length ||
              (await sha256.bind(savedFile.openRead()).first).toString() !=
                  receivedHash) {
            throw const AppException(
              AppErrorCategory.storage,
              'The received image failed its integrity check.',
            );
          }
          await _database.transaction(() async {
            final current =
                await (_database.select(_database.eventAttachments)..where(
                      (row) =>
                          row.eventId.equals(eventId) &
                          row.attachmentId.equals(attachmentId),
                    ))
                    .getSingleOrNull();
            if (current != null) {
              if (current.sha256 != receivedHash ||
                  current.byteLength != bytes.length ||
                  current.contentType != contentType) {
                throw const AppException(
                  AppErrorCategory.database,
                  'A saved image failed its integrity check.',
                );
              }
              return;
            }
            await _database
                .into(_database.eventAttachments)
                .insert(
                  EventAttachmentsCompanion.insert(
                    eventId: eventId,
                    attachmentId: attachmentId,
                    contentType: contentType,
                    sha256: receivedHash,
                    byteLength: bytes.length,
                    localPath: localPath,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          });
        } catch (_) {
          await _attachmentStore.deleteAttachment(localPath);
          rethrow;
        }
        await applyDeferredEvents(shopId);
      },
    );
  }

  @override
  Future<EventApplicationOutcome> receiveEventJson(
    String shopId,
    String rawEventJson,
  ) async {
    if (utf8.encode(rawEventJson).length > maximumSyncEventBytes) {
      return EventApplicationOutcome.rejected;
    }

    SyncEvent event;
    try {
      final decoded = jsonDecode(rawEventJson);
      if (decoded is! Map) {
        return _quarantine(shopId, rawEventJson, 'invalid_envelope', null);
      }
      event = SyncEvent.fromJson(Map<String, Object?>.from(decoded));
    } on FormatException {
      return _quarantine(
        shopId,
        rawEventJson,
        'invalid_or_unsupported_event',
        _extractEventId(rawEventJson),
      );
    } on TypeError {
      return _quarantine(
        shopId,
        rawEventJson,
        'invalid_or_unsupported_event',
        _extractEventId(rawEventJson),
      );
    }
    if (event.shopId != shopId) return EventApplicationOutcome.rejected;

    return LocalDatabaseErrorMapper.protect<EventApplicationOutcome>(
      operation: 'event_ledger.receive',
      fallbackMessage: 'Unable to apply a received change.',
      action: () => _receive(event, rawEventJson),
    );
  }

  @override
  Future<int> applyDeferredEvents(String shopId) {
    return LocalDatabaseErrorMapper.protect<int>(
      operation: 'event_ledger.apply_deferred',
      fallbackMessage: 'Unable to apply pending received changes.',
      action: () => _database.transaction(() async {
        var appliedCount = 0;
        var madeProgress = true;
        while (madeProgress) {
          madeProgress = false;
          final deferred =
              await (_database.select(_database.syncEvents).join([
                      innerJoin(
                        _database.processedEvents,
                        _database.processedEvents.eventId.equalsExp(
                          _database.syncEvents.eventId,
                        ),
                      ),
                    ])
                    ..where(
                      _database.syncEvents.shopId.equals(shopId) &
                          _database.processedEvents.outcome.equals('deferred'),
                    )
                    ..orderBy([
                      OrderingTerm.asc(_database.syncEvents.deviceId),
                      OrderingTerm.asc(_database.syncEvents.sequence),
                    ]))
                  .get();
          for (final row in deferred) {
            final event = _fromData(row.readTable(_database.syncEvents));
            final result = await _applyIfNext(event);
            if (result == EventApplicationOutcome.applied) {
              appliedCount++;
              madeProgress = true;
              await _drainDeviceSequence(event.shopId, event.deviceId);
            }
          }
        }
        return appliedCount;
      }),
    );
  }

  Future<EventApplicationOutcome> _receive(
    SyncEvent event,
    String rawEventJson,
  ) async {
    return _database.transaction(() async {
      final existing = await (_database.select(
        _database.syncEvents,
      )..where((row) => row.eventId.equals(event.eventId))).getSingleOrNull();
      if (existing != null) {
        if (existing.integritySha256 == event.integritySha256) {
          final processed =
              await (_database.select(_database.processedEvents)
                    ..where((row) => row.eventId.equals(event.eventId)))
                  .getSingleOrNull();
          return switch (processed?.outcome) {
            'applied' => EventApplicationOutcome.duplicate,
            'deferred' => EventApplicationOutcome.deferred,
            'rejected' => EventApplicationOutcome.rejected,
            'quarantined' => EventApplicationOutcome.quarantined,
            _ => EventApplicationOutcome.deferred,
          };
        }
        await _insertQuarantine(
          event.shopId,
          rawEventJson,
          'event_id_collision',
          event.eventId,
        );
        return EventApplicationOutcome.quarantined;
      }

      final shop = await (_database.select(
        _database.shops,
      )..where((row) => row.id.equals(event.shopId))).getSingleOrNull();
      if (shop == null) return EventApplicationOutcome.rejected;

      final sequenceCollision =
          await (_database.select(_database.syncEvents)..where(
                (row) =>
                    row.shopId.equals(event.shopId) &
                    row.deviceId.equals(event.deviceId) &
                    row.sequence.equals(event.sequence),
              ))
              .getSingleOrNull();
      if (sequenceCollision != null) {
        await _insertQuarantine(
          event.shopId,
          rawEventJson,
          'device_sequence_collision',
          event.eventId,
        );
        return EventApplicationOutcome.quarantined;
      }

      final appliedSequence =
          await (_database.select(_database.deviceSequences)..where(
                (row) =>
                    row.shopId.equals(event.shopId) &
                    row.deviceId.equals(event.deviceId),
              ))
              .getSingleOrNull();
      if (event.sequence <= (appliedSequence?.lastSequence ?? 0)) {
        return EventApplicationOutcome.duplicate;
      }

      await _insertEnvelope(event);
      final outcome = await _applyIfNext(event, rawEventJson: rawEventJson);
      if (outcome == EventApplicationOutcome.applied) {
        await _drainDeviceSequence(event.shopId, event.deviceId);
      }
      return outcome;
    });
  }

  Future<EventApplicationOutcome> _applyIfNext(
    SyncEvent event, {
    String? rawEventJson,
  }) async {
    final quarantineJson = rawEventJson ?? jsonEncode(event.toJson());
    final sequence =
        await (_database.select(_database.deviceSequences)..where(
              (row) =>
                  row.shopId.equals(event.shopId) &
                  row.deviceId.equals(event.deviceId),
            ))
            .getSingleOrNull();
    final nextSequence = (sequence?.lastSequence ?? 0) + 1;
    if (event.sequence > nextSequence) {
      await _setOutcome(event.eventId, EventApplicationOutcome.deferred.name);
      return EventApplicationOutcome.deferred;
    }
    if (event.sequence < nextSequence) {
      final processed = await (_database.select(
        _database.processedEvents,
      )..where((row) => row.eventId.equals(event.eventId))).getSingleOrNull();
      if (processed?.outcome == EventApplicationOutcome.applied.name) {
        return EventApplicationOutcome.applied;
      }
      await _setOutcome(
        event.eventId,
        EventApplicationOutcome.quarantined.name,
      );
      await _setOutboxStatus(event.eventId, 'quarantined');
      await _insertQuarantine(
        event.shopId,
        quarantineJson,
        'stale_device_sequence',
        event.eventId,
      );
      return EventApplicationOutcome.quarantined;
    }
    final effect = await _applyBusinessEffect(event);
    if (effect == _BusinessEffect.deferred) {
      await _setOutcome(event.eventId, EventApplicationOutcome.deferred.name);
      return EventApplicationOutcome.deferred;
    }
    if (effect == _BusinessEffect.rejected) {
      await _setOutcome(event.eventId, EventApplicationOutcome.rejected.name);
      await _setOutboxStatus(event.eventId, 'rejected');
      return EventApplicationOutcome.rejected;
    }
    if (effect == _BusinessEffect.quarantined) {
      await _setOutcome(
        event.eventId,
        EventApplicationOutcome.quarantined.name,
      );
      await _setOutboxStatus(event.eventId, 'quarantined');
      await _insertQuarantine(
        event.shopId,
        quarantineJson,
        'business_conflict',
        event.eventId,
      );
      return EventApplicationOutcome.quarantined;
    }

    await _database
        .into(_database.deviceSequences)
        .insertOnConflictUpdate(
          DeviceSequencesCompanion.insert(
            shopId: event.shopId,
            deviceId: event.deviceId,
            lastSequence: event.sequence,
          ),
        );
    await _setOutcome(event.eventId, EventApplicationOutcome.applied.name);
    await _advanceEntityHead(event);
    return EventApplicationOutcome.applied;
  }

  Future<void> _drainDeviceSequence(String shopId, String deviceId) async {
    while (true) {
      final sequence =
          await (_database.select(_database.deviceSequences)..where(
                (row) =>
                    row.shopId.equals(shopId) & row.deviceId.equals(deviceId),
              ))
              .getSingleOrNull();
      final nextSequence = (sequence?.lastSequence ?? 0) + 1;
      final next =
          await (_database.select(_database.syncEvents).join([
                  innerJoin(
                    _database.processedEvents,
                    _database.processedEvents.eventId.equalsExp(
                      _database.syncEvents.eventId,
                    ),
                  ),
                ])
                ..where(
                  _database.syncEvents.shopId.equals(shopId) &
                      _database.syncEvents.deviceId.equals(deviceId) &
                      _database.syncEvents.sequence.equals(nextSequence) &
                      _database.processedEvents.outcome.equals('deferred'),
                )
                ..limit(1))
              .getSingleOrNull();
      if (next == null) return;
      final event = _fromData(next.readTable(_database.syncEvents));
      final outcome = await _applyIfNext(event);
      if (outcome != EventApplicationOutcome.applied) return;
    }
  }

  Future<_BusinessEffect> _applyBusinessEffect(SyncEvent event) async {
    final head =
        await (_database.select(_database.eventEntityHeads)..where(
              (row) =>
                  row.shopId.equals(event.shopId) &
                  row.entityType.equals(event.entityType.name) &
                  row.entityId.equals(event.entityId),
            ))
            .getSingleOrNull();

    switch (event.eventType) {
      case SyncEventType.customerCreated:
        final existing = await (_database.select(
          _database.customers,
        )..where((row) => row.id.equals(event.entityId))).getSingleOrNull();
        if (existing != null) return _BusinessEffect.rejected;
        final attachment = await _findRequiredAttachment(event);
        if (event.payload.containsKey('attachment_id') && attachment == null) {
          return _BusinessEffect.deferred;
        }
        await _database
            .into(_database.customers)
            .insert(
              CustomersCompanion.insert(
                id: event.entityId,
                shopId: event.shopId,
                name: event.payload['name']! as String,
                phone: Value(event.payload['phone']! as String),
                photoPath: Value(attachment?.localPath),
                createdAtUtcMicros: toUtcMicros(event.createdAtUtc),
                updatedAtUtcMicros: toUtcMicros(event.createdAtUtc),
              ),
            );
        return _BusinessEffect.applied;

      case SyncEventType.customerUpdated:
        final customer =
            await (_database.select(_database.customers)..where(
                  (row) =>
                      row.id.equals(event.entityId) &
                      row.shopId.equals(event.shopId),
                ))
                .getSingleOrNull();
        if (customer == null) return _BusinessEffect.deferred;
        if (!_winsConflictResolution(event, head)) {
          return _BusinessEffect.applied;
        }
        final attachment = await _findRequiredAttachment(event);
        if (event.payload.containsKey('attachment_id') && attachment == null) {
          return _BusinessEffect.deferred;
        }
        await (_database.update(
          _database.customers,
        )..where((row) => row.id.equals(event.entityId))).write(
          CustomersCompanion(
            name: Value(event.payload['name']! as String),
            phone: Value(event.payload['phone']! as String),
            photoPath: attachment == null
                ? const Value.absent()
                : Value(attachment.localPath),
            photoUrl: attachment == null
                ? const Value.absent()
                : const Value(null),
            updatedAtUtcMicros: Value(toUtcMicros(event.createdAtUtc)),
            revision: Value(customer.revision + 1),
          ),
        );
        return _BusinessEffect.applied;

      case SyncEventType.entryRecorded:
        final customerId = event.payload['customer_id']! as String;
        final customer =
            await (_database.select(_database.customers)..where(
                  (row) =>
                      row.id.equals(customerId) &
                      row.shopId.equals(event.shopId),
                ))
                .getSingleOrNull();
        if (customer == null) return _BusinessEffect.deferred;
        final existing = await (_database.select(
          _database.entries,
        )..where((row) => row.id.equals(event.entityId))).getSingleOrNull();
        if (existing != null) return _BusinessEffect.rejected;
        final attachment = await _findRequiredAttachment(event);
        if (event.payload.containsKey('attachment_id') && attachment == null) {
          return _BusinessEffect.deferred;
        }
        final amountMinor = event.payload['amount_minor']! as int;
        final delta = event.payload['type'] == EntryType.due.name
            ? amountMinor
            : -amountMinor;
        final updatedBalance = customer.balanceMinor + delta;
        if (updatedBalance.abs() > maxMoneyMinorUnits) {
          return _BusinessEffect.rejected;
        }
        await _database
            .into(_database.entries)
            .insert(
              EntriesCompanion.insert(
                id: event.entityId,
                shopId: event.shopId,
                customerId: customerId,
                type: event.payload['type']! as String,
                amountMinor: amountMinor,
                note: Value(event.payload['note'] as String?),
                receiptPath: Value(attachment?.localPath),
                createdAtUtcMicros: toUtcMicros(event.createdAtUtc),
              ),
            );
        await (_database.update(
          _database.customers,
        )..where((row) => row.id.equals(customerId))).write(
          CustomersCompanion(
            balanceMinor: Value(updatedBalance),
            updatedAtUtcMicros: Value(toUtcMicros(event.createdAtUtc)),
            revision: Value(customer.revision + 1),
          ),
        );
        return _BusinessEffect.applied;

      case SyncEventType.entryVoided:
        final targetId = event.payload['entry_id']! as String;
        final entry =
            await (_database.select(_database.entries)..where(
                  (row) =>
                      row.id.equals(targetId) & row.shopId.equals(event.shopId),
                ))
                .getSingleOrNull();
        if (entry == null) return _BusinessEffect.deferred;
        if (entry.deletedAtUtcMicros != null) {
          return _BusinessEffect.applied;
        }
        if (head != null && event.causationId != head.eventId) {
          return _BusinessEffect.quarantined;
        }
        final customer =
            await (_database.select(_database.customers)..where(
                  (row) =>
                      row.id.equals(entry.customerId) &
                      row.shopId.equals(event.shopId),
                ))
                .getSingleOrNull();
        if (customer == null) return _BusinessEffect.deferred;
        final delta = entry.type == EntryType.due.name
            ? -entry.amountMinor
            : entry.amountMinor;
        final updatedBalance = customer.balanceMinor + delta;
        if (updatedBalance.abs() > maxMoneyMinorUnits) {
          return _BusinessEffect.rejected;
        }
        await (_database.update(
          _database.entries,
        )..where((row) => row.id.equals(targetId))).write(
          EntriesCompanion(
            deletedAtUtcMicros: Value(toUtcMicros(event.createdAtUtc)),
            revision: Value(entry.revision + 1),
          ),
        );
        await (_database.update(
          _database.customers,
        )..where((row) => row.id.equals(entry.customerId))).write(
          CustomersCompanion(
            balanceMinor: Value(updatedBalance),
            updatedAtUtcMicros: Value(toUtcMicros(event.createdAtUtc)),
            revision: Value(customer.revision + 1),
          ),
        );
        return _BusinessEffect.applied;

      case SyncEventType.shopSettingsUpdated:
        final shop = await (_database.select(
          _database.shops,
        )..where((row) => row.id.equals(event.shopId))).getSingleOrNull();
        if (shop == null) return _BusinessEffect.deferred;
        if (!_winsConflictResolution(event, head)) {
          return _BusinessEffect.applied;
        }
        await (_database.update(
          _database.shops,
        )..where((row) => row.id.equals(event.shopId))).write(
          ShopsCompanion(
            shopName: Value(event.payload['shop_name']! as String),
            countryCode: Value(event.payload['country_code']! as String),
            currencySymbol: Value(event.payload['currency_symbol']! as String),
            whatsappTemplate: Value(
              event.payload['whatsapp_template']! as String,
            ),
            updatedAtUtcMicros: Value(toUtcMicros(event.createdAtUtc)),
            revision: Value(shop.revision + 1),
          ),
        );
        return _BusinessEffect.applied;
    }
  }

  Future<EventAttachmentData?> _findRequiredAttachment(SyncEvent event) async {
    final attachmentId = event.payload['attachment_id'];
    if (attachmentId == null) return null;
    return (_database.select(_database.eventAttachments)..where(
          (row) =>
              row.eventId.equals(event.eventId) &
              row.attachmentId.equals(attachmentId as String) &
              row.sha256.equals(event.payload['attachment_sha256']! as String),
        ))
        .getSingleOrNull();
  }

  bool _winsConflictResolution(
    SyncEvent event,
    EventEntityHeadData? currentHead,
  ) {
    if (currentHead == null || event.causationId == currentHead.eventId) {
      return true;
    }
    final deviceOrder = event.deviceId.compareTo(currentHead.deviceId);
    if (deviceOrder != 0) return deviceOrder > 0;
    if (event.sequence != currentHead.sequence) {
      return event.sequence > currentHead.sequence;
    }
    return event.eventId.compareTo(currentHead.eventId) > 0;
  }

  Future<void> _advanceEntityHead(SyncEvent event) async {
    final current =
        await (_database.select(_database.eventEntityHeads)..where(
              (row) =>
                  row.shopId.equals(event.shopId) &
                  row.entityType.equals(event.entityType.name) &
                  row.entityId.equals(event.entityId),
            ))
            .getSingleOrNull();
    if (!_winsConflictResolution(event, current)) return;
    await _database
        .into(_database.eventEntityHeads)
        .insertOnConflictUpdate(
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

  Future<void> _insertEnvelope(SyncEvent event) async {
    await _database
        .into(_database.syncEvents)
        .insert(
          SyncEventsCompanion.insert(
            eventId: event.eventId,
            shopId: event.shopId,
            entityType: event.entityType.name,
            entityId: event.entityId,
            eventType: event.eventType.value,
            schemaVersion: event.schemaVersion,
            deviceId: event.deviceId,
            actorId: Value(event.actorId),
            createdAtUtcMicros: toUtcMicros(event.createdAtUtc),
            sequence: event.sequence,
            payloadJson: jsonEncode(event.payload),
            integritySha256: event.integritySha256,
            causationId: Value(event.causationId),
            correlationId: Value(event.correlationId),
          ),
        );
    await _database
        .into(_database.syncEventOutbox)
        .insert(SyncEventOutboxCompanion.insert(eventId: event.eventId));
    await _database
        .into(_database.processedEvents)
        .insert(
          ProcessedEventsCompanion.insert(
            eventId: event.eventId,
            shopId: event.shopId,
            outcome: const Value('deferred'),
            processedAtUtcMicros: DateTime.now().toUtc().microsecondsSinceEpoch,
          ),
        );
  }

  Future<void> _setOutcome(String eventId, String outcome) async {
    await (_database.update(
      _database.processedEvents,
    )..where((row) => row.eventId.equals(eventId))).write(
      ProcessedEventsCompanion(
        outcome: Value(outcome),
        processedAtUtcMicros: Value(
          DateTime.now().toUtc().microsecondsSinceEpoch,
        ),
      ),
    );
  }

  Future<void> _setOutboxStatus(String eventId, String status) async {
    await (_database.update(_database.syncEventOutbox)
          ..where((row) => row.eventId.equals(eventId)))
        .write(SyncEventOutboxCompanion(status: Value(status)));
  }

  Future<EventApplicationOutcome> _quarantine(
    String shopId,
    String rawJson,
    String reasonCode,
    String? eventId,
  ) {
    return LocalDatabaseErrorMapper.protect<EventApplicationOutcome>(
      operation: 'event_ledger.quarantine',
      fallbackMessage: 'Unable to quarantine an invalid change.',
      action: () async {
        final shop = await (_database.select(
          _database.shops,
        )..where((row) => row.id.equals(shopId))).getSingleOrNull();
        if (shop == null) return EventApplicationOutcome.rejected;
        await _database.transaction(
          () => _insertQuarantine(shopId, rawJson, reasonCode, eventId),
        );
        return EventApplicationOutcome.quarantined;
      },
    );
  }

  Future<void> _insertQuarantine(
    String? shopId,
    String rawJson,
    String reasonCode,
    String? eventId,
  ) async {
    await _database
        .into(_database.quarantinedEvents)
        .insert(
          QuarantinedEventsCompanion.insert(
            quarantineId: _uuid.v4(),
            shopId: Value(shopId),
            sourceEventId: Value(eventId),
            reasonCode: reasonCode,
            rawJson: rawJson,
            receivedAtUtcMicros: DateTime.now().toUtc().microsecondsSinceEpoch,
          ),
        );
  }

  String? _extractEventId(String rawJson) {
    try {
      final json = jsonDecode(rawJson);
      return json is Map && json['event_id'] is String
          ? json['event_id'] as String
          : null;
    } on FormatException {
      return null;
    }
  }

  SyncEvent _fromData(SyncEventData row) {
    return SyncEvent.fromJson({
      'event_id': row.eventId,
      'shop_id': row.shopId,
      'entity_type': row.entityType,
      'entity_id': row.entityId,
      'event_type': row.eventType,
      'schema_version': row.schemaVersion,
      'device_id': row.deviceId,
      'actor_id': row.actorId,
      'created_at_utc': fromUtcMicros(row.createdAtUtcMicros).toIso8601String(),
      'sequence': row.sequence,
      'payload': jsonDecode(row.payloadJson),
      'integrity_sha256': row.integritySha256,
      'causation_id': row.causationId,
      'correlation_id': row.correlationId,
    });
  }
}

enum _BusinessEffect { applied, deferred, rejected, quarantined }
