import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/features/customers/domain/balance_calculator.dart';
import 'package:khata_app/features/customers/domain/customer.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';

void main() {
  final now = DateTime(2026, 11, 29, 14);

  test('applies due and payment deltas using exact minor units', () {
    const customerBalance = Money.zero;
    final due = DueEntry(
      id: 'due-1',
      type: EntryType.due,
      amount: Money.fromMinorUnits(105),
      createdAt: DateTime(2026, 11, 29),
    );
    final payment = DueEntry(
      id: 'payment-1',
      type: EntryType.paid,
      amount: Money.fromMinorUnits(25),
      createdAt: DateTime(2026, 11, 29),
    );

    final afterDue = BalanceCalculator.applyEntry(customerBalance, due);
    final afterPayment = BalanceCalculator.applyEntry(afterDue, payment);

    expect(afterDue, Money.parse('1.05'));
    expect(afterPayment, Money.parse('0.80'));
  });

  test('total receivable includes only positive customer balances', () {
    final customers = [
      Customer(
        id: '1',
        name: 'Ali',
        phone: '',
        balance: Money.parse('12.30'),
        createdAt: now,
        updatedAt: now,
      ),
      Customer(
        id: '2',
        name: 'Sara',
        phone: '',
        balance: Money.parse('-2.00'),
        createdAt: now,
        updatedAt: now,
      ),
      Customer(
        id: '3',
        name: 'Bilal',
        phone: '',
        balance: Money.zero,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    expect(BalanceCalculator.totalReceivable(customers), Money.parse('12.30'));
    expect(BalanceCalculator.hasReceivable(Money.parse('0.01')), isTrue);
    expect(BalanceCalculator.hasReceivable(Money.parse('-0.01')), isFalse);
  });
}
