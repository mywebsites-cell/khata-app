import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/money.dart';

void main() {
  group('Money', () {
    test('parses and formats values without floating-point arithmetic', () {
      expect(Money.parse('1500').toDatabaseString(), '1500.00');
      expect(Money.parse('250.5').toDatabaseString(), '250.50');
      expect(Money.parse('-100').format('Rs.'), '-Rs. 100');
      expect(Money.parse('1500').format('Rs.'), 'Rs. 1,500');
      expect(Money.parse('250.50').format('Rs.'), 'Rs. 250.50');
    });

    test('rounds excess decimal places to the nearest minor unit', () {
      expect(Money.parse('1.234').toDatabaseString(), '1.23');
      expect(Money.parse('1.235').toDatabaseString(), '1.24');
      expect(Money.parse('-1.235').toDatabaseString(), '-1.24');
    });

    test('rejects invalid and out-of-range values', () {
      expect(Money.tryParse('not-money'), isNull);
      expect(
        Money.parse('999999999999.99').toDatabaseString(),
        '999999999999.99',
      );
      expect(Money.tryParse('1000000000000.00'), isNull);
      expect(() => Money.parse('not-money'), throwsFormatException);
    });
  });
}
