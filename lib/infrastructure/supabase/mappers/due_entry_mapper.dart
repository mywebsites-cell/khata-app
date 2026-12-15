import '../../../features/transactions/domain/due_entry.dart';
import '../../../core/money.dart';

class DueEntryMapper {
  const DueEntryMapper._();

  static DueEntry fromRow(Map<String, dynamic> row) {
    return DueEntry(
      id: _requiredString(row, 'id'),
      type: EntryType.fromString(row['type'] as String?),
      amount: Money.fromDatabase(row['amount']),
      note: row['note'] as String?,
      receiptUrl: row['receipt_url'] as String?,
      createdAt: _dateTime(row['created_at']),
      createdBy: row['created_by'] as String?,
    );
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
    throw const FormatException('Missing or invalid transaction timestamp');
  }
}
