/// Pure-Dart data model for the Khata migration tool.
///
/// These types model the *source* Supabase records (shops, customers, entries,
/// storage attachments) and the migration *package* that is produced from
/// them. The package is the transportable, offline artifact that the `import`
/// mode turns into a local SQLite database.
library;

import 'dart:convert';

/// A single Supabase shop row.
class ShopSource {
  const ShopSource({
    required this.id,
    required this.shopName,
    required this.countryCode,
    required this.currencySymbol,
    required this.whatsappTemplate,
    required this.updatedAt,
  });

  final String id;
  final String shopName;
  final String countryCode;
  final String currencySymbol;
  final String whatsappTemplate;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'shop_name': shopName,
    'country_code': countryCode,
    'currency_symbol': currencySymbol,
    'whatsapp_template': whatsappTemplate,
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  static ShopSource fromJson(Map<String, Object?> json) => ShopSource(
    id: json['id'] as String,
    shopName: json['shop_name'] as String,
    countryCode: json['country_code'] as String? ?? '92',
    currencySymbol: json['currency_symbol'] as String? ?? 'Rs.',
    whatsappTemplate:
        json['whatsapp_template'] as String? ??
        'Assalam-o-Alaikum {name}, your total pending due is {amount}. '
        'Please clear it at your earliest convenience.',
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );
}

/// A single Supabase customer row. Financial amounts are kept as exact
/// decimal strings so precision is never lost to floating point.
class CustomerSource {
  const CustomerSource({
    required this.id,
    required this.shopId,
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.balance,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String name;
  final String phone;
  final String? photoUrl;
  final String balance;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'shop_id': shopId,
    'name': name,
    'phone': phone,
    'photo_url': photoUrl,
    'balance': balance,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  static CustomerSource fromJson(Map<String, Object?> json) => CustomerSource(
    id: json['id'] as String,
    shopId: json['shop_id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String? ?? '',
    photoUrl: json['photo_url'] as String?,
    balance: _exactString(json['balance']),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );
}

/// A single Supabase entry (due/payment) row.
class EntrySource {
  const EntrySource({
    required this.id,
    required this.shopId,
    required this.customerId,
    required this.type,
    required this.amount,
    required this.note,
    required this.receiptUrl,
    required this.createdAt,
    required this.createdBy,
  });

  final String id;
  final String shopId;
  final String customerId;
  final String type;
  final String amount;
  final String? note;
  final String? receiptUrl;
  final DateTime createdAt;
  final String? createdBy;

  Map<String, Object?> toJson() => {
    'id': id,
    'shop_id': shopId,
    'customer_id': customerId,
    'type': type,
    'amount': amount,
    'note': note,
    'receipt_url': receiptUrl,
    'created_at': createdAt.toUtc().toIso8601String(),
    'created_by': createdBy,
  };

  static EntrySource fromJson(Map<String, Object?> json) => EntrySource(
    id: json['id'] as String,
    shopId: json['shop_id'] as String,
    customerId: json['customer_id'] as String,
    type: json['type'] as String,
    amount: _exactString(json['amount']),
    note: json['note'] as String?,
    receiptUrl: json['receipt_url'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    createdBy: json['created_by'] as String?,
  );
}

/// A storage object (customer photo or entry receipt) downloaded from
/// Supabase Storage.
class AttachmentSource {
  const AttachmentSource({required this.key, required this.sha256, required this.bytes});

  final String key;
  final String sha256;
  final List<int> bytes;

  int get byteLength => bytes.length;
}

/// A complete read-only inventory of one shop's source data.
class ShopInventory {
  const ShopInventory({
    required this.shop,
    required this.customers,
    required this.entries,
    required this.attachments,
  });

  final ShopSource shop;
  final List<CustomerSource> customers;
  final List<EntrySource> entries;
  final Map<String, AttachmentSource> attachments;

  int get customerCount => customers.length;
  int get entryCount => entries.length;
}

/// The transportable migration package for a single shop.
class ShopMigrationPackage {
  const ShopMigrationPackage({
    required this.shop,
    required this.customers,
    required this.entries,
    required this.attachments,
  });

  final ShopSource shop;
  final List<CustomerSource> customers;
  final List<EntrySource> entries;
  final Map<String, AttachmentSource> attachments;

  Map<String, Object?> toJson() => {
    'shop': shop.toJson(),
    'customers': customers.map((c) => c.toJson()).toList(),
    'entries': entries.map((e) => e.toJson()).toList(),
    'attachments': {
      for (final entry in attachments.entries)
        entry.key: {
          'sha256': entry.value.sha256,
          'base64': base64Encode(entry.value.bytes),
        },
    },
  };

  static ShopMigrationPackage fromJson(Map<String, Object?> json) {
    final attachments = <String, AttachmentSource>{};
    final rawAttachments = json['attachments'];
    if (rawAttachments is Map) {
      for (final entry in rawAttachments.entries) {
        final value = entry.value as Map;
        attachments[entry.key as String] = AttachmentSource(
          key: entry.key as String,
          sha256: value['sha256'] as String,
          bytes: base64Decode(value['base64'] as String),
        );
      }
    }
    return ShopMigrationPackage(
      shop: ShopSource.fromJson(json['shop'] as Map<String, Object?>),
      customers:
          (json['customers'] as List)
              .map((c) => CustomerSource.fromJson((c as Map).cast<String, Object?>()))
              .toList(),
      entries:
          (json['entries'] as List)
              .map((e) => EntrySource.fromJson((e as Map).cast<String, Object?>()))
              .toList(),
      attachments: attachments,
    );
  }
}

/// Returns an exact decimal string for a value that may arrive either as a
/// JSON number (Supabase numeric column) or as a pre-serialized string (from a
/// migration package). Strings are returned unchanged; numbers use their
/// shortest round-trippable representation.
String _exactString(Object? value) {
  if (value == null) return '0';
  if (value is String) return value;
  if (value is num) return value.toString();
  return value.toString();
}
