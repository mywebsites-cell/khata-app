import 'dart:convert';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import 'event_ledger_repository.dart';
import 'shop_key_manager.dart';
import 'shop_sync_snapshot.dart';
import 'sync_event.dart';
import 'sync_relay_repository.dart';

class SyncRelayResult {
  const SyncRelayResult({
    required this.sent,
    required this.received,
    required this.applied,
    required this.snapshotApplied,
  });

  final int sent;
  final int received;
  final int applied;
  final bool snapshotApplied;
}

class SyncRelayService {
  SyncRelayService({
    required EventLedgerRepository ledger,
    required ShopKeyManager keyManager,
    required SyncRelayRepository relay,
    required ShopSnapshotStore snapshotStore,
    Uuid uuid = const Uuid(),
  }) : _ledger = ledger,
       _keyManager = keyManager,
       _relay = relay,
       _snapshotStore = snapshotStore,
       _uuid = uuid;

  final EventLedgerRepository _ledger;
  final ShopKeyManager _keyManager;
  final SyncRelayRepository _relay;
  final ShopSnapshotStore _snapshotStore;
  final Uuid _uuid;

  Stream<void> watchShopEvents(String shopId) => _relay.watchShopEvents(shopId);

  Future<SyncRelayResult> runOnce({
    required String shopId,
    required String deviceId,
  }) async {
    var sent = 0;
    var received = 0;
    var applied = 0;
    var snapshotApplied = false;

    final freshness = await _relay.fetchSnapshot(
      shopId: shopId,
      deviceId: deviceId,
    );
    sent += await _uploadPendingEvents(shopId, deviceId);

    final remoteSnapshot = await _relay.fetchSnapshot(
      shopId: shopId,
      deviceId: deviceId,
    );
    snapshotApplied = await _applyRemoteSnapshot(
      shopId: shopId,
      deviceId: deviceId,
      snapshot: remoteSnapshot,
      requiresSnapshot:
          freshness.requiresSnapshot || remoteSnapshot.requiresSnapshot,
    );

    for (var batch = 0; batch < 10; batch++) {
      final events = await _relay.fetchPendingEvents(
        shopId: shopId,
        deviceId: deviceId,
      );
      if (events.isEmpty) break;
      var acknowledgedAny = false;
      for (final relayEvent in events) {
        final plaintext = await _keyManager.decryptForShop(
          shopId,
          relayEvent.payload,
        );
        final rawEvent = utf8.decode(plaintext);
        final decoded = jsonDecode(rawEvent);
        if (decoded is! Map) {
          throw const FormatException('Invalid encrypted shop update.');
        }
        final event = SyncEvent.fromJson(Map<String, Object?>.from(decoded));
        if (event.eventId != relayEvent.eventId ||
            event.deviceId != relayEvent.senderDeviceId ||
            event.sequence != relayEvent.sequence ||
            event.shopId != shopId) {
          throw const FormatException(
            'Encrypted shop update metadata does not match.',
          );
        }

        received++;
        final outcome = await _ledger.receiveEventJson(shopId, rawEvent);
        final remoteAttachmentId = event.payload['attachment_id'];
        var attachmentAvailable = true;
        if (remoteAttachmentId is String && remoteAttachmentId.isNotEmpty) {
          final encryptedBytes = await _relay.downloadAttachment(
            shopId: shopId,
            eventId: event.eventId,
            attachmentId: remoteAttachmentId,
          );
          if (encryptedBytes == null) {
            attachmentAvailable = false;
          } else {
            final attachmentEnvelope = jsonDecode(utf8.decode(encryptedBytes));
            if (attachmentEnvelope is! Map) {
              throw const FormatException('Invalid encrypted shop image.');
            }
            final contentType = event.payload['attachment_content_type'];
            if (contentType is! String) {
              throw const FormatException('Invalid shop image content type.');
            }
            final encryptedPayload = EncryptedPayload.fromJson(
              Map<String, Object?>.from(attachmentEnvelope),
            );
            final bytes = await _keyManager.decryptForShop(
              shopId,
              encryptedPayload,
            );
            await _ledger.receiveAttachment(
              shopId: shopId,
              eventId: event.eventId,
              attachmentId: remoteAttachmentId,
              contentType: contentType,
              bytes: bytes,
            );
          }
        }
        if (outcome == EventApplicationOutcome.applied) applied++;
        await _ledger.applyDeferredEvents(shopId);
        final resolved = await _ledger.receiveEventJson(shopId, rawEvent);
        if (attachmentAvailable &&
            (resolved == EventApplicationOutcome.duplicate ||
                resolved == EventApplicationOutcome.applied)) {
          await _relay.acknowledgeEvent(
            shopId: shopId,
            deviceId: deviceId,
            eventId: event.eventId,
          );
          acknowledgedAny = true;
        }
      }
      if (!acknowledgedAny) break;
    }

    await _publishIfAhead(
      shopId: shopId,
      deviceId: deviceId,
      remoteSnapshot: remoteSnapshot,
    );
    await _relay.processStorageCleanupQueue(shopId: shopId, deviceId: deviceId);
    return SyncRelayResult(
      sent: sent,
      received: received,
      applied: applied,
      snapshotApplied: snapshotApplied,
    );
  }

