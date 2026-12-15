import '../../../core/money.dart';

/// A customer and the current net balance recorded for that customer.
class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.balance,
    required this.createdAt,
    required this.updatedAt,
    this.photoUrl,
    this.photoPath,
  });

  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final String? photoPath;
  final Money balance;
  final DateTime createdAt;
  final DateTime updatedAt;
}
