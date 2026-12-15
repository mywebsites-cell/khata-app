import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Request, Response;
import 'package:http/testing.dart';
import 'package:khata_app/infrastructure/supabase/supabase_shop_bootstrap_remote_data_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('bootstrap reads are shop-scoped and preserve stable IDs', () async {
    final requests = <Request>[];
    final client = _createClient(
      requests,
      responseFor: (request) async {
        if (request.url.path == '/rest/v1/shops') {
          return _jsonResponse([
            {
              'shop_name': 'Imported shop',
              'updated_at': '2026-01-01T00:00:00Z',
            },
          ]);
        }
        if (request.url.path == '/rest/v1/customers') {
          return _jsonResponse([
            {
              'id': 'customer-1',
              'shop_id': 'shop-1',
              'name': 'Ali Store',
              'phone': '03001234567',
              'balance': '12.50',
              'created_at': '2026-01-01T00:00:00Z',
              'updated_at': '2026-01-02T00:00:00Z',
              'photo_url': null,
            },
          ]);
        }
        if (request.url.path == '/rest/v1/entries') {
          return _jsonResponse([
            {
              'id': 'entry-1',
              'shop_id': 'shop-1',
              'customer_id': 'customer-1',
              'type': 'due',
              'amount': '12.50',
              'note': null,
              'receipt_url': null,
              'created_at': '2026-01-02T00:00:00Z',
              'created_by': null,
            },
          ]);
        }
        return Response('', 404);
      },
    );
    addTearDown(client.dispose);
    final source = SupabaseShopBootstrapRemoteDataSource(client);

    final settings = await source.fetchSettings('shop-1');
    final customers = await source.fetchCustomersPage(
      accountId: 'shop-1',
      afterId: null,
      pageSize: 1,
    );
    final entries = await source.fetchEntriesPage(
      accountId: 'shop-1',
      afterId: 'entry-0',
      pageSize: 1,
    );

    expect(settings?.settings.shopName, 'Imported shop');
    expect(customers.single.id, 'customer-1');
    expect(customers.single.balance.toDatabaseString(), '12.50');
    expect(entries.single.customerId, 'customer-1');
    expect(entries.single.entry.id, 'entry-1');
    expect(
      requests.every(
        (request) => request.url.queryParameters.values.any(
          (value) => value.contains('shop-1'),
        ),
      ),
      isTrue,
    );
  });

  test(
    'attachment import downloads only from the photos bucket path',
    () async {
      final requests = <Request>[];
      final client = _createClient(
        requests,
        responseFor: (request) async => Response.bytes([1, 2, 3], 200),
      );
      addTearDown(client.dispose);
      final source = SupabaseShopBootstrapRemoteDataSource(client);

      final bytes = await source.downloadAttachment(
        'https://storage.example.test/storage/v1/object/public/photos/'
        'shops/shop-1/customer.jpg',
      );

      expect(bytes, [1, 2, 3]);
      expect(requests, hasLength(1));
      expect(
        requests.single.url.path,
        '/storage/v1/object/photos/shops/shop-1/customer.jpg',
      );
    },
  );
}

SupabaseClient _createClient(
  List<Request> requests, {
  required Future<Response> Function(Request request) responseFor,
}) {
  return SupabaseClient(
    'http://localhost:54321',
    'test-publishable-key',
    httpClient: MockClient((request) async {
      requests.add(request);
      final response = await responseFor(request);
      return Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );
}

Response _jsonResponse(Object body) {
  return Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json'},
  );
}
