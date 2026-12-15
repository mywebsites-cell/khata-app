import 'attachment_payload.dart';

abstract interface class AttachmentRepository {
  Future<String> uploadCustomerPhoto({
    required String accountId,
    required String customerId,
    required AttachmentPayload payload,
  });

  Future<String> uploadReceipt({
    required String accountId,
    required String customerId,
    required String entryId,
    required AttachmentPayload payload,
  });
}
