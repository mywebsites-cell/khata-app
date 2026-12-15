import '../../../core/money.dart';
import '../../../features/customers/domain/customer.dart';

class CustomerMapper {
  const CustomerMapper._();

  static Customer fromRow(Map<String, dynamic> row) {
    return Customer(
      id: _requiredString(row, 'id'),
      name: row['name'] as String? ?? '',
      phone: row['phone'] as String? ?? '',
      photoUrl: row['photo_url'] as String?,
      balance: Money.fromDatabase(row['balance']),
      createdAt: _dateTime(row['created_at']),
      updatedAt: _dateTime(row['updated_at']),
    );
  }

  static Map<String, dynamic> toInsertRow({
    required String id,
    required String accountId,
    required String name,
    required String phone,
    required String? photoUrl,
  }) {
    return {
      'id': id,
      'shop_id': accountId,
      'name': name.trim(),
      'phone': phone.trim(),
      'photo_url': photoUrl,
    };
  }

  static Map<String, dynamic> toUpdateRow({
    required String name,
    required String phone,
    required String? photoUrl,
    required String updatedAt,
  }) {
    return {
      'name': name.trim(),
      'phone': phone.trim(),
      'photo_url': photoUrl,
      'updated_at': updatedAt,
    };
  }

  static String _requiredString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String) return value;
    throw FormatException('Missing or invalid $key field');
  }

  static DateTime _dateTime(Object? value) {
    if (value is DateTime) return value.toLocal();
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed.toLocal();
    }
    throw const FormatException('Missing or invalid customer timestamp');
  }
}
