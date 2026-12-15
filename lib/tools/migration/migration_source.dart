import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'migration_types.dart';

/// Read-only access to the source Khata data (Supabase).
abstract class MigrationSource {
  /// Lists every shop the operator is authorized to migrate.
  Future<List<ShopSource>> listShops();

  /// Loads the full inventory (shop, customers, entries, attachments) for one
  /// shop. Implementations may page internally.
  Future<ShopInventory> loadInventory(String shopId);

  /// Whether this source is read-only and safe for `inspect`/`dry-run`.
  bool get isReadOnly;
}

/// A [MigrationSource] that reads directly from Supabase PostgREST and Storage
/// using a service-role key. The service-role key must never be shipped in the
/// mobile app or committed to source control; it is supplied to the CLI via
/// environment variables.
class SupabaseMigrationSource implements MigrationSource {
  SupabaseMigrationSource({
    required String url,
    required String serviceRoleKey,
    HttpClient? httpClient,
    this.pageSize = 1000,
  }) : _baseUrl = url.replaceAll(RegExp(r'/+$'), ''),
       _serviceRoleKey = serviceRoleKey,
       _http = httpClient ?? HttpClient() {
    if (pageSize <= 0) {
      throw ArgumentError.value(pageSize, 'pageSize', 'Must be positive.');
    }
  }

  final String _baseUrl;
  final String _serviceRoleKey;
  final HttpClient _http;
  final int pageSize;

  static const _restPath = '/rest/v1';

  @override
  bool get isReadOnly => true;

  Map<String, String> get _headers => {
    'apikey': _serviceRoleKey,
    'Authorization': 'Bearer $_serviceRoleKey',
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  @override
  Future<List<ShopSource>> listShops() async {
    final rows = await _getJson('$_restPath/shops', query: {
      'select': '*',
      'order': 'id.asc',
    });
    return rows
        .map((row) => ShopSource.fromJson(_asStringMap(row)))
        .toList();
  }

  @override
  Future<ShopInventory> loadInventory(String shopId) async {
    final shops = await _getJson('$_restPath/shops', query: {
      'id': 'eq.$shopId',
      'select': '*',
      'limit': '1',
    });
    if (shops.isEmpty) {
      throw StateError('Shop $shopId not found in source');
    }
    final shop = ShopSource.fromJson(_asStringMap(shops.first));

    final customers = <CustomerSource>[];
    final entries = <EntrySource>[];
    final attachmentUrls = <String>[];

    await _forEachPage(
      path: '$_restPath/customers',
      where: {'shop_id': 'eq.$shopId'},
      onPage: (rows) {
        for (final row in rows) {
          final customer = CustomerSource.fromJson(_asStringMap(row));
          customers.add(customer);
          final photo = customer.photoUrl;
          if (photo != null && photo.isNotEmpty) attachmentUrls.add(photo);
        }
      },
    );

    await _forEachPage(
      path: '$_restPath/entries',
      where: {'shop_id': 'eq.$shopId'},
      onPage: (rows) {
        for (final row in rows) {
          final entry = EntrySource.fromJson(_asStringMap(row));
          entries.add(entry);
          final receipt = entry.receiptUrl;
          if (receipt != null && receipt.isNotEmpty) {
            attachmentUrls.add(receipt);
          }
        }
      },
    );

    final attachments = <String, AttachmentSource>{};
    for (final url in attachmentUrls.toSet()) {
      final bytes = await _downloadAttachment(url);
      final digest = sha256.convert(bytes).toString();
      attachments[url] = AttachmentSource(
        key: url,
        sha256: digest,
        bytes: bytes,
      );
    }

    return ShopInventory(
      shop: shop,
      customers: customers,
      entries: entries,
      attachments: attachments,
    );
  }

  Future<void> _forEachPage({
    required String path,
    required Map<String, String> where,
    required void Function(List<Map<String, Object?>> rows) onPage,
  }) async {
    var offset = 0;
    while (true) {
      final rows = await _getJson(path, query: {
        ...where,
        'select': '*',
        'order': 'id.asc',
        'limit': '$pageSize',
        'offset': '$offset',
      });
      onPage(rows);
      if (rows.length < pageSize) return;
      offset += pageSize;
    }
  }

  Future<List<Map<String, Object?>>> _getJson(
    String path, {
    required Map<String, String> query,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl$path?${_encodeQuery(query)}',
    );
    final request = await _http.getUrl(uri);
    _headers.forEach(request.headers.set);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'GET $path failed (${response.statusCode}): $body',
        uri: uri,
      );
    }
    if (body.trim().isEmpty) return const [];
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw FormatException('Expected a JSON array from $path');
    }
    return decoded.cast<Map>().map(_asStringMap).toList();
  }

  Future<List<int>> _downloadAttachment(String url) async {
    final uri = Uri.parse(url);
    if (uri.hasScheme && uri.host.isNotEmpty) {
      final request = await _http.getUrl(uri);
      _headers.forEach(request.headers.set);
      final response = await request.close();
      final builder = BytesBuilder(copy: false);
      await response.forEach(builder.add);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Attachment download failed (${response.statusCode}): $url',
          uri: uri,
        );
      }
      return builder.takeBytes();
    }
    // Relative storage path: resolve against the storage object endpoint.
    final objectPath = url.startsWith('/') ? url : '/$url';
    final request = await _http.getUrl(
      Uri.parse('$_baseUrl/storage/v1/object$objectPath'),
    );
    _headers.forEach(request.headers.set);
    final response = await request.close();
    final builder = BytesBuilder(copy: false);
    await response.forEach(builder.add);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Attachment download failed (${response.statusCode}): $url',
        uri: uri,
      );
    }
    return builder.takeBytes();
  }

  static Map<String, Object?> _asStringMap(Object? value) {
    if (value is! Map) return const {};
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static String _encodeQuery(Map<String, String> query) {
    return query.entries
        .map((entry) => '${Uri.encodeQueryComponent(entry.key)}='
            '${Uri.encodeQueryComponent(entry.value)}')
        .join('&');
  }
}

/// A fully in-memory source used by tests and by the `dry-run`/`verify` paths
/// when no live source is available.
class InMemoryMigrationSource implements MigrationSource {
  InMemoryMigrationSource(this._inventories);

  final Map<String, ShopInventory> _inventories;

  @override
  bool get isReadOnly => true;

  @override
  Future<List<ShopSource>> listShops() async {
    final shops = _inventories.values.map((inventory) => inventory.shop).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return shops;
  }

  @override
  Future<ShopInventory> loadInventory(String shopId) async {
    final inventory = _inventories[shopId];
    if (inventory == null) {
      throw StateError('Shop $shopId not found in source');
    }
    return inventory;
  }
}
