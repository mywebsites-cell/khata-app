import 'package:intl/intl.dart';

import '../money.dart';

String formatCurrency(Money amount, String symbol) => amount.format(symbol);

String formatDateTime(DateTime dateTime) {
  return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
}

String normalizePhoneForWhatsApp(String rawPhone, String defaultCountryCode) {
  final trimmed = rawPhone.trim();
  final cleanCountry = defaultCountryCode.replaceAll(RegExp(r'\D'), '');

  if (trimmed.startsWith('+')) {
    return trimmed.replaceAll(RegExp(r'\D'), '');
  }

  var digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('00')) {
    return digits.substring(2);
  }
  if (digits.startsWith('0') && cleanCountry.isNotEmpty) {
    digits = digits.substring(1);
    return '$cleanCountry$digits';
  }
  if (cleanCountry.isNotEmpty &&
      !digits.startsWith(cleanCountry) &&
      digits.length <= 10) {
    return '$cleanCountry$digits';
  }
  return digits;
}

String renderWhatsAppMessage({
  required String template,
  required String customerName,
  required Money balance,
  required String currencySymbol,
}) {
  final formattedAmount = formatCurrency(balance, currencySymbol);
  return template
      .replaceAll('{name}', customerName)
      .replaceAll('{amount}', formattedAmount);
}

Uri buildWhatsAppUri({
  required String phone,
  required String defaultCountryCode,
  required String message,
}) {
  final normalizedPhone = normalizePhoneForWhatsApp(phone, defaultCountryCode);
  return Uri.https('wa.me', '/$normalizedPhone', {'text': message});
}
