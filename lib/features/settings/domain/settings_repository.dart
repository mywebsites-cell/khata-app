import 'shop_settings.dart';

abstract interface class SettingsRepository {
  Stream<ShopSettings> watchSettings(String accountId);

  Future<void> updateSettings(String accountId, ShopSettings settings);
}
