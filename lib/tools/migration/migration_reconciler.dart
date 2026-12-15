import 'migration_mapper.dart';
import 'migration_target.dart';
import 'migration_types.dart';

/// A single named discrepancy found while comparing source and destination.
class ReconciliationIssue {
  const ReconciliationIssue(this.category, this.message);

  final String category;
  final String message;

  @override
  String toString() => '[$category] $message';
}

/// The result of reconciling one shop's source inventory against the
/// destination database. Totals are recomputed independently from the raw
/// source rows and from the destination tables, never from the mapping code,
/// so a bug in [MigrationMapper] cannot hide a financial discrepancy.
class ReconciliationReport {
  const ReconciliationReport({
    required this.shopId,
    required this.sourceCustomerCount,
    required this.sourceEntryCount,
    required this.destinationCustomerCount,
    required this.destinationEntryCount,
    required this.sourceBalanceTotal,
    required this.destinationBalanceTotal,
    required this.sourceDueTotal,
    required this.destinationDueTotal,
    required this.sourcePaidTotal,
    required this.destinationPaidTotal,
    required this.duplicateCustomerIds,
    required this.duplicateEntryIds,
    required this.orphanedEntryIds,
    required this.missingAttachmentUrls,
    required this.issues,
  });

  final String shopId;

  final int sourceCustomerCount;
  final int sourceEntryCount;
  final int destinationCustomerCount;
  final int destinationEntryCount;

  final int sourceBalanceTotal;
  final int destinationBalanceTotal;
  final int sourceDueTotal;
  final int destinationDueTotal;
  final int sourcePaidTotal;
  final int destinationPaidTotal;

  final List<String> duplicateCustomerIds;
  final List<String> duplicateEntryIds;
  final List<String> orphanedEntryIds;
  final List<String> missingAttachmentUrls;
  final List<ReconciliationIssue> issues;

  bool get countsMatch =>
      sourceCustomerCount == destinationCustomerCount &&
      sourceEntryCount == destinationEntryCount;

  bool get balancesMatch => sourceBalanceTotal == destinationBalanceTotal;

  bool get entriesMatch =>
      sourceDueTotal == destinationDueTotal &&
      sourcePaidTotal == destinationPaidTotal;

  bool get referentialIntegrityOk => orphanedEntryIds.isEmpty;

  bool get isClean =>
      issues.isEmpty &&
      countsMatch &&
      balancesMatch &&
      entriesMatch &&
      referentialIntegrityOk &&
      duplicateCustomerIds.isEmpty &&
      duplicateEntryIds.isEmpty &&
      missingAttachmentUrls.isEmpty;

  /// Human-readable summary; used by `verify` output and the final report.
  String summarize() {
    final buffer = StringBuffer()
      ..writeln('Reconciliation for shop $shopId')
      ..writeln('  customers: source=$sourceCustomerCount '
          'dest=$destinationCustomerCount '
          '${countsMatch ? 'OK' : 'MISMATCH'}')
      ..writeln('  entries:   source=$sourceEntryCount '
          'dest=$destinationEntryCount '
          '${countsMatch ? 'OK' : 'MISMATCH'}')
      ..writeln('  balance total (minor units): source=$sourceBalanceTotal '
          'dest=$destinationBalanceTotal '
          '${balancesMatch ? 'OK' : 'MISMATCH'}')
      ..writeln('  due total (minor units): source=$sourceDueTotal '
          'dest=$destinationDueTotal '
          '${entriesMatch ? 'OK' : 'MISMATCH'}')
      ..writeln('  paid total (minor units): source=$sourcePaidTotal '
          'dest=$destinationPaidTotal '
          '${entriesMatch ? 'OK' : 'MISMATCH'}');
    if (duplicateCustomerIds.isNotEmpty) {
      buffer.writeln('  duplicate customer ids: ${duplicateCustomerIds.length}');
    }
    if (duplicateEntryIds.isNotEmpty) {
      buffer.writeln('  duplicate entry ids: ${duplicateEntryIds.length}');
    }
    if (orphanedEntryIds.isNotEmpty) {
      buffer.writeln('  orphaned entries: ${orphanedEntryIds.length}');
    }
    if (missingAttachmentUrls.isNotEmpty) {
      buffer.writeln('  missing attachments: ${missingAttachmentUrls.length}');
    }
    for (final issue in issues) {
      buffer.writeln('  ! $issue');
    }
    return buffer.toString();
  }
}

/// Compares a source [ShopMigrationPackage] to the imported destination and
/// reports any unexplained discrepancy as a cutover blocker.
class MigrationReconciler {
  const MigrationReconciler();

