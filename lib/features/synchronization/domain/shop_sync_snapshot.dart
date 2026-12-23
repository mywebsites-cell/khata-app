import 'dart:typed_data';

import 'shop_key_manager.dart';
import 'sync_event.dart';

class ShopSyncSnapshot {
  const ShopSyncSnapshot({
    required this.snapshotId,
    required this.generation,
    required this.sequenceVector,
    required this.payload,
    required this.requiresSnapshot,
  });

  final String? snapshotId;
  final int? generation;
  final Map<String, int> sequenceVector;
  final EncryptedPayload? payload;
  final bool requiresSnapshot;
}

class ShopSnapshotAttachment {
  const ShopSnapshotAttachment({
    required this.id,
    required this.contentType,
    required this.sha256,
    required this.byteLength,
    this.bytes,
  });

  final String id;
  final String contentType;
  final String sha256;
  final int byteLength;
  final Uint8List? bytes;

  Map<String, Object?> toJson() => {
    'id': id,
    'content_type': contentType,
    'sha256': sha256,
    'byte_length': byteLength,
  };

  factory ShopSnapshotAttachment.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final contentType = json['content_type'];
    final sha256 = json['sha256'];
    final byteLength = json['byte_length'];
    if (id is! String ||
        id.isEmpty ||
        contentType is! String ||
        !const {
          'image/jpeg',
          'image/png',
          'image/webp',
        }.contains(contentType) ||
        sha256 is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(sha256) ||
        byteLength is! int ||
        byteLength <= 0 ||
        byteLength > maximumSyncAttachmentBytes) {
      throw const FormatException('Invalid snapshot attachment metadata.');
    }
    return ShopSnapshotAttachment(
      id: id,
      contentType: contentType,
      sha256: sha256,
      byteLength: byteLength,
    );
  }
}

class ShopSnapshotDocument {
  const ShopSnapshotDocument({
    required this.shopId,
    required this.sequenceVector,
    required this.state,
    required this.attachments,
  });

  final String shopId;
  final Map<String, int> sequenceVector;
  final Map<String, Object?> state;
  final List<ShopSnapshotAttachment> attachments;

  Map<String, Object?> toJson() => {
    'schema_version': 1,
    'shop_id': shopId,
    'sequence_vector': sequenceVector,
    'state': state,
    'attachments': attachments
        .map((attachment) => attachment.toJson())
        .toList(),
  };

  factory ShopSnapshotDocument.fromJson(Map<String, Object?> json) {
    final version = json['schema_version'];
    final shopId = json['shop_id'];
    final vector = json['sequence_vector'];
    final state = json['state'];
    final attachments = json['attachments'];
    if (version != 1 ||
        shopId is! String ||
        shopId.isEmpty ||
        vector is! Map ||
        state is! Map ||
        attachments is! List) {
      throw const FormatException('Invalid shop snapshot document.');
    }
    final parsedVector = <String, int>{};
    for (final entry in vector.entries) {
      if (entry.key is! String ||
          entry.value is! int ||
          entry.value < 0 ||
          entry.value > maximumSyncEventSequence) {
        throw const FormatException('Invalid snapshot sequence vector.');
      }
      parsedVector[entry.key as String] = entry.value as int;
    }
    final parsedAttachments = attachments
        .map((raw) {
          if (raw is! Map) {
            throw const FormatException(
              'Invalid snapshot attachment metadata.',
            );
          }
          return ShopSnapshotAttachment.fromJson(
            Map<String, Object?>.from(raw),
          );
        })
        .toList(growable: false);
    final attachmentIds = parsedAttachments.map((item) => item.id).toSet();
    if (attachmentIds.length != parsedAttachments.length) {
      throw const FormatException('Duplicate snapshot attachment identifier.');
    }
    return ShopSnapshotDocument(
      shopId: shopId,
      sequenceVector: parsedVector,
      state: Map<String, Object?>.from(state),
      attachments: parsedAttachments,
    );
  }

  ShopSnapshotDocument withAttachmentBytes(
    Map<String, Uint8List> attachmentBytes,
  ) {
    return ShopSnapshotDocument(
      shopId: shopId,
      sequenceVector: sequenceVector,
      state: state,
      attachments: attachments
          .map((attachment) {
            final bytes = attachmentBytes[attachment.id];
            if (bytes == null ||
                bytes.length != attachment.byteLength ||
                bytes.isEmpty) {
              throw const FormatException('Snapshot attachment is incomplete.');
            }
            return ShopSnapshotAttachment(
              id: attachment.id,
              contentType: attachment.contentType,
              sha256: attachment.sha256,
              byteLength: attachment.byteLength,
              bytes: bytes,
            );
          })
          .toList(growable: false),
    );
  }
}

class AppliedShopSnapshot {
  const AppliedShopSnapshot({
    required this.snapshotId,
    required this.generation,
  });

  final String snapshotId;
  final int generation;
}

class PublishedShopSnapshot {
  const PublishedShopSnapshot({required this.generation});

  final int generation;
}

abstract interface class ShopSnapshotStore {
  Future<ShopSnapshotDocument> exportShop(String shopId);

  Future<void> applyShop(
    ShopSnapshotDocument snapshot, {
    required String snapshotId,
  });

  Future<AppliedShopSnapshot?> lastApplied(String shopId);

  Future<void> markApplied(String shopId, String snapshotId, int generation);

  Future<void> eraseShop(String shopId);
}