  Future<int> _uploadPendingEvents(String shopId, String deviceId) async {
    var sent = 0;
    final pending = await _ledger.pendingEvents(shopId, limit: 200);
    for (final event in pending) {
      if (event.deviceId != deviceId) continue;

      final attachmentId = event.payload['attachment_id'];
      if (attachmentId is String && attachmentId.isNotEmpty) {
        final bytes = await _ledger.readAttachment(
          shopId: shopId,
          eventId: event.eventId,
          attachmentId: attachmentId,
        );
        if (bytes == null || bytes.isEmpty) {
          throw StateError('A queued shop image is missing on this device.');
        }
        final encryptedAttachment = await _keyManager.encryptForShop(
          shopId,
          bytes,
        );
        await _relay.uploadAttachment(
          shopId: shopId,
          eventId: event.eventId,
          attachmentId: attachmentId,
          encryptedBytes: Uint8List.fromList(
            utf8.encode(jsonEncode(encryptedAttachment.toJson())),
          ),
        );
      }

      final encryptedEvent = await _keyManager.encryptForShop(
        shopId,
        utf8.encode(jsonEncode(event.toJson())),
      );
      if (await _relay.uploadEvent(
        shopId: shopId,
        deviceId: deviceId,
        eventId: event.eventId,
        sequence: event.sequence,
        payload: encryptedEvent,
      )) {
        sent++;
      }
      await _ledger.markSent(shopId, event.eventId);
    }
    return sent;
  }

