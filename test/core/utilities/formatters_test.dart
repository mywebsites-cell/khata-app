import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/core/utilities/formatters.dart';
import 'package:khata_app/features/customers/domain/customer.dart';
import 'package:khata_app/features/customers/domain/customer_search.dart';
import 'package:khata_app/features/settings/domain/shop_settings.dart';

void main() {
  group('Currency and WhatsApp helpers', () {
    test('formats exact currency amounts', () {
      expect(formatCurrency(Money.parse('1500'), 'Rs.'), 'Rs. 1,500');
      expect(formatCurrency(Money.parse('250.5'), 'Rs.'), 'Rs. 250.50');
      expect(formatCurrency(Money.parse('-100'), 'Rs.'), '-Rs. 100');
    });

    test('normalizes local, 00, and + phone number formats', () {
      expect(normalizePhoneForWhatsApp('0300-1234567', '92'), '923001234567');
      expect(normalizePhoneForWhatsApp('+92 300 1234567', '92'), '923001234567');
      expect(normalizePhoneForWhatsApp('00923001234567', '92'), '923001234567');
      expect(normalizePhoneForWhatsApp('3001234567', '92'), '923001234567');
    });

    test('renders WhatsApp messages with exact balances', () {
      final message = renderWhatsAppMessage(
        template: ShopSettings.defaultTemplate,
        customerName: 'Ali',
        balance: Money.parse('4500'),
        currencySymbol: 'Rs.',
      );

      expect(message, contains('Ali'));
      expect(message, contains('Rs. 4,500'));
    });

    test('builds a prefilled wa.me URI', () {
      final uri = buildWhatsAppUri(
        phone: '03001234567',
        defaultCountryCode: '92',
        message: 'Hello Ali',
      );

      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/923001234567');
      expect(uri.queryParameters['text'], 'Hello Ali');
    });
  });

  test('filters customers by name and phone case-insensitively', () {
    final now = DateTime(2026, 11, 29, 14);
    final customers = [
      Customer(
        id: '1',
        name: 'Bilal Traders',
        phone: '03001112233',
        balance: Money.parse('12.00'),
        createdAt: now,
        updatedAt: now,
      ),
      Customer(
        id: '2',
        name: 'Usman Store',
        phone: '03219998877',
        balance: Money.zero,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    expect(filterCustomers(customers, ''), hasLength(2));
    expect(filterCustomers(customers, 'bilal').single.id, '1');
    expect(filterCustomers(customers, '99988').single.id, '2');
    expect(filterCustomers(customers, 'xyz'), isEmpty);
  });
}
