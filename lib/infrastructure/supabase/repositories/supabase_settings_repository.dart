import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/settings/domain/settings_repository.dart';
import '../../../features/settings/domain/shop_settings.dart';
import '../mappers/shop_settings_mapper.dart';
import '../supabase_error_mapper.dart';

class SupabaseSettingsRepository implements SettingsRepository {
  SupabaseSettingsRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<ShopSettings> watchSettings(String accountId) {
    return SupabaseErrorMapper.protectStream(
      operation: 'settings.watch',
      fallbackMessage: 'Unable to load shop settings. Please try again.',
      stream: _client
          .from('shops')
          .stream(primaryKey: ['id'])
          .eq('id', accountId)
          .map(
            (rows) =>
                ShopSettingsMapper.fromRow(rows.isEmpty ? null : rows.first),
          ),
    );
  }

  @override
  Future<void> updateSettings(String accountId, ShopSettings settings) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'settings.update',
      fallbackMessage: 'Failed to save settings. Please try again.',
      defaultCategory: AppErrorCategory.database,
      action: () async {
        await _client.from('shops').upsert({
          'id': accountId,
          ...ShopSettingsMapper.toRow(settings),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      },
    );
  }
}
