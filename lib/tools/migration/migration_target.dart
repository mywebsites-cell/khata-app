import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'migration_mapper.dart';
import 'migration_types.dart';

/// The import target: a SQLite database whose `shops`, `customers` and
/// `entries` tables mirror the local Khata schema (`KhataDatabase` in
/// `lib/infrastructure/local_database/khata_database.dart`).
///
/// This is the operator-controlled, offline import destination used by the
/// migration CLI. It shares column names and types with the app schema so a
/// verified database can be used as the local operational store.
class MigrationTargetDatabase {
  MigrationTargetDatabase._(this._db);

  final Database _db;

  /// Opens (or creates) a file-backed target.
  factory MigrationTargetDatabase.open(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    final db = sqlite3.open(path);
    _configure(db);
    return MigrationTargetDatabase._(db);
  }

  /// Opens an in-memory target (used by tests).
  factory MigrationTargetDatabase.inMemory() {
    final db = sqlite3.openInMemory();
    _configure(db);
    return MigrationTargetDatabase._(db);
  }

  static void _configure(Database db) {
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('PRAGMA journal_mode = WAL');
  }

  void createSchema() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS shops (
        id TEXT PRIMARY KEY,
        shop_name TEXT NOT NULL DEFAULT 'My Shop Khata',
        country_code TEXT NOT NULL DEFAULT '92',
        currency_symbol TEXT NOT NULL DEFAULT 'Rs.',
        whatsapp_template TEXT NOT NULL DEFAULT '',
        updated_at_utc_micros INTEGER NOT NULL,
        revision INTEGER NOT NULL DEFAULT 1,
        has_local_changes INTEGER NOT NULL DEFAULT 0
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS customers (
        id TEXT PRIMARY KEY,
        shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        photo_url TEXT,
        photo_path TEXT,
        balance_minor INTEGER NOT NULL DEFAULT 0,
        created_at_utc_micros INTEGER NOT NULL,
        updated_at_utc_micros INTEGER NOT NULL,
        revision INTEGER NOT NULL DEFAULT 1,
        deleted_at_utc_micros INTEGER,
        has_local_changes INTEGER NOT NULL DEFAULT 0
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS entries (
        id TEXT PRIMARY KEY,
        shop_id TEXT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
        customer_id TEXT NOT NULL REFERENCES customers(id) ON DELETE RESTRICT,
        type TEXT NOT NULL CHECK (type IN ('due', 'paid')),
        amount_minor INTEGER NOT NULL,
        note TEXT,
        receipt_url TEXT,
        receipt_path TEXT,
        created_at_utc_micros INTEGER NOT NULL,
        created_by TEXT,
        revision INTEGER NOT NULL DEFAULT 1,
        deleted_at_utc_micros INTEGER,
        has_local_changes INTEGER NOT NULL DEFAULT 0
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS migration_progress (
        shop_id TEXT NOT NULL,
        entity TEXT NOT NULL,
        cursor_id TEXT,
        is_complete INTEGER NOT NULL DEFAULT 0,
        updated_at_utc_micros INTEGER NOT NULL,
        PRIMARY KEY (shop_id, entity)
      )
    ''');
  }

  void upsertShop(Map<String, Object?> row) {
    _db.execute(
      '''
      INSERT INTO shops
        (id, shop_name, country_code, currency_symbol, whatsapp_template,
         updated_at_utc_micros)
      VALUES (?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        shop_name = excluded.shop_name,
        country_code = excluded.country_code,
        currency_symbol = excluded.currency_symbol,
        whatsapp_template = excluded.whatsapp_template,
        updated_at_utc_micros = excluded.updated_at_utc_micros
      ''',
      [
        row['id'],
        row['shop_name'],
        row['country_code'],
        row['currency_symbol'],
        row['whatsapp_template'],
        row['updated_at_utc_micros'],
      ],
    );
  }

  void insertCustomer(Map<String, Object?> row) {
    _db.execute(
      '''
      INSERT INTO customers
        (id, shop_id, name, phone, photo_url, photo_path, balance_minor,
         created_at_utc_micros, updated_at_utc_micros)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        shop_id = excluded.shop_id,
        name = excluded.name,
        phone = excluded.phone,
        photo_url = excluded.photo_url,
        photo_path = excluded.photo_path,
        balance_minor = excluded.balance_minor,
        created_at_utc_micros = excluded.created_at_utc_micros,
        updated_at_utc_micros = excluded.updated_at_utc_micros
      ''',
      [
        row['id'],
        row['shop_id'],
        row['name'],
        row['phone'],
        row['photo_url'],
        null,
        row['balance_minor'],
        row['created_at_utc_micros'],
        row['updated_at_utc_micros'],
      ],
    );
  }

  void insertEntry(Map<String, Object?> row) {
    _db.execute(
      '''
      INSERT INTO entries
        (id, shop_id, customer_id, type, amount_minor, note, receipt_url,
         receipt_path, created_at_utc_micros, created_by)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(id) DO UPDATE SET
        shop_id = excluded.shop_id,
        customer_id = excluded.customer_id,
        type = excluded.type,
        amount_minor = excluded.amount_minor,
        note = excluded.note,
        receipt_url = excluded.receipt_url,
        receipt_path = excluded.receipt_path,
        created_at_utc_micros = excluded.created_at_utc_micros,
        created_by = excluded.created_by
      ''',
      [
        row['id'],
        row['shop_id'],
        row['customer_id'],
        row['type'],
        row['amount_minor'],
        row['note'],
        row['receipt_url'],
        null,
        row['created_at_utc_micros'],
        row['created_by'],
      ],
    );
  }

  int count(String table) {
    final result = _db.select('SELECT COUNT(*) AS c FROM $table');
    return result.first['c'] as int;
  }

  Map<String, int> countsByShop(String table, String shopColumn) {
    final rows = _db.select(
      'SELECT $shopColumn AS shop_id, COUNT(*) AS c FROM $table '
      'GROUP BY $shopColumn',
    );
    return {
      for (final row in rows) row['shop_id'] as String: row['c'] as int,
    };
  }

  int sumColumn(String table, String column, {String? where}) {
    final clause = where == null ? '' : ' WHERE $where';
    final result = _db.select('SELECT COALESCE(SUM($column), 0) AS s '
        'FROM $table$clause');
    return result.first['s'] as int;
  }

  List<Map<String, Object?>> selectRows(String sql, [List<Object?> params = const []]) {
    final result = _db.select(sql, params);
    return result
        .map((row) => row.map((key, value) => MapEntry(key, value)))
        .toList();
  }

  /// Executes a raw write statement (used by tests and tooling; the importer
  /// uses the typed helpers above).
  void execute(String sql, [List<Object?> params = const []]) {
    _db.execute(sql, params);
  }

  // --- migration_progress (resume) -----------------------------------------

  bool isEntityComplete(String shopId, String entity) {
    final result = _db.select(
      'SELECT is_complete FROM migration_progress WHERE shop_id = ? AND entity = ?',
      [shopId, entity],
    );
    return result.isNotEmpty && (result.first['is_complete'] as int) != 0;
  }

  String? cursorFor(String shopId, String entity) {
    final result = _db.select(
      'SELECT cursor_id FROM migration_progress WHERE shop_id = ? AND entity = ?',
      [shopId, entity],
    );
    if (result.isEmpty) return null;
    return result.first['cursor_id'] as String?;
  }

  void markProgress(
    String shopId,
    String entity, {
    String? cursorId,
    required bool isComplete,
  }) {
    _db.execute(
      '''
      INSERT INTO migration_progress
        (shop_id, entity, cursor_id, is_complete, updated_at_utc_micros)
      VALUES (?, ?, ?, ?, ?)
      ON CONFLICT(shop_id, entity) DO UPDATE SET
        cursor_id = excluded.cursor_id,
        is_complete = excluded.is_complete,
        updated_at_utc_micros = excluded.updated_at_utc_micros
      ''',
      [
        shopId,
        entity,
        cursorId,
        isComplete ? 1 : 0,
        DateTime.now().toUtc().microsecondsSinceEpoch,
      ],
    );
  }

  void dispose() {
    _db.close();
  }
}

/// Imports a [ShopMigrationPackage] into a [MigrationTargetDatabase].
///
/// The import is idempotent (every row is an upsert keyed by its stable id)
/// and resumable (progress is recorded per entity). It never deletes source
/// data and never reports partial success as full success.
class MigrationImporter {
  MigrationImporter({
    required MigrationTargetDatabase target,
    MigrationMapper mapper = const MigrationMapper(),
  }) : _target = target,
       _mapper = mapper;

  final MigrationTargetDatabase _target;
  final MigrationMapper _mapper;

  ImportResult import(ShopMigrationPackage package) {
    final shopId = package.shop.id;
    final plan = MappingPlan(
      insertedCustomers: [],
      updatedCustomers: [],
      skippedCustomers: [],
      insertedEntries: [],
      skippedEntries: [],
      errors: [],
    );

    if (!_target.isEntityComplete(shopId, 'settings')) {
      _target.upsertShop(_mapper.mapShop(package.shop));
      _target.markProgress(shopId, 'settings', isComplete: true);
    }

    if (!_target.isEntityComplete(shopId, 'customers')) {
      for (final customer in package.customers) {
        if (customer.shopId != shopId) {
          plan.errors.add('customer ${customer.id} has wrong shop_id');
          continue;
        }
        try {
          _target.insertCustomer(_mapper.mapCustomer(customer));
          plan.insertedCustomers.add(customer.id);
        } catch (error) {
          plan.errors.add('customer ${customer.id}: $error');
        }
      }
      _target.markProgress(shopId, 'customers', isComplete: true);
    } else {
      plan.skippedCustomers.addAll(package.customers.map((c) => c.id));
    }

    if (!_target.isEntityComplete(shopId, 'entries')) {
      for (final entry in package.entries) {
        if (entry.shopId != shopId) {
          plan.errors.add('entry ${entry.id} has wrong shop_id');
          continue;
        }
        try {
          _target.insertEntry(_mapper.mapEntry(entry));
          plan.insertedEntries.add(entry.id);
        } catch (error) {
          plan.errors.add('entry ${entry.id}: $error');
        }
      }
      _target.markProgress(shopId, 'entries', isComplete: true);
    } else {
      plan.skippedEntries.addAll(package.entries.map((e) => e.id));
    }

    return ImportResult(shopId: shopId, plan: plan);
  }
}

class ImportResult {
  const ImportResult({required this.shopId, required this.plan});

  final String shopId;
  final MappingPlan plan;

  bool get hasErrors => plan.hasErrors;
}
