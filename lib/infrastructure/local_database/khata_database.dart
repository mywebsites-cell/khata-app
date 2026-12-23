import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../core/money.dart';

part 'khata_database.g.dart';

const maxMoneyMinorUnits = Money.maxMinorUnits;

class Shops extends Table {
  TextColumn get id => text()();
  TextColumn get shopName =>
      text().withDefault(const Constant('My Shop Khata'))();
  TextColumn get countryCode => text().withDefault(const Constant('92'))();
  TextColumn get currencySymbol => text().withDefault(const Constant('Rs.'))();
  TextColumn get whatsappTemplate => text().withDefault(
    const Constant(
      'Assalam-o-Alaikum {name}, your total pending due is {amount}. '
      'Please clear it at your earliest convenience.',
    ),
  )();
  IntColumn get updatedAtUtcMicros => integer()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  BoolColumn get hasLocalChanges =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CachedShopMemberships extends Table {
  TextColumn get userId => text()();
  TextColumn get shopId => text()();
  TextColumn get shopName => text()();
  TextColumn get role => text()();

  @override
  Set<Column<Object>> get primaryKey => {userId, shopId};

  @override
  List<String> get customConstraints => [
    "CHECK (role IN ('administrator', 'member'))",
  ];
}

@TableIndex(
  name: 'customers_shop_updated_idx',
  columns: {#shopId, #updatedAtUtcMicros},
)
@TableIndex(
  name: 'customers_id_shop_unique_idx',
  columns: {#id, #shopId},
  unique: true,
)
@DataClassName('LocalCustomer')
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  IntColumn get balanceMinor => integer().withDefault(const Constant(0))();
  IntColumn get createdAtUtcMicros => integer()();
  IntColumn get updatedAtUtcMicros => integer()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  IntColumn get deletedAtUtcMicros => integer().nullable()();
  BoolColumn get hasLocalChanges =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (balance_minor BETWEEN -99999999999999 AND 99999999999999)',
  ];
}

@TableIndex(
  name: 'entries_shop_customer_created_idx',
  columns: {#shopId, #customerId, #createdAtUtcMicros},
)
class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get customerId =>
      text().references(Customers, #id, onDelete: KeyAction.restrict)();
  TextColumn get type => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get receiptUrl => text().nullable()();
  TextColumn get receiptPath => text().nullable()();
  IntColumn get createdAtUtcMicros => integer()();
  TextColumn get createdBy => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  IntColumn get deletedAtUtcMicros => integer().nullable()();
  BoolColumn get hasLocalChanges =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('due', 'paid'))",
    'CHECK (amount_minor > 0 AND amount_minor <= 99999999999999)',
    'FOREIGN KEY (customer_id, shop_id) '
        'REFERENCES customers (id, shop_id) '
        'ON UPDATE CASCADE ON DELETE RESTRICT',
  ];
}

class BootstrapProgress extends Table {
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get entity => text()();
  TextColumn get cursorId => text().nullable()();
  BoolColumn get isComplete => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAtUtcMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {shopId, entity};
}

class LocalDeviceIdentities extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get deviceId => text().unique()();
  IntColumn get createdAtUtcMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

class DeviceSequences extends Table {
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get deviceId => text()();
  IntColumn get lastSequence => integer()();

  @override
  Set<Column<Object>> get primaryKey => {shopId, deviceId};

  @override
  List<String> get customConstraints => ['CHECK (last_sequence >= 0)'];
}

