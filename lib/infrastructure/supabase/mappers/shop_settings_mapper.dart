import '../../../features/settings/domain/shop_settings.dart';

class ShopSettingsMapper {
  const ShopSettingsMapper._();

  static ShopSettings fromRow(Map<String, dynamic>? row) {
    if (row == null) return const ShopSettings();
    return ShopSettings(
      shopName: _nonEmptyString(row['shop_name'], 'My Shop Khata'),
      countryCode: _nonEmptyString(row['country_code'], '92'),
      currencySymbol: _nonEmptyString(row['currency_symbol'], 'Rs.'),
      whatsappTemplate: _nonEmptyString(
        row['whatsapp_template'],
        ShopSettings.defaultTemplate,
      ),
    );
  }

  static Map<String, dynamic> toRow(ShopSettings settings) {
    return {
      'shop_name': settings.shopName,
      'country_code': settings.countryCode,
      'currency_symbol': settings.currencySymbol,
      'whatsapp_template': settings.whatsappTemplate,
    };
  }

  static String _nonEmptyString(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value;
    return fallback;
  }
}