  Future<bool> _applyRemoteSnapshot({
    required String shopId,
    required String deviceId,
    required ShopSyncSnapshot snapshot,
    required bool requiresSnapshot,
  }) async {
    final snapshotId = snapshot.snapshotId;
    final generation = snapshot.generation;
    final encryptedPayload = snapshot.payload;
    if (snapshotId == null || generation == null || encryptedPayload == null) {
      if (snapshotId != null ||
          generation != null ||
          encryptedPayload != null) {
        throw const FormatException('Incomplete encrypted shop snapshot.');
      }
      return false;
    }
    final applied = await _snapshotStore.lastApplied(shopId);
    if (applied?.snapshotId == snapshotId &&
        applied?.generation == generation &&
        !requiresSnapshot) {
      await _relay.acknowledgeSnapshot(
        shopId: shopId,
        deviceId: deviceId,
        snapshotId: snapshotId,
        generation: generation,
      );
      return false;
    }
    if (!requiresSnapshot &&
        applied != null &&
        applied.generation > generation) {
      throw const FormatException(
        'The server snapshot is older than local state.',
      );
    }

    final plaintext = await _keyManager.decryptForShop(
      shopId,
      encryptedPayload,
    );
    final decoded = jsonDecode(utf8.decode(plaintext));
    if (decoded is! Map) {
      throw const FormatException('Invalid encrypted shop snapshot.');
    }
    var document = ShopSnapshotDocument.fromJson(
      Map<String, Object?>.from(decoded),
    );
    if (document.shopId != shopId ||
        !_sameVector(document.sequenceVector, snapshot.sequenceVector)) {
      throw const FormatException('Shop snapshot metadata does not match.');
    }

    final attachmentBytes = <String, Uint8List>{};
    for (final attachment in document.attachments) {
      final encryptedBytes = await _relay.downloadSnapshotAttachment(
        shopId: shopId,
        snapshotId: snapshotId,
        attachmentId: attachment.id,
      );
      if (encryptedBytes == null) {
        throw StateError('A shop snapshot image is not available yet.');
      }
      final rawPayload = jsonDecode(utf8.decode(encryptedBytes));
      if (rawPayload is! Map) {
        throw const FormatException('Invalid encrypted snapshot image.');
      }
      final bytes = await _keyManager.decryptForShop(
        shopId,
        EncryptedPayload.fromJson(Map<String, Object?>.from(rawPayload)),
      );
      attachmentBytes[attachment.id] = bytes;
    }
    document = document.withAttachmentBytes(attachmentBytes);
    await _snapshotStore.applyShop(document, snapshotId: snapshotId);
    await _snapshotStore.markApplied(shopId, snapshotId, generation);
    await _relay.acknowledgeSnapshot(
      shopId: shopId,
      deviceId: deviceId,
      snapshotId: snapshotId,
      generation: generation,
    );
    return true;
  }

  Future<void> _publishIfAhead({
    required String shopId,
    required String deviceId,
    required ShopSyncSnapshot remoteSnapshot,
  }) async {
    final document = await _snapshotStore.exportShop(shopId);
    final remoteVector = remoteSnapshot.sequenceVector;
    final advancesVector = document.sequenceVector.entries.any(
      (entry) => entry.value > (remoteVector[entry.key] ?? 0),
    );
    if (remoteSnapshot.snapshotId != null && !advancesVector) return;
    if (!_dominates(document.sequenceVector, remoteVector)) {
      throw StateError(
        'This device must apply the latest snapshot before publishing.',
      );
    }

    final snapshotId = _uuid.v4();
    for (final attachment in document.attachments) {
      final bytes = attachment.bytes;
      if (bytes == null) {
        throw StateError('A local snapshot image is missing.');
      }
      final encrypted = await _keyManager.encryptForShop(shopId, bytes);
      await _relay.uploadSnapshotAttachment(
        shopId: shopId,
        snapshotId: snapshotId,
        attachment: attachment,
        encryptedBytes: Uint8List.fromList(
          utf8.encode(jsonEncode(encrypted.toJson())),
        ),
      );
    }
    final encryptedDocument = await _keyManager.encryptForShop(
      shopId,
      utf8.encode(jsonEncode(document.toJson())),
    );
    final published = await _relay.publishSnapshot(
      shopId: shopId,
      deviceId: deviceId,
      snapshotId: snapshotId,
      sequenceVector: document.sequenceVector,
      payload: encryptedDocument,
    );
    await _snapshotStore.markApplied(shopId, snapshotId, published.generation);
    await _relay.acknowledgeSnapshot(
      shopId: shopId,
      deviceId: deviceId,
      snapshotId: snapshotId,
      generation: published.generation,
    );
  }

  static bool _sameVector(Map<String, int> first, Map<String, int> second) {
    if (first.length != second.length) return false;
    return first.entries.every((entry) => second[entry.key] == entry.value);
  }

  static bool _dominates(Map<String, int> candidate, Map<String, int> current) {
    return current.entries.every(
      (entry) => (candidate[entry.key] ?? 0) >= entry.value,
    );
  }
}
