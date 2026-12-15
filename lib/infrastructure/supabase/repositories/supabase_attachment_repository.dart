import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/attachments/domain/attachment_payload.dart';
import '../../../features/attachments/domain/attachment_repository.dart';
import '../supabase_error_mapper.dart';

class SupabaseAttachmentRepository implements AttachmentRepository {
  SupabaseAttachmentRepository(this._client);

  static const String _bucket = 'photos';

  final SupabaseClient _client;

  @override
  Future<String> uploadCustomerPhoto({
    required String accountId,
    required String customerId,
    required AttachmentPayload payload,
  }) {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    return _upload(
      operation: 'attachment.upload_customer_photo',
      path: 'shops/$accountId/customers/$customerId/$fileName',
      payload: payload,
    );
  }

  @override
  Future<String> uploadReceipt({
    required String accountId,
    required String customerId,
    required String entryId,
    required AttachmentPayload payload,
  }) {
    final fileName = '${entryId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return _upload(
      operation: 'attachment.upload_receipt',
      path: 'shops/$accountId/receipts/$customerId/$fileName',
      payload: payload,
    );
  }

  Future<String> _upload({
    required String operation,
    required String path,
    required AttachmentPayload payload,
  }) {
    return SupabaseErrorMapper.protect<String>(
      operation: operation,
      fallbackMessage: 'Unable to upload the image. Please try again.',
      defaultCategory: AppErrorCategory.storage,
      action: () async {
        final storage = _client.storage.from(_bucket);
        await storage.uploadBinary(
          path,
          payload.bytes,
          fileOptions: FileOptions(contentType: payload.contentType),
        );
        return storage.getPublicUrl(path);
      },
    );
  }
}