  ReconciliationReport reconcile(
    ShopMigrationPackage package,
    MigrationTargetDatabase target,
  ) {
    final shopId = package.shop.id;
    final issues = <ReconciliationIssue>[];

    // --- source-side integrity (independent of any mapping) -----------------
    final duplicateCustomerIds = _duplicateIds(
      package.customers.map((c) => c.id),
    );
    final duplicateEntryIds = _duplicateIds(package.entries.map((e) => e.id));

    final wrongShopCustomers = package.customers
        .where((c) => c.shopId != shopId)
        .map((c) => c.id)
        .toList();
    final wrongShopEntries = package.entries
        .where((e) => e.shopId != shopId)
        .map((e) => e.id)
        .toList();
    if (wrongShopCustomers.isNotEmpty) {
      issues.add(
        ReconciliationIssue(
          'isolation',
          '${wrongShopCustomers.length} customer(s) belong to another shop',
        ),
      );
    }
    if (wrongShopEntries.isNotEmpty) {
      issues.add(
        ReconciliationIssue(
          'isolation',
          '${wrongShopEntries.length} entry(s) belong to another shop',
        ),
      );
    }

    // Missing attachments: any referenced URL not present in the package.
    final referencedUrls = <String>{
      ...package.customers
          .map((c) => c.photoUrl)
          .whereType<String>()
          .where((url) => url.isNotEmpty),
      ...package.entries
          .map((e) => e.receiptUrl)
          .whereType<String>()
          .where((url) => url.isNotEmpty),
    };
    final missingAttachmentUrls = referencedUrls
        .where((url) => !package.attachments.containsKey(url))
        .toList()
      ..sort();

    // --- independent source totals -----------------------------------------
    var sourceBalanceTotal = 0;
    var sourceDueTotal = 0;
    var sourcePaidTotal = 0;
    for (final customer in package.customers) {
      sourceBalanceTotal += minorUnitsFromNumeric(customer.balance);
    }
    for (final entry in package.entries) {
      final amount = minorUnitsFromNumeric(entry.amount);
      if (entry.type == 'due') {
        sourceDueTotal += amount;
      } else if (entry.type == 'paid') {
        sourcePaidTotal += amount;
      } else {
        issues.add(
          ReconciliationIssue('type', 'unknown entry type: ${entry.type}'),
        );
      }
    }

    // --- destination totals -------------------------------------------------
    final destCustomerCount = _count(target, 'customers', 'shop_id', shopId);
    final destEntryCount = _count(target, 'entries', 'shop_id', shopId);
    final destBalanceTotal = _sum(
      target,
      'customers',
      'balance_minor',
      'shop_id',
      shopId,
    );
    final destDueTotal = _sumForType(target, shopId, 'due');
    final destPaidTotal = _sumForType(target, shopId, 'paid');

    // Orphaned entries: entry.customer_id with no matching customer row.
    final orphanedEntryIds = <String>[];
    final orphanRows = target.selectRows(
      'SELECT e.id FROM entries e '
      'LEFT JOIN customers c ON c.id = e.customer_id '
      'WHERE e.shop_id = ? AND c.id IS NULL',
      [shopId],
    );
    for (final row in orphanRows) {
      orphanedEntryIds.add(row['id'] as String);
    }

    return ReconciliationReport(
      shopId: shopId,
      sourceCustomerCount: package.customers.length,
      sourceEntryCount: package.entries.length,
      destinationCustomerCount: destCustomerCount,
      destinationEntryCount: destEntryCount,
      sourceBalanceTotal: sourceBalanceTotal,
      destinationBalanceTotal: destBalanceTotal,
      sourceDueTotal: sourceDueTotal,
      destinationDueTotal: destDueTotal,
      sourcePaidTotal: sourcePaidTotal,
      destinationPaidTotal: destPaidTotal,
      duplicateCustomerIds: duplicateCustomerIds,
      duplicateEntryIds: duplicateEntryIds,
      orphanedEntryIds: orphanedEntryIds,
      missingAttachmentUrls: missingAttachmentUrls,
      issues: issues,
    );
  }

  static List<String> _duplicateIds(Iterable<String> ids) {
    final seen = <String>{};
    final duplicates = <String>{};
    for (final id in ids) {
      if (!seen.add(id)) duplicates.add(id);
    }
    return duplicates.toList()..sort();
  }

  static int _count(
    MigrationTargetDatabase target,
    String table,
    String column,
    String value,
  ) {
    final rows = target.selectRows(
      'SELECT COUNT(*) AS c FROM $table WHERE $column = ?',
      [value],
    );
    return rows.first['c'] as int;
  }

  static int _sum(
    MigrationTargetDatabase target,
    String table,
    String column,
    String whereColumn,
    String value,
  ) {
    final rows = target.selectRows(
      'SELECT COALESCE(SUM($column), 0) AS s FROM $table WHERE $whereColumn = ?',
      [value],
    );
    return rows.first['s'] as int;
  }

  static int _sumForType(
    MigrationTargetDatabase target,
    String shopId,
    String type,
  ) {
    final rows = target.selectRows(
      'SELECT COALESCE(SUM(amount_minor), 0) AS s FROM entries '
      'WHERE shop_id = ? AND type = ?',
      [shopId, type],
    );
    return rows.first['s'] as int;
  }
}
