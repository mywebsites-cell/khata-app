import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/device_identity_repository.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'khata_database.dart';

class EventAttachmentDraft {
  const EventAttachmentDraft({
    required this.localPath,
    required this.bytes,
    required this.contentType,
  });

  final String localPath;
  final Uint8List bytes;
  final String contentType;
}

class SyncEventDraft {
  const SyncEventDraft({
    required this.entityType,
    required this.entityId,
    required this.eventType,
    required this.createdAt,
    required this.payload,
    this.actorId,
    this.causationId,
    this.correlationId,
    this.attachment,
  });

  final SyncEntityType entityType;
  final String entityId;
  final SyncEventType eventType;
  final DateTime createdAt;
  final Map<String, Object?> payload;
  final String? actorId;
  final String? causationId;
  final String? correlationId;
  final EventAttachmentDraft? attachment;
}

class EventMutationCapture {
  EventMutationCapture({
    required KhataDatabase database,
    required DeviceIdentityRepository deviceIdentityRepository,
  }) : _database = database,
       _deviceIdentityRepository = deviceIdentityRepository;

  static const _uuid = Uuid();

  final KhataDatabase _database;
  final DeviceIdentityRepository _deviceIdentityRepository;

  Future<T> capture<T>({
    required String shopId,
    required Future<T> Function() mutation,
    required SyncEventDraft Function(T result) eventFor,
  }) async {
    final device = await _deviceIdentityRepository.loadOrCreateIdentity();
    return _database.transaction(() async {
      final result = await mutation();
      final draft = eventFor(result);
      final sequence = await _nextSequence(shopId, device.id);
      final entityHead =
          await (_database.select(_database.eventEntityHeads)..where(
                (row) =>
                    row.shopId.equals(shopId) &
                    row.entityType.equals(draft.entityType.name) &
                    row.entityId.equals(draft.entityId),
              ))
              .getSingleOrNull();
      final payload = Map<String, Object?>.from(draft.payload);
      final attachment = draft.attachment;
      final attachmentId = attachment == null ? null : _uuid.v4();
      final attachmentHash = attachment == null
          ? null
          : sha256.convert(attachment.bytes).toString();
      if (attachment != null) {
        await _verifyStoredAttachment(attachment, attachmentHash!);
        payload
          ..['attachment_id'] = attachmentId
          ..['attachment_sha256'] = attachmentHash
          ..['attachment_content_type'] = attachment.contentType;
      }

      final event = SyncEvent.create(
        eventId: _uuid.v4(),
        shopId: shopId,
        entityType: draft.entityType,
        entityId: draft.entityId,
        eventType: draft.eventType,
        deviceId: device.id,
        actorId: draft.actorId,
        createdAt: draft.createdAt,
        sequence: sequence,
        payload: payload,
        causationId: draft.causationId ?? entityHead?.eventId,
        correlationId: draft.correlationId,
      );
      await _insertEvent(event, draft.attachment, attachmentId);
      await _advanceSequence(shopId, device.id, sequence);
      await _advanceEntityHead(event);
      return result;
    });
  }

  Future<void> _verifyStoredAttachment(
    EventAttachmentDraft attachment,
    String expectedHash,
  ) async {
    final file = File(attachment.localPath);
    if (!await file.exists() ||
        await file.length() != attachment.bytes.length) {
      throw const AppException(
        AppErrorCategory.storage,
        'The saved image is incomplete and could not be recorded.',
      );
    }
    final actualHash = await sha256.bind(file.openRead()).first;
    if (actualHash.toString() != expectedHash) {
      throw const AppException(
        AppErrorCategory.storage,
        'The saved image failed its integrity check.',
      );
    }
  }

  Future<int> _nextSequence(String shopId, String deviceId) async {
    final row =
        await (_database.select(_database.deviceSequences)..where(
              (sequence) =>
                  sequence.shopId.equals(shopId) &
                  sequence.deviceId.equals(deviceId),
            ))
            .getSingleOrNull();
    final lastSequence = row?.lastSequence ?? 0;
    if (lastSequence >= maximumSyncEventSequence) {
      throw const AppException(
        AppErrorCategory.database,
        'This device has reached the supported change sequence limit.',
      );
    }
    return lastSequence + 1;
  }

  Future<void> _advanceSequence(
    String shopId,
    String deviceId,
    int sequence,
  ) async {
    await _database
        .into(_database.deviceSequences)
        .insertOnConflictUpdate(
          DeviceSequencesCompanion.insert(
            shopId: shopId,
            deviceId: deviceId,
            lastSequence: sequence,
          ),
        );
  }

  Future<void> _insertEvent(
    SyncEvent event,
    EventAttachmentDraft? attachment,
    String? attachmentId,
  ) async {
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
            outcome: const Value('applied'),
            processedAtUtcMicros: toUtcMicros(event.createdAtUtc),
          ),
        );
    if (attachment != null && attachmentId != null) {
      await _database
          .into(_database.eventAttachments)
          .insert(
            EventAttachmentsCompanion.insert(
              eventId: event.eventId,
              attachmentId: attachmentId,
              contentType: attachment.contentType,
              sha256: sha256.convert(attachment.bytes).toString(),
              byteLength: attachment.bytes.length,
              localPath: attachment.localPath,
            ),
          );
    }
  }

  Future<void> _advanceEntityHead(SyncEvent event) async {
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
}
