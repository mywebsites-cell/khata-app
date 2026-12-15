import '../../../core/money.dart';

enum EntryType {
  due,
  paid;

  String get label => this == EntryType.due ? 'Due' : 'Paid';

  static EntryType fromString(String? value) {
    return switch (value) {
      'due' => EntryType.due,
      'paid' => EntryType.paid,
      _ => throw FormatException('Invalid transaction type'),
    };
  }
}

/// A due (lent) or payment (received) ledger record.
class DueEntry {
  const DueEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
    this.note,
    this.receiptUrl,
    this.receiptPath,
    this.createdBy,
  });

  final String id;
  final EntryType type;
  final Money amount;
  final String? note;
  final String? receiptUrl;
  final String? receiptPath;
  final DateTime createdAt;
  final String? createdBy;

  Money get signedDelta => type == EntryType.due ? amount : -amount;
}
