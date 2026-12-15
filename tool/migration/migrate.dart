// Khata migration CLI.
//
// Usage (run from the project root):
//   dart run tool/migration/migrate.dart <mode> [options]
//
// Modes:
//   inspect   Read-only inventory of source shops and record counts.
//   dry-run   Simulate the full mapping/import against a throwaway in-memory
//             database and report expected inserts/updates/skips/errors.
//   export    Download the source inventory and write a protected migration
//             package (JSON + SHA256SUMS) to --out.
//   import    Read a package and write it into the local SQLite target (--db).
//   verify    Reconcile the package against the target and print a report.
//   resume    Continue an interrupted import (idempotent; skips completed
//             entities recorded in the target's migration_progress table).
//
// Live source (inspect/dry-run/export) requires these environment variables:
//   KHATA_SUPABASE_URL             e.g. https://<project>.supabase.co
//   KHATA_SUPABASE_SERVICE_ROLE_KEY  service-role key (never committed)
//
// Common options:
//   --shop-id <id>   Restrict to one shop (default: all).
//   --out <dir>      Output directory for export (required).
//   --package <dir>  Package directory for import/verify/resume (required).
//   --db <file>      Target SQLite file for import/verify/resume (required).
//   --yes            Confirm the target file may be written.
library;

import 'dart:io';

import 'package:khata_app/tools/migration/migration_package.dart';
import 'package:khata_app/tools/migration/migration_reconciler.dart';
import 'package:khata_app/tools/migration/migration_source.dart';
import 'package:khata_app/tools/migration/migration_target.dart';
import 'package:khata_app/tools/migration/migration_types.dart';

const _usage = '''
Khata migration CLI

Modes: inspect | dry-run | export | import | verify | resume

Examples:
  dart run tool/migration/migrate.dart inspect
  dart run tool/migration/migrate.dart dry-run --shop-id <id>
  dart run tool/migration/migrate.dart export --out build/migration
  dart run tool/migration/migrate.dart import --package build/migration --db build/khata.sqlite --yes
  dart run tool/migration/migrate.dart verify --package build/migration --db build/khata.sqlite
  dart run tool/migration/migrate.dart resume --package build/migration --db build/khata.sqlite --yes
''';

Future<void> main(List<String> args) async {
  final opts = _parseArgs(args);
  final mode = opts.positional.isNotEmpty ? opts.positional.first : '';

  switch (mode) {
    case 'inspect':
      await _inspect(opts);
      return;
    case 'dry-run':
      await _dryRun(opts);
      return;
    case 'export':
      await _export(opts);
      return;
    case 'import':
    case 'resume':
      await _import(opts, resume: mode == 'resume');
      return;
    case 'verify':
      await _verify(opts);
      return;
    case 'help':
    case '--help':
    case '-h':
    case '':
      stdout.write(_usage);
      return;
    default:
      stderr.writeln('Unknown mode: $mode');
      stderr.write(_usage);
      exitCode = 64;
      return;
  }
}

// ---------------------------------------------------------------------------
// Modes
// ---------------------------------------------------------------------------

Future<void> _inspect(_Options opts) async {
  final source = await _liveSource();
  final shops = await source.listShops();
  stdout.writeln('Found ${shops.length} shop(s).');
  for (final shop in shops) {
    final inventory = await source.loadInventory(shop.id);
    stdout.writeln(
      '  ${shop.id}  "${shop.shopName}"  '
      'customers=${inventory.customerCount} entries=${inventory.entryCount} '
      'attachments=${inventory.attachments.length}',
    );
  }
}

Future<void> _dryRun(_Options opts) async {
  final source = await _liveSource();
  final shops = await _selectShops(source, opts);
  for (final shop in shops) {
    final inventory = await source.loadInventory(shop.id);
    final package = ShopMigrationPackage(
      shop: inventory.shop,
      customers: inventory.customers,
      entries: inventory.entries,
      attachments: inventory.attachments,
    );
    final target = MigrationTargetDatabase.inMemory();
    target.createSchema();
    final result = MigrationImporter(target: target).import(package);
    stdout.writeln(
      'shop ${package.shop.id}: '
      'customers insert/update/skip = '
      '${result.plan.insertedCustomers.length}/'
      '${result.plan.updatedCustomers.length}/'
      '${result.plan.skippedCustomers.length}, '
      'entries insert/skip = '
      '${result.plan.insertedEntries.length}/'
      '${result.plan.skippedEntries.length}, '
      'errors = ${result.plan.errors.length}',
    );
    for (final error in result.plan.errors) {
      stderr.writeln('  ! $error');
    }
    target.dispose();
  }
}

Future<void> _export(_Options opts) async {
  final outDir = opts.flag('--out');
  if (outDir == null) {
    stderr.writeln('--out is required for export.');
    exitCode = 64;
    return;
  }
  final source = await _liveSource();
  final shops = await _selectShops(source, opts);
  final packages = <ShopMigrationPackage>[];
  for (final shop in shops) {
    final inventory = await source.loadInventory(shop.id);
    packages.add(
      ShopMigrationPackage(
        shop: inventory.shop,
        customers: inventory.customers,
        entries: inventory.entries,
        attachments: inventory.attachments,
      ),
    );
  }
  await const MigrationPackageCodec().write(
    Directory(outDir),
    packages,
    sourceDescription: 'supabase',
  );
  stdout.writeln('Exported ${packages.length} shop(s) to $outDir');
}

