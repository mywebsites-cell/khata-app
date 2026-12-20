import 'dart:typed_data';

import '../../features/attachments/domain/attachment_payload.dart';

abstract interface class LocalAttachmentStore {
  Future<String> saveAttachment(AttachmentPayload payload);

  Future<String> saveImportedAttachment(
    Uint8List bytes, {
    required String stableKey,
    String contentType = 'image/jpeg',
  });

  Future<void> deleteAttachment(String localPath);
}
