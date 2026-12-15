import '../../attachments/domain/attachment_payload.dart';
import 'customer.dart';

abstract interface class CustomerRepository {
  Stream<List<Customer>> watchCustomers(String accountId);

  Stream<Customer?> watchCustomer(String accountId, String customerId);

  Future<String> saveCustomer({
    required String accountId,
    String? customerId,
    required String name,
    required String phone,
    AttachmentPayload? photo,
    String? existingPhotoUrl,
  });
}
