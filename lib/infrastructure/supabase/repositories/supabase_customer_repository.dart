import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/account/domain/account_repository.dart';
import '../../../features/attachments/domain/attachment_payload.dart';
import '../../../features/attachments/domain/attachment_repository.dart';
import '../../../features/customers/domain/customer.dart';
import '../../../features/customers/domain/customer_repository.dart';
import '../mappers/customer_mapper.dart';
import '../supabase_error_mapper.dart';

class SupabaseCustomerRepository implements CustomerRepository {
  SupabaseCustomerRepository({
    required SupabaseClient client,
    required AccountRepository accountRepository,
    required AttachmentRepository attachmentRepository,
  }) : _client = client,
       _accountRepository = accountRepository,
       _attachmentRepository = attachmentRepository;

  final SupabaseClient _client;
  final AccountRepository _accountRepository;
  final AttachmentRepository _attachmentRepository;

  @override
  Stream<List<Customer>> watchCustomers(String accountId) {
    return SupabaseErrorMapper.protectStream(
      operation: 'customers.watch',
      fallbackMessage: 'Unable to load customers. Please try again.',
      stream: _client
          .from('customers')
          .stream(primaryKey: ['id'])
          .eq('shop_id', accountId)
          .order('updated_at', ascending: false)
          .map((rows) => rows.map(CustomerMapper.fromRow).toList()),
    );
  }

  @override
  Stream<Customer?> watchCustomer(String accountId, String customerId) {
    return SupabaseErrorMapper.protectStream(
      operation: 'customers.watch_one',
      fallbackMessage: 'Unable to load this customer. Please try again.',
      stream: _client
          .from('customers')
          .stream(primaryKey: ['id'])
          .eq('shop_id', accountId)
          .eq('id', customerId)
          .map(
            (rows) => rows.isEmpty ? null : CustomerMapper.fromRow(rows.first),
          ),
    );
  }

  @override
  Future<String> saveCustomer({
    required String accountId,
    String? customerId,
    required String name,
    required String phone,
    AttachmentPayload? photo,
    String? existingPhotoUrl,
  }) {
    return SupabaseErrorMapper.protect<String>(
      operation: 'customers.save',
      fallbackMessage: 'Failed to save customer. Please try again.',
      defaultCategory: AppErrorCategory.database,
      action: () async {
        await _accountRepository.ensureAccountExists(accountId);

        final isNew = customerId == null;
        final id = customerId ?? _generateUuid();
        var photoUrl = existingPhotoUrl;
        if (photo != null) {
          photoUrl = await _attachmentRepository.uploadCustomerPhoto(
            accountId: accountId,
            customerId: id,
            payload: photo,
          );
        }

        if (isNew) {
          await _client
              .from('customers')
              .insert(
                CustomerMapper.toInsertRow(
                  id: id,
                  accountId: accountId,
                  name: name,
                  phone: phone,
                  photoUrl: photoUrl,
                ),
              );
        } else {
          await _client
              .from('customers')
              .update(
                CustomerMapper.toUpdateRow(
                  name: name,
                  phone: phone,
                  photoUrl: photoUrl,
                  updatedAt: DateTime.now().toUtc().toIso8601String(),
                ),
              )
              .eq('id', id)
              .eq('shop_id', accountId);
        }

        return id;
      },
    );
  }

  String _generateUuid() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static final _secureRandom = math.Random.secure();
}
