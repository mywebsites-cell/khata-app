import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Request, Response;
import 'package:http/testing.dart';
import 'package:khata_app/core/errors/app_exception.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/features/attachments/domain/attachment_payload.dart';
import 'package:khata_app/features/settings/domain/shop_settings.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_account_repository.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_attachment_repository.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_auth_repository.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_customer_repository.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_settings_repository.dart';
import 'package:khata_app/infrastructure/supabase/repositories/supabase_transaction_repository.dart';
import 'package:khata_app/infrastructure/supabase/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Supabase repository implementations', () {
    test('account repository upserts the existing shop row', () async {
      final requests = <Request>[];
      final client = _createClient(requests);
      addTearDown(client.dispose);

      await SupabaseAccountRepository(client).ensureAccountExists('account-1');

      expect(requests, hasLength(1));
      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/rest/v1/shops');
      expect(jsonDecode(requests.single.body), {'id': 'account-1'});
    });

    test(
      'authentication repository maps sign-in failures to app errors',
      () async {
        final requests = <Request>[];
        final client = _createClient(
          requests,
          responseFor: (request) async => Response(
            jsonEncode({
              'code': 'invalid_credentials',
              'msg': 'Invalid login credentials',
            }),
            400,
            headers: {'content-type': 'application/json'},
          ),
        );
        addTearDown(client.dispose);

        await expectLater(
          SupabaseAuthRepository(
            client,
          ).signIn(email: 'example@test.invalid', password: 'test-only-value'),
          throwsA(
            isA<AppException>().having(
              (error) => error.category,
              'category',
              AppErrorCategory.authentication,
            ),
          ),
        );
        expect(requests.single.url.path, '/auth/v1/token');
        expect(requests.single.url.queryParameters['grant_type'], 'password');
      },
    );

    test('signup confirmation redirects to the app callback', () async {
      final requests = <Request>[];
      final client = _createClient(
        requests,
        responseFor: (_) async =>
            Response('{}', 200, headers: {'content-type': 'application/json'}),
      );
      addTearDown(client.dispose);

      await SupabaseAuthRepository(client).signUp(
        email: 'example@test.invalid',
        password: 'test-only-password',
        fullName: 'Example User',
        phone: '03001234567',
      );

      expect(requests.single.url.path, '/auth/v1/signup');
      expect(
        requests.single.url.queryParameters['redirect_to'],
        'khata://auth/callback',
      );
    });

    test('password recovery redirects back to the app callback', () async {
      final requests = <Request>[];
      final client = _createClient(requests);
      addTearDown(client.dispose);

      await SupabaseAuthRepository(
        client,
      ).requestPasswordOtp(email: 'example@test.invalid');

      expect(requests.single.url.path, '/auth/v1/recover');
      expect(
        requests.single.url.queryParameters['redirect_to'],
        'khata://auth/callback',
      );
    });

    test(
      'customer repository prepares account then inserts customer fields',
      () async {
        final requests = <Request>[];
        final client = _createClient(requests);
        addTearDown(client.dispose);
        final accountRepository = SupabaseAccountRepository(client);
        final attachmentRepository = SupabaseAttachmentRepository(client);
        final repository = SupabaseCustomerRepository(
          client: client,
          accountRepository: accountRepository,
          attachmentRepository: attachmentRepository,
        );

        await repository.saveCustomer(
          accountId: 'account-1',
          name: '  Ali Store  ',
          phone: ' 03001234567 ',
        );

        expect(requests, hasLength(2));
        expect(requests[0].url.path, '/rest/v1/shops');
        expect(requests[1].method, 'POST');
        expect(requests[1].url.path, '/rest/v1/customers');
        final body = jsonDecode(requests[1].body) as Map<String, dynamic>;
        expect(body['shop_id'], 'account-1');
        expect(body['name'], 'Ali Store');
        expect(body['phone'], '03001234567');
        expect(body.containsKey('balance'), isFalse);
      },
    );

    test(
      'settings repository upserts domain settings using database columns',
      () async {
        final requests = <Request>[];
        final client = _createClient(requests);
        addTearDown(client.dispose);

        await SupabaseSettingsRepository(client).updateSettings(
          'account-1',
          const ShopSettings(
            shopName: 'Ali Store',
            countryCode: '92',
            currencySymbol: 'Rs.',
            whatsappTemplate: 'Hello {name}',
          ),
        );

        expect(requests, hasLength(1));
        expect(requests.single.method, 'POST');
        expect(requests.single.url.path, '/rest/v1/shops');
        final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
        expect(body['id'], 'account-1');
        expect(body['shop_name'], 'Ali Store');
        expect(body['whatsapp_template'], 'Hello {name}');
      },
    );

    test(
      'transaction repository sends decimal string and calls existing RPC',
      () async {
        final requests = <Request>[];
        final client = _createClient(requests);
        addTearDown(client.dispose);
        final repository = SupabaseTransactionRepository(
          client: client,
          attachmentRepository: SupabaseAttachmentRepository(client),
        );

        await repository.recordEntry(
          accountId: 'account-1',
          customerId: 'customer-1',
          type: EntryType.due,
          amount: Money.parse('12.34'),
        );

        expect(requests, hasLength(1));
        expect(requests.single.method, 'POST');
        expect(requests.single.url.path, '/rest/v1/rpc/record_entry');
        final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
        expect(body['p_customer_id'], 'customer-1');
        expect(body['p_type'], 'due');
        expect(body['p_amount'], '12.34');
      },
    );

    test('transaction deletion uses the existing delete RPC', () async {
      final requests = <Request>[];
      final client = _createClient(requests);
      addTearDown(client.dispose);
      final repository = SupabaseTransactionRepository(
        client: client,
        attachmentRepository: SupabaseAttachmentRepository(client),
      );

      await repository.deleteEntry(
        accountId: 'account-1',
        entry: DueEntry(
          id: 'entry-1',
          type: EntryType.paid,
          amount: Money.parse('1.00'),
          createdAt: DateTime.utc(2026),
        ),
      );

      expect(requests.single.url.path, '/rest/v1/rpc/delete_entry');
      expect(jsonDecode(requests.single.body), {'p_entry_id': 'entry-1'});
    });

    test(
      'attachment repository uploads bytes to existing bucket and returns URL',
      () async {
        final requests = <Request>[];
        final client = _createClient(
          requests,
          responseFor: (request) async => Response(
            jsonEncode({
              'Key': 'photos/shops/account-1/customers/customer-1/a.jpg',
            }),
            200,
            headers: {'content-type': 'application/json'},
          ),
        );
        addTearDown(client.dispose);

        final url = await SupabaseAttachmentRepository(client)
            .uploadCustomerPhoto(
              accountId: 'account-1',
              customerId: 'customer-1',
              payload: AttachmentPayload(bytes: Uint8List.fromList([1, 2, 3])),
            );

        expect(requests.single.method, 'POST');
        expect(
          requests.single.url.path,
          startsWith(
            '/storage/v1/object/photos/shops/account-1/customers/customer-1/',
          ),
        );
        expect(
          Uri.parse(url).path,
          startsWith(
            '/storage/v1/object/public/photos/shops/account-1/customers/customer-1/',
          ),
        );
      },
    );
  });

  test(
    'error mapping classifies authorization and avoids raw database details',
    () {
      final exception = SupabaseErrorMapper.map(
        const PostgrestException(
          message: 'detail containing record values',
          code: '42501',
        ),
        operation: 'customers.read',
        fallbackMessage: 'Unable to load customers.',
      );

      expect(exception.category, AppErrorCategory.authorization);
      expect(
        exception.message,
        'You do not have permission to perform this action.',
      );
      expect(exception.message, isNot(contains('record values')));
    },
  );

  test('error mapping classifies retryable auth fetch failures as network', () {
    final exception = SupabaseErrorMapper.map(
      AuthRetryableFetchException(),
      operation: 'auth.refresh',
      fallbackMessage: 'Unable to refresh the session.',
    );

    expect(exception.category, AppErrorCategory.network);
    expect(
      exception.message,
      'Network connection failed. Check your connection and try again.',
    );
  });
}

SupabaseClient _createClient(
  List<Request> requests, {
  Future<Response> Function(Request request)? responseFor,
}) {
  return SupabaseClient(
    'http://localhost:54321',
    'test-publishable-key',
    authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    httpClient: MockClient((request) async {
      requests.add(request);
      if (responseFor != null) {
        final response = await responseFor(request);
        return Response.bytes(
          response.bodyBytes,
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }
      return Response('', 204, request: request);
    }),
  );
}
