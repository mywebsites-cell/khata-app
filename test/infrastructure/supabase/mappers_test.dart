import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';
import 'package:khata_app/infrastructure/supabase/mappers/customer_mapper.dart';
import 'package:khata_app/infrastructure/supabase/mappers/due_entry_mapper.dart';
import 'package:khata_app/infrastructure/supabase/mappers/shop_settings_mapper.dart';
import 'package:khata_app/features/settings/domain/shop_settings.dart';

void main() {
  group('Supabase row mappers', () {
    test('maps customer rows while preserving exact monetary values', () {
      final customer = CustomerMapper.fromRow({
        'id': 'customer-1',
        'name': 'Ali Store',
        'phone': '03001234567',
        'photo_url': 'https://example.test/customer.jpg',
        'balance': '1200.35',
        'created_at': '2026-11-29T10:00:00Z',
        'updated_at': '2026-11-29T11:00:00Z',
      });

      expect(customer.balance, Money.parse('1200.35'));
      expect(customer.photoUrl, 'https://example.test/customer.jpg');
      expect(
        CustomerMapper.toInsertRow(
          id: customer.id,
          accountId: 'account-1',
          name: customer.name,
          phone: customer.phone,
          photoUrl: customer.photoUrl,
        ),
        {
          'id': 'customer-1',
          'shop_id': 'account-1',
          'name': 'Ali Store',
          'phone': '03001234567',
          'photo_url': 'https://example.test/customer.jpg',
        },
      );
    });

    test('maps due and payment transaction rows', () {
      final due = DueEntryMapper.fromRow({
        'id': 'entry-1',
        'type': 'due',
        'amount': 10.25,
        'note': 'Goods',
        'receipt_url': null,
        'created_at': '2026-11-29T10:00:00Z',
        'created_by': 'shop@example.test',
      });
      final payment = DueEntryMapper.fromRow({
        'id': 'entry-2',
        'type': 'paid',
        'amount': '2.25',
        'note': null,
        'receipt_url': null,
        'created_at': '2026-11-29T10:00:00Z',
        'created_by': null,
      });

      expect(due.type, EntryType.due);
      expect(due.amount, Money.parse('10.25'));
      expect(due.signedDelta, Money.parse('10.25'));
      expect(payment.type, EntryType.paid);
      expect(payment.signedDelta, Money.parse('-2.25'));
      expect(
        () => DueEntryMapper.fromRow({
          'id': 'entry-invalid',
          'type': 'unknown',
          'amount': 1,
          'created_at': '2026-11-29T10:00:00Z',
        }),
        throwsFormatException,
      );
    });

    test('maps shop settings and database columns', () {
      const settings = ShopSettings(
        shopName: 'Ali Store',
        countryCode: '92',
        currencySymbol: 'Rs.',
        whatsappTemplate: 'Hello {name}',
      );

      final row = ShopSettingsMapper.toRow(settings);
      expect(row, {
        'shop_name': 'Ali Store',
        'country_code': '92',
        'currency_symbol': 'Rs.',
        'whatsapp_template': 'Hello {name}',
      });
      expect(ShopSettingsMapper.fromRow(row).shopName, 'Ali Store');
      expect(
        ShopSettingsMapper.fromRow(null).whatsappTemplate,
        ShopSettings.defaultTemplate,
      );
    });
  });
}
