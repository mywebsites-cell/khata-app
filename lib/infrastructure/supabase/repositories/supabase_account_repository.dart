import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/account/domain/account_repository.dart';
import '../supabase_error_mapper.dart';

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> ensureAccountExists(String accountId) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'account.ensure_exists',
      fallbackMessage: 'Unable to prepare the shop account.',
      defaultCategory: AppErrorCategory.database,
      action: () async {
        await _client
            .from('shops')
            .upsert(
              {'id': accountId},
              onConflict: 'id',
              ignoreDuplicates: true,
            );
      },
    );
  }
}
