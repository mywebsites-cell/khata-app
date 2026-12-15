import '../../../core/money.dart';
import '../../attachments/domain/attachment_payload.dart';
import 'due_entry.dart';

abstract interface class TransactionRepository {
  Stream<List<DueEntry>> watchEntries(String accountId, String customerId);

  Future<void> recordEntry({
    required String accountId,
    required String customerId,
    required EntryType type,
    required Money amount,
    String? note,
    AttachmentPayload? receipt,
    String? createdBy,
  });

  Future<void> deleteEntry({
    required String accountId,
    required DueEntry entry,
  });
}
