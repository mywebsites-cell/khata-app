import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'migration_types.dart';

/// Serializes a shop inventory to/from a directory on disk.
///
/// The on-disk layout is:
///
/// ```
/// <packageDir>/
///   manifest.json          # schema version, source, created_at, shop ids
///   <shopId>.json          # ShopMigrationPackage for each shop
///   SHA256SUMS             # hex sha256 of every file except itself
/// ```
///
/// The checksum file lets `verify` detect a truncated or tampered package
/// before anything is imported.
class MigrationPackageCodec {
  const MigrationPackageCodec();

  static const int currentVersion = 1;

  Future<void> write(
    Directory packageDir,
    List<ShopMigrationPackage> shops, {
    required String sourceDescription,
  }) async {
    await packageDir.create(recursive: true);
    final manifest = <String, Object?>{
      'schema_version': currentVersion,
      'source': sourceDescription,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'shops': shops.map((shop) => shop.shop.id).toList(),
    };
    await _writeFile(
      File('${packageDir.path}${Platform.pathSeparator}manifest.json'),
      jsonEncode(manifest),
    );
    for (final shop in shops) {
      await _writeFile(
        File('${packageDir.path}${Platform.pathSeparator}${shop.shop.id}.json'),
        jsonEncode(shop.toJson()),
      );
    }
    await _writeChecksums(packageDir);
  }

  Future<Map<String, ShopMigrationPackage>> read(
    Directory packageDir,
  ) async {
    await verifyIntegrity(packageDir);
    final manifestFile = File(
      '${packageDir.path}${Platform.pathSeparator}manifest.json',
    );
    final manifest =
        jsonDecode(await manifestFile.readAsString()) as Map<String, Object?>;
    final version = manifest['schema_version'];
    if (version != currentVersion) {
      throw FormatException(
        'Unsupported migration package version: $version',
      );
    }
    final shopIds = (manifest['shops'] as List).cast<String>();
    final result = <String, ShopMigrationPackage>{};
    for (final shopId in shopIds) {
      final file = File(
        '${packageDir.path}${Platform.pathSeparator}$shopId.json',
      );
      final json = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      result[shopId] = ShopMigrationPackage.fromJson(json);
    }
    return result;
  }

  Future<void> verifyIntegrity(Directory packageDir) async {
    final checksumsFile = File(
      '${packageDir.path}${Platform.pathSeparator}SHA256SUMS',
    );
    if (!await checksumsFile.exists()) {
      throw const FileSystemException('SHA256SUMS missing from package');
    }
    final lines = await checksumsFile.readAsLines();
    final expected = <String, String>{};
    for (final line in lines) {
      final parts = line.split(RegExp(r'\s+'));
      if (parts.length < 2) continue;
      expected[parts[1]] = parts[0].toLowerCase();
    }
    final files = await packageDir
        .list()
        .where((entity) => entity is File)
        .map((entity) => entity as File)
        .toList();
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      if (name == 'SHA256SUMS') continue;
      if (!expected.containsKey(name)) {
        throw FileSystemException('Unexpected file in package: $name');
      }
      final digest = await _sha256File(file);
      if (digest != expected[name]) {
        throw FileSystemException('Checksum mismatch for $name');
      }
    }
    for (final name in expected.keys) {
      final exists = await File(
        '${packageDir.path}${Platform.pathSeparator}$name',
      ).exists();
      if (!exists) {
        throw FileSystemException('Missing file from package: $name');
      }
    }
  }

  Future<void> _writeChecksums(Directory packageDir) async {
    final files = await packageDir
        .list()
        .where((entity) => entity is File)
        .map((entity) => entity as File)
        .toList();
    final lines = <String>[];
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      if (name == 'SHA256SUMS') continue;
      lines.add('${await _sha256File(file)}  $name');
    }
    lines.sort();
    await _writeFile(
      File('${packageDir.path}${Platform.pathSeparator}SHA256SUMS'),
      '${lines.join('\n')}\n',
    );
  }

  static Future<String> _sha256File(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static Future<void> _writeFile(File file, String contents) async {
    await file.writeAsString(contents, flush: true);
  }
}
