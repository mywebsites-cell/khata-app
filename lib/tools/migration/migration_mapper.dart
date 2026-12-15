import 'migration_types.dart';

/// Converts an exact decimal string (as produced by PostgreSQL `numeric(14,2)`
/// through PostgREST JSON) into integer minor units without floating point.
///
/// The source column is constrained to at most two decimal places, so any
/// value with more than two is rejected rather than silently rounded.
int minorUnitsFromNumeric(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw FormatException('Empty numeric amount');
  }
  final negative = trimmed.startsWith('-');
  final unsigned = (negative || trimmed.startsWith('+'))
      ? trimmed.substring(1)
      : trimmed;
  final parts = unsigned.split('.');
  if (parts.length > 2) {
    throw FormatException('Invalid numeric amount: $value');
  }
  final wholeText = parts[0].isEmpty ? '0' : parts[0];
  final fraction = parts.length == 2 ? parts[1] : '';
  if (fraction.length > 2) {
    throw FormatException('Amount has more than 2 decimal places: $value');
  }
  final whole = BigInt.parse(wholeText);
  final cents = BigInt.parse(fraction.padRight(2, '0').isEmpty ? '0' : fraction.padRight(2, '0'));
  var magnitude = whole * BigInt.from(100) + cents;
  if (negative) magnitude = -magnitude;
  return magnitude.toInt();
}

/// Maps source records onto the local (Phase 2) schema representation.
///
/// This produces target rows keyed by the local table names `shops`,
/// `customers` and `entries`. The local schema stores money in integer minor
/// units and timestamps as UTC microseconds since epoch.
class MigrationMapper {
  const MigrationMapper();

  Map<String, Object?> mapShop(ShopSource shop) => {
    'id': shop.id,
    'shop_name': shop.shopName,
    'country_code': shop.countryCode,
    'currency_symbol': shop.currencySymbol,
    'whatsapp_template': shop.whatsappTemplate,
    'updated_at_utc_micros': shop.updatedAt.toUtc().microsecondsSinceEpoch,
  };

  Map<String, Object?> mapCustomer(CustomerSource customer) => {
    'id': customer.id,
    'shop_id': customer.shopId,
    'name': customer.name,
    'phone': customer.phone,
    'photo_url': customer.photoUrl,
    'balance_minor': minorUnitsFromNumeric(customer.balance),
    'created_at_utc_micros': customer.createdAt.toUtc().microsecondsSinceEpoch,
    'updated_at_utc_micros': customer.updatedAt.toUtc().microsecondsSinceEpoch,
  };

  Map<String, Object?> mapEntry(EntrySource entry) => {
    'id': entry.id,
    'shop_id': entry.shopId,
    'customer_id': entry.customerId,
    'type': entry.type,
    'amount_minor': minorUnitsFromNumeric(entry.amount),
    'note': entry.note,
    'receipt_url': entry.receiptUrl,
    'created_at_utc_micros': entry.createdAt.toUtc().microsecondsSinceEpoch,
    'created_by': entry.createdBy,
  };
}

/// A plan describing what an import would do to a target, used by `dry-run`
/// and `import` so the two share the same decision logic.
class MappingPlan {
  const MappingPlan({
    this.shopAction = TargetAction.upsert,
    required this.insertedCustomers,
    required this.updatedCustomers,
    required this.skippedCustomers,
    required this.insertedEntries,
    required this.skippedEntries,
    required this.errors,
  });

  final TargetAction shopAction;
  final List<String> insertedCustomers;
  final List<String> updatedCustomers;
  final List<String> skippedCustomers;
  final List<String> insertedEntries;
  final List<String> skippedEntries;
  final List<String> errors;

  bool get hasErrors => errors.isNotEmpty;
}

enum TargetAction { insert, upsert, skip }
