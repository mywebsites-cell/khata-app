import 'dart:typed_data';

class AttachmentPayload {
  const AttachmentPayload({
    required this.bytes,
    this.contentType = 'image/jpeg',
  });

  final Uint8List bytes;
  final String contentType;
}
