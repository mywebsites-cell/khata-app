import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../../features/account/domain/shop_bootstrap_service.dart';
import '../../features/customers/domain/customer.dart';
import 'mappers/customer_mapper.dart';
import 'mappers/due_entry_mapper.dart';
import 'mappers/shop_settings_mapper.dart';
import 'supabase_error_mapper.dart';

class SupabaseShopBootstrapRemoteDataSource
    implements ShopBootstrapRemoteDataSource {
  SupabaseShopBootstrapRemoteDataSource(this._client);

  static const _bucket = 'photos';

  final SupabaseClient _client;

  @override
  Future<ShopSettingsSnapshot?> fetchSettings(String accountId) {
    return SupabaseErrorMapper.protect<ShopSettingsSnapshot?>(
      operation: 'bootstrap.settings',
      fallbackMessage: 'Unable to import shop settings.',
      action: () async {
        final row = await _client
            .from('shops')
            .select()
            .eq('id', accountId)
            .maybeSingle();
        if (row == null) return null;
        final updatedAt = DateTime.tryParse(row['updated_at'] as String? ?? '');
        if (updatedAt == null) {
          throw const FormatException('Invalid remote shop timestamp.');
        }
        return ShopSettingsSnapshot(
          settings: ShopSettingsMapper.fromRow(row),
          updatedAt: updatedAt.toUtc(),
        );
      },
    );
  }

  @override
  Future<List<Customer>> fetchCustomersPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  }) {
    return SupabaseErrorMapper.protect<List<Customer>>(
      operation: 'bootstrap.customers',
      fallbackMessage: 'Unable to import customer records.',
      action: () async {
        var query = _client.from('customers').select().eq('shop_id', accountId);
        if (afterId != null) query = query.gt('id', afterId);
        final rows = await query.order('id').limit(pageSize);
        if (rows.any((row) => row['shop_id'] != accountId)) {
          throw const FormatException('Invalid remote customer account.');
        }
        return rows.map(CustomerMapper.fromRow).toList(growable: false);
      },
    );
  }

  @override
  Future<List<BootstrapEntry>> fetchEntriesPage({
    required String accountId,
    required String? afterId,
    required int pageSize,
  }) {
    return SupabaseErrorMapper.protect<List<BootstrapEntry>>(
      operation: 'bootstrap.entries',
      fallbackMessage: 'Unable to import transaction records.',
      action: () async {
        var query = _client.from('entries').select().eq('shop_id', accountId);
        if (afterId != null) query = query.gt('id', afterId);
        final rows = await query.order('id').limit(pageSize);
        return rows
            .map((row) {
              if (row['shop_id'] != accountId) {
                throw const FormatException('Invalid remote entry account.');
              }
              final customerId = row['customer_id'];
              if (customerId is! String || customerId.isEmpty) {
                throw const FormatException(
                  'Invalid remote transaction relationship.',
                );
              }
              return BootstrapEntry(
                customerId: customerId,
                entry: DueEntryMapper.fromRow(row),
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<Uint8List> downloadAttachment(String publicUrl) {
    return SupabaseErrorMapper.protect<Uint8List>(
      operation: 'bootstrap.attachment',
      fallbackMessage: 'Unable to import an existing image.',
      defaultCategory: AppErrorCategory.storage,
      action: () async {
        final uri = Uri.tryParse(publicUrl);
        final segments = uri?.pathSegments ?? const <String>[];
        final objectIndex = segments.indexOf('object');
        if (uri == null ||
            !uri.hasScheme ||
            objectIndex < 0 ||
            segments.length <= objectIndex + 3 ||
            segments[objectIndex + 1] != 'public' ||
            segments[objectIndex + 2] != _bucket) {
          throw const AppException(
            AppErrorCategory.storage,
            'An existing image reference is invalid.',
          );
        }
        final objectPath = segments.skip(objectIndex + 3).join('/');
        if (objectPath.isEmpty) {
          throw const AppException(
            AppErrorCategory.storage,
            'An existing image reference is invalid.',
          );
        }
        return _client.storage.from(_bucket).download(objectPath);
      },
    );
  }
}