@TableIndex(
  name: 'sync_events_shop_entity_idx',
  columns: {#shopId, #entityType, #entityId},
)
@TableIndex(
  name: 'sync_events_device_sequence_idx',
  columns: {#shopId, #deviceId, #sequence},
  unique: true,
)
@DataClassName('SyncEventData')
class SyncEvents extends Table {
  TextColumn get eventId => text()();
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get eventType => text()();
  IntColumn get schemaVersion => integer()();
  TextColumn get deviceId => text()();
  TextColumn get actorId => text().nullable()();
  IntColumn get createdAtUtcMicros => integer()();
  IntColumn get sequence => integer()();
  TextColumn get payloadJson => text()();
  TextColumn get integritySha256 => text()();
  TextColumn get causationId => text().nullable()();
  TextColumn get correlationId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};

  @override
  List<String> get customConstraints => [
    "CHECK (entity_type IN ('customer', 'entry', 'shop'))",
    "CHECK (event_type IN ('customer.created', 'customer.updated', "
        "'entry.recorded', 'entry.voided', 'shop.settings_updated'))",
    'CHECK (schema_version > 0)',
    'CHECK (sequence > 0)',
    "CHECK (length(integrity_sha256) = 64)",
  ];
}

@DataClassName('SyncOutboxData')
class SyncEventOutbox extends Table {
  TextColumn get eventId =>
      text().references(SyncEvents, #eventId, onDelete: KeyAction.restrict)();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  IntColumn get lastAttemptAtUtcMicros => integer().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  IntColumn get acknowledgedAtUtcMicros => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('pending', 'sent', 'acknowledged', 'rejected', "
        "'quarantined'))",
    'CHECK (attempt_count >= 0)',
  ];
}

@DataClassName('ProcessedEventData')
class ProcessedEvents extends Table {
  TextColumn get eventId =>
      text().references(SyncEvents, #eventId, onDelete: KeyAction.restrict)();
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get outcome => text().withDefault(const Constant('applied'))();
  IntColumn get processedAtUtcMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {eventId};

  @override
  List<String> get customConstraints => [
    "CHECK (outcome IN ('applied', 'deferred', 'rejected', 'quarantined'))",
  ];
}

@DataClassName('EventAttachmentData')
class EventAttachments extends Table {
  TextColumn get eventId =>
      text().references(SyncEvents, #eventId, onDelete: KeyAction.restrict)();
  TextColumn get attachmentId => text()();
  TextColumn get contentType => text()();
  TextColumn get sha256 => text()();
  IntColumn get byteLength => integer()();
  TextColumn get localPath => text()();

  @override
  Set<Column<Object>> get primaryKey => {eventId, attachmentId};

  @override
  List<String> get customConstraints => [
    'CHECK (length(sha256) = 64)',
    'CHECK (byte_length >= 0)',
  ];
}

@DataClassName('ShopEventBaselineData')
class ShopEventBaselines extends Table {
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get baselineId => text()();
  TextColumn get source => text()();
  IntColumn get schemaVersion => integer()();
  IntColumn get createdAtUtcMicros => integer()();
  TextColumn get snapshotSha256 => text()();
  IntColumn get customerCount => integer()();
  IntColumn get entryCount => integer()();
  TextColumn get deviceSequenceVectorJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {shopId};

  @override
  List<String> get customConstraints => [
    "CHECK (source IN ('remote_import', 'local_empty'))",
    'CHECK (schema_version > 0)',
    'CHECK (length(snapshot_sha256) = 64)',
    'CHECK (customer_count >= 0 AND entry_count >= 0)',
  ];
}

class ShopSyncSnapshotStates extends Table {
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.cascade)();
  TextColumn get snapshotId => text()();
  IntColumn get generation => integer()();
  IntColumn get appliedAtUtcMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {shopId};

  @override
  List<String> get customConstraints => ['CHECK (generation > 0)'];
}

@DataClassName('EventEntityHeadData')
class EventEntityHeads extends Table {
  TextColumn get shopId =>
      text().references(Shops, #id, onDelete: KeyAction.restrict)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get deviceId => text()();
  IntColumn get sequence => integer()();
  TextColumn get eventId =>
      text().references(SyncEvents, #eventId, onDelete: KeyAction.restrict)();

  @override
  Set<Column<Object>> get primaryKey => {shopId, entityType, entityId};

  @override
  List<String> get customConstraints => ['CHECK (sequence > 0)'];
}

@DataClassName('QuarantinedEventData')
class QuarantinedEvents extends Table {
  TextColumn get quarantineId => text()();
  TextColumn get shopId => text().nullable()();
  TextColumn get sourceEventId => text().nullable()();
  TextColumn get reasonCode => text()();
  TextColumn get rawJson => text()();
  IntColumn get receivedAtUtcMicros => integer()();

  @override
  Set<Column<Object>> get primaryKey => {quarantineId};

  @override
  List<String> get customConstraints => ['CHECK (length(raw_json) <= 262144)'];
}

@DriftDatabase(
  tables: [
    Shops,
    CachedShopMemberships,
    Customers,
    Entries,
    BootstrapProgress,
    LocalDeviceIdentities,
    DeviceSequences,
    SyncEvents,
    SyncEventOutbox,
    ProcessedEvents,
    EventAttachments,
    ShopEventBaselines,
    ShopSyncSnapshotStates,
    EventEntityHeads,
    QuarantinedEvents,
  ],
)
class KhataDatabase extends _$KhataDatabase {
  KhataDatabase(super.executor);

  static Future<KhataDatabase>? _sharedDatabase;

  static Future<KhataDatabase> openShared() async {
    final existing = _sharedDatabase;
    if (existing != null) return existing;

    final opening = _open();
    _sharedDatabase = opening;
    try {
      return await opening;
    } catch (_) {
      if (identical(_sharedDatabase, opening)) _sharedDatabase = null;
      rethrow;
    }
  }

  static Future<KhataDatabase> _open() async {
    final supportDirectory = await getApplicationSupportDirectory();
    final databaseDirectory = Directory(
      path.join(supportDirectory.path, 'khata'),
    );
    await databaseDirectory.create(recursive: true);

    return KhataDatabase(
      LazyDatabase(
        () async => NativeDatabase.createInBackground(
          File(path.join(databaseDirectory.path, 'khata.sqlite')),
          setup: (database) {
            database.execute('PRAGMA foreign_keys = ON');
            database.execute('PRAGMA journal_mode = WAL');
          },
        ),
      ),
    );
  }

  static Future<void> closeShared() async {
    final current = _sharedDatabase;
    if (current == null) return;
    try {
      await (await current).close();
    } finally {
      if (identical(_sharedDatabase, current)) _sharedDatabase = null;
    }
  }

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createEventImmutabilityTriggers();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2 && to >= 2) {
        await migrator.createTable(localDeviceIdentities);
        await migrator.createTable(deviceSequences);
        await migrator.createTable(syncEvents);
        await migrator.createTable(syncEventOutbox);
        await migrator.createTable(processedEvents);
        await migrator.createTable(eventAttachments);
        await migrator.createTable(shopEventBaselines);
        await migrator.createTable(eventEntityHeads);
        await migrator.createTable(quarantinedEvents);
        await _createEventImmutabilityTriggers();
      }
      if (from < 3 && to >= 3) {
        await migrator.createTable(shopSyncSnapshotStates);
      }
      if (from < 4 && to >= 4) {
        await migrator.createTable(cachedShopMemberships);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _createEventImmutabilityTriggers() async {
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS sync_events_no_update
      BEFORE UPDATE ON sync_events
      BEGIN
        SELECT RAISE(ABORT, 'sync events are immutable');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS sync_events_no_delete
      BEFORE DELETE ON sync_events
      BEGIN
        SELECT RAISE(ABORT, 'sync events are immutable');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS quarantined_events_no_update
      BEFORE UPDATE ON quarantined_events
      BEGIN
        SELECT RAISE(ABORT, 'quarantined events are immutable');
      END
    ''');
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS quarantined_events_no_delete
      BEFORE DELETE ON quarantined_events
      BEGIN
        SELECT RAISE(ABORT, 'quarantined events are immutable');
      END
    ''');
  }

  Future<List<String>> eraseShopData(String shopId) async {
    final customers = await (select(
      this.customers,
    )..where((row) => row.shopId.equals(shopId))).get();
    final entries = await (select(
      this.entries,
    )..where((row) => row.shopId.equals(shopId))).get();
    final events = await (select(
      syncEvents,
    )..where((row) => row.shopId.equals(shopId))).get();
    final eventIds = events.map((event) => event.eventId).toList();
    final attachmentRows = eventIds.isEmpty
        ? const <EventAttachmentData>[]
        : await (select(
            eventAttachments,
          )..where((row) => row.eventId.isIn(eventIds))).get();

    final paths = <String>{
      ...customers.map((customer) => customer.photoPath).whereType<String>(),
      ...entries.map((entry) => entry.receiptPath).whereType<String>(),
      ...attachmentRows.map((attachment) => attachment.localPath),
    };

    await transaction(() async {
      await customStatement('DROP TRIGGER IF EXISTS sync_events_no_delete');
      await customStatement(
        'DROP TRIGGER IF EXISTS quarantined_events_no_delete',
      );
      if (eventIds.isNotEmpty) {
        await (delete(
          syncEventOutbox,
        )..where((row) => row.eventId.isIn(eventIds))).go();
        await (delete(
          processedEvents,
        )..where((row) => row.eventId.isIn(eventIds))).go();
        await (delete(
          eventAttachments,
        )..where((row) => row.eventId.isIn(eventIds))).go();
        await (delete(
          eventEntityHeads,
        )..where((row) => row.eventId.isIn(eventIds))).go();
        await (delete(
          quarantinedEvents,
        )..where((row) => row.sourceEventId.isIn(eventIds))).go();
      }
      await (delete(
        quarantinedEvents,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(
        eventEntityHeads,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(
        shopEventBaselines,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(
        this.entries,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(
        this.customers,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(
        syncEvents,
      )..where((row) => row.shopId.equals(shopId))).go();
      await (delete(shops)..where((row) => row.id.equals(shopId))).go();
      await _createEventImmutabilityTriggers();
    });

    return paths.toList(growable: false);
  }
}

int toUtcMicros(DateTime value) => value.toUtc().microsecondsSinceEpoch;

DateTime fromUtcMicros(int value) =>
    DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);
