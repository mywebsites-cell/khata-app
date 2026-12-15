import 'package:intl/intl.dart';

/// Exact currency amount stored as the smallest supported unit (currently cents).
final class Money implements Comparable<Money> {
  const Money._(this.minorUnits);

  static const int minorUnitsPerUnit = 100;
  static const int maxMinorUnits = 99999999999999;
  static const Money zero = Money._(0);

  const Money.fromMinorUnits(int minorUnits) : this._(minorUnits);

  final int minorUnits;

  bool get isPositive => minorUnits > 0;
  bool get isNegative => minorUnits < 0;
  bool get isZero => minorUnits == 0;

  static Money? tryParse(String? value) {
    if (value == null) return null;
    final match = RegExp(
      r'^([+-]?)(\d*)(?:\.(\d*))?$',
    ).firstMatch(value.trim());
    if (match == null) return null;

    final wholeText = match.group(2) ?? '';
    final fraction = match.group(3) ?? '';
    if (wholeText.isEmpty && fraction.isEmpty) return null;

    try {
      final whole = BigInt.parse(wholeText.isEmpty ? '0' : wholeText);
      final centsText = fraction.padRight(2, '0');
      var magnitude =
          whole * BigInt.from(minorUnitsPerUnit) +
          BigInt.parse(centsText.substring(0, 2));
      if (fraction.length > 2 && int.parse(fraction[2]) >= 5) {
        magnitude += BigInt.one;
      }

      if (magnitude > BigInt.from(maxMinorUnits)) return null;
      final signed = match.group(1) == '-' ? -magnitude : magnitude;
      return Money._(signed.toInt());
    } on FormatException {
      return null;
    }
  }

  factory Money.parse(String value) {
    final money = tryParse(value);
    if (money == null) {
      throw FormatException('Invalid currency amount');
    }
    return money;
  }

  factory Money.fromDatabase(Object? value) {
    if (value is String || value is num) {
      final money = tryParse(value.toString());
      if (money != null) return money;
    }
    throw const FormatException('Invalid currency value from data source');
  }

  String toDatabaseString() {
    final magnitude = minorUnits.abs();
    final whole = magnitude ~/ minorUnitsPerUnit;
    final cents = (magnitude % minorUnitsPerUnit).toString().padLeft(2, '0');
    return '${minorUnits < 0 ? '-' : ''}$whole.$cents';
  }

  String format(String currencySymbol) {
    final magnitude = minorUnits.abs();
    final whole = magnitude ~/ minorUnitsPerUnit;
    final cents = magnitude % minorUnitsPerUnit;
    final groupedWhole = NumberFormat('#,##0').format(whole);
    final decimalPart = cents == 0
        ? ''
        : '.${cents.toString().padLeft(2, '0')}';
    final sign = minorUnits < 0 ? '-' : '';
    return '$sign$currencySymbol $groupedWhole$decimalPart';
  }

  Money operator +(Money other) => Money._(minorUnits + other.minorUnits);
  Money operator -(Money other) => Money._(minorUnits - other.minorUnits);
  Money operator -() => Money._(-minorUnits);

  @override
  int compareTo(Money other) => minorUnits.compareTo(other.minorUnits);

  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;
  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) =>
      other is Money && other.minorUnits == minorUnits;

  @override
  int get hashCode => minorUnits.hashCode;

  @override
  String toString() => toDatabaseString();
}
