import 'dart:async';
import 'dart:typed_data';

import 'shop_sync_snapshot.dart';
import 'shop_key_manager.dart';

class EncryptedRelayEvent {
  const EncryptedRelayEvent({
    required this.eventId,
    required this.senderDeviceId,
    required this.sequence,
    required this.payload,
    required this.createdAt,
  });

  final String eventId;
  final String senderDeviceId;
  final int sequence;
  final EncryptedPayload payload;
  final DateTime createdAt;
}

abstract interface class SyncRelayRepository {
  Future<ShopSyncSnapshot> fetchSnapshot({
    required String shopId,
    required String deviceId,
  });

  Future<PublishedShopSnapshot> publishSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required Map<String, int> sequenceVector,
    required EncryptedPayload payload,
  });

  Future<List<String>> acknowledgeSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required int generation,
  });

  Future<void> uploadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required ShopSnapshotAttachment attachment,
    required Uint8List encryptedBytes,
  });

  Future<Uint8List?> downloadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required String attachmentId,
  });

  Future<int> processStorageCleanupQueue({
    required String shopId,
    required String deviceId,
    int limit = 20,
  });

  Future<bool> uploadEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
    required int sequence,
    required EncryptedPayload payload,
  });

  Future<List<EncryptedRelayEvent>> fetchPendingEvents({
    required String shopId,
    required String deviceId,
    int limit = 100,
  });

  Future<void> acknowledgeEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
  });

  Future<void> uploadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required Uint8List encryptedBytes,
  });

  Future<Uint8List?> downloadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  });

  Stream<void> watchShopEvents(String shopId);
}
