import '../../../core/money.dart';
import '../../transactions/domain/due_entry.dart';
import 'customer.dart';

class BalanceCalculator {
  const BalanceCalculator._();

  static bool hasReceivable(Money balance) => balance.isPositive;

  static Money applyEntry(Money currentBalance, DueEntry entry) =>
      currentBalance + entry.signedDelta;

  static Money totalReceivable(Iterable<Customer> customers) {
    return customers.fold(
      Money.zero,
      (total, customer) =>
          customer.balance.isPositive ? total + customer.balance : total,
    );
  }
}
