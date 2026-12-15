import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/money.dart';
import '../../../features/attachments/domain/attachment_payload.dart';
import '../../../features/attachments/domain/attachment_repository.dart';
import '../../../features/transactions/domain/due_entry.dart';
import '../../../features/transactions/domain/transaction_repository.dart';
import '../mappers/due_entry_mapper.dart';
import '../supabase_error_mapper.dart';

class SupabaseTransactionRepository implements TransactionRepository {
  SupabaseTransactionRepository({
    required SupabaseClient client,
    required AttachmentRepository attachmentRepository,
  }) : _client = client,
       _attachmentRepository = attachmentRepository;

  final SupabaseClient _client;
  final AttachmentRepository _attachmentRepository;

  @override
  Stream<List<DueEntry>> watchEntries(String accountId, String customerId) {
    return SupabaseErrorMapper.protectStream(
      operation: 'transactions.watch',
      fallbackMessage: 'Unable to load transaction history. Please try again.',
      stream: _client
          .from('entries')
          .stream(primaryKey: ['id'])
          .eq('shop_id', accountId)
          .eq('customer_id', customerId)
          .order('created_at', ascending: false)
          .map((rows) => rows.map(DueEntryMapper.fromRow).toList()),
    );
  }

  @override
  Future<void> recordEntry({
    required String accountId,
    required String customerId,
    required EntryType type,
    required Money amount,
    String? note,
    AttachmentPayload? receipt,
    String? createdBy,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'transactions.record',
      fallbackMessage: 'Failed to save record. Please try again.',
      defaultCategory: AppErrorCategory.database,
      action: () async {
        final entryId = _generateUuid();
        String? receiptUrl;
        if (receipt != null) {
          receiptUrl = await _attachmentRepository.uploadReceipt(
            accountId: accountId,
            customerId: customerId,
            entryId: entryId,
            payload: receipt,
          );
        }

        await _client.rpc(
          'record_entry',
          params: {
            'p_customer_id': customerId,
            'p_type': type.name,
            'p_amount': amount.toDatabaseString(),
            'p_note': note?.trim().isNotEmpty == true ? note!.trim() : null,
            'p_receipt_url': receiptUrl,
            'p_created_by': createdBy,
          },
        );
      },
    );
  }

  @override
  Future<void> deleteEntry({
    required String accountId,
    required DueEntry entry,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'transactions.delete',
      fallbackMessage: 'Failed to delete record. Please try again.',
      defaultCategory: AppErrorCategory.database,
      action: () async {
        await _client.rpc('delete_entry', params: {'p_entry_id': entry.id});
      },
    );
  }

  String _generateUuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
