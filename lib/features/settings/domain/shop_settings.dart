class ShopSettings {
  static const String defaultTemplate =
      'Assalam-o-Alaikum {name}, your total pending due is {amount}. Please clear it at your earliest convenience.';

  const ShopSettings({
    this.shopName = 'My Shop Khata',
    this.countryCode = '92',
    this.currencySymbol = 'Rs.',
    this.whatsappTemplate = defaultTemplate,
  });

  final String shopName;
  final String countryCode;
  final String currencySymbol;
  final String whatsappTemplate;

  ShopSettings copyWith({
    String? shopName,
    String? countryCode,
    String? currencySymbol,
    String? whatsappTemplate,
  }) {
    return ShopSettings(
      shopName: shopName ?? this.shopName,
      countryCode: countryCode ?? this.countryCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      whatsappTemplate: whatsappTemplate ?? this.whatsappTemplate,
    );
  }
}