Future<void> _import(_Options opts, {required bool resume}) async {
  final packageDir = opts.flag('--package');
  final dbPath = opts.flag('--db');
  if (packageDir == null || dbPath == null) {
    stderr.writeln('--package and --db are required for import.');
    exitCode = 64;
    return;
  }
  if (!opts.hasFlag('--yes')) {
    stderr.writeln('Refusing to write without --yes confirmation.');
    exitCode = 64;
    return;
  }

  final packages = await const MigrationPackageCodec().read(
    Directory(packageDir),
  );
  final target = MigrationTargetDatabase.open(dbPath);
  target.createSchema();
  try {
    for (final package in packages.values) {
      if (opts.shopId != null && package.shop.id != opts.shopId) continue;
      if (resume) {
        final completed = <String>[
          if (target.isEntityComplete(package.shop.id, 'settings')) 'settings',
          if (target.isEntityComplete(package.shop.id, 'customers'))
            'customers',
          if (target.isEntityComplete(package.shop.id, 'entries')) 'entries',
        ];
        stdout.writeln(
          'shop ${package.shop.id}: already complete -> '
          '${completed.isEmpty ? '(none)' : completed.join(', ')}',
        );
      }
      final result = MigrationImporter(target: target).import(package);
      stdout.writeln(
        'shop ${package.shop.id}: customers +${result.plan.insertedCustomers.length} '
        '(skipped ${result.plan.skippedCustomers.length}), '
        'entries +${result.plan.insertedEntries.length} '
        '(skipped ${result.plan.skippedEntries.length}), '
        'errors ${result.plan.errors.length}',
      );
      for (final error in result.plan.errors) {
        stderr.writeln('  ! $error');
      }
    }
  } finally {
    target.dispose();
  }
  stdout.writeln('Import complete into $dbPath');
}

Future<void> _verify(_Options opts) async {
  final packageDir = opts.flag('--package');
  final dbPath = opts.flag('--db');
  if (packageDir == null || dbPath == null) {
    stderr.writeln('--package and --db are required for verify.');
    exitCode = 64;
    return;
  }
  final packages = await const MigrationPackageCodec().read(
    Directory(packageDir),
  );
  final target = MigrationTargetDatabase.open(dbPath);
  try {
    const reconciler = MigrationReconciler();
    var allClean = true;
    for (final package in packages.values) {
      if (opts.shopId != null && package.shop.id != opts.shopId) continue;
      final report = reconciler.reconcile(package, target);
      stdout.write(report.summarize());
      if (!report.isClean) allClean = false;
    }
    if (!allClean) {
      stdout.writeln('VERIFY: discrepancies found (cutover blocker).');
      exitCode = 1;
    } else {
      stdout.writeln('VERIFY: all shops reconciled cleanly.');
    }
  } finally {
    target.dispose();
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<MigrationSource> _liveSource() async {
  final url = Platform.environment['KHATA_SUPABASE_URL'];
  final key = Platform.environment['KHATA_SUPABASE_SERVICE_ROLE_KEY'];
  if (url == null || url.isEmpty || key == null || key.isEmpty) {
    stderr.writeln(
      'Set KHATA_SUPABASE_URL and KHATA_SUPABASE_SERVICE_ROLE_KEY to use '
      'the live source.',
    );
    exitCode = 64;
    // Return a source that throws on use rather than null; main exits first.
    throw const _CliUsageException('missing source environment');
  }
  return SupabaseMigrationSource(url: url, serviceRoleKey: key);
}

Future<List<ShopSource>> _selectShops(
  MigrationSource source,
  _Options opts,
) async {
  final shops = await source.listShops();
  if (opts.shopId == null) return shops;
  final filtered = shops.where((shop) => shop.id == opts.shopId).toList();
  if (filtered.isEmpty) {
    stderr.writeln('Shop ${opts.shopId} not found in source.');
    exitCode = 64;
  }
  return filtered;
}

class _CliUsageException implements Exception {
  const _CliUsageException(this.message);
  final String message;

  @override
  String toString() => message;
}

// ---------------------------------------------------------------------------
// Argument parsing
// ---------------------------------------------------------------------------

class _Options {
  _Options({required this.positional, required this.flags});

  final List<String> positional;
  final Map<String, String> flags;

  String? get shopId => flag('--shop-id');

  String? flag(String name) => flags[name];

  bool hasFlag(String name) => flags.containsKey(name);
}

_Options _parseArgs(List<String> args) {
  final positional = <String>[];
  final flags = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg.startsWith('--')) {
      final next = (i + 1 < args.length && !args[i + 1].startsWith('--'))
          ? args[i + 1]
          : null;
      if (next != null) {
        flags[arg] = next;
        i++;
      } else {
        flags[arg] = '';
      }
    } else if (arg.startsWith('-')) {
      flags[arg] = '';
    } else {
      positional.add(arg);
    }
  }
  return _Options(positional: positional, flags: flags);
}
