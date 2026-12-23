import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/app/app_dependencies.dart';
import 'package:khata_app/core/money.dart';
import 'package:khata_app/features/account/domain/account_repository.dart';
import 'package:khata_app/features/account/domain/shop_bootstrap_service.dart';
import 'package:khata_app/features/synchronization/domain/device_identity.dart';
import 'package:khata_app/features/synchronization/domain/device_identity_repository.dart';
import 'package:khata_app/features/synchronization/domain/event_ledger_repository.dart';
import 'package:khata_app/features/synchronization/domain/sync_event.dart';
import 'package:khata_app/features/synchronization/domain/sync_service.dart';
import 'package:khata_app/features/synchronization/domain/trusted_device.dart';
import 'package:khata_app/features/synchronization/domain/trusted_device_repository.dart';
import 'package:khata_app/features/attachments/domain/attachment_payload.dart';
import 'package:khata_app/features/attachments/domain/attachment_repository.dart';
import 'package:khata_app/features/authentication/domain/auth_identity.dart';
import 'package:khata_app/features/authentication/domain/auth_repository.dart';
import 'package:khata_app/features/authentication/domain/invitation_repository.dart';
import 'package:khata_app/features/authentication/domain/membership_repository.dart';
import 'package:khata_app/features/authentication/domain/shop_invitation.dart';
import 'package:khata_app/features/authentication/domain/shop_membership.dart';
import 'package:khata_app/features/synchronization/domain/key_exchange_repository.dart';
import 'package:khata_app/features/synchronization/domain/peer_transport.dart';
import 'package:khata_app/features/synchronization/domain/remote_coordination_service.dart';
import 'package:khata_app/features/synchronization/domain/coordination_signal.dart';
import 'package:khata_app/features/synchronization/domain/shop_key_manager.dart';
import 'package:khata_app/features/customers/domain/customer.dart';
import 'package:khata_app/features/customers/domain/customer_repository.dart';
import 'package:khata_app/features/settings/domain/settings_repository.dart';
import 'package:khata_app/features/settings/domain/shop_settings.dart';
import 'package:khata_app/features/transactions/domain/due_entry.dart';
import 'package:khata_app/features/transactions/domain/transaction_repository.dart';
import 'package:khata_app/main.dart';

void main() {
  testWidgets('authenticated customer list navigates to the ledger', (
    tester,
  ) async {
    final now = DateTime(2026, 11, 29, 14);
    final customer = Customer(
      id: 'customer-1',
      name: 'Ali Store',
      phone: '03001234567',
      balance: Money.parse('12.50'),
      createdAt: now,
      updatedAt: now,
    );
    final eventLedger = _FakeEventLedgerRepository();
    final keyExchange = _FakeKeyExchangeRepository();
    final shopKeyManager = _FakeShopKeyManager();
    final coordination = _FakeRemoteCoordinationService();
    final transportFactory = _FakePeerTransportFactory();
    final dependencies = AppDependencies(
      authRepository: _FakeAuthRepository(),
      accountRepository: _FakeAccountRepository(),
      attachmentRepository: _FakeAttachmentRepository(),
      customerRepository: _FakeCustomerRepository(customer),
      settingsRepository: _FakeSettingsRepository(),
      transactionRepository: _FakeTransactionRepository(now),
      shopBootstrapService: _FakeShopBootstrapService(),
      deviceIdentityRepository: _FakeDeviceIdentityRepository(),
      eventLedgerRepository: eventLedger,
      membershipRepository: _FakeMembershipRepository(),
      trustedDeviceRepository: _FakeTrustedDeviceRepository(),
      invitationRepository: _FakeInvitationRepository(),
      keyExchangeRepository: keyExchange,
      shopKeyManager: shopKeyManager,
      remoteCoordinationService: coordination,
      peerTransportFactory: transportFactory,
      syncServiceFactory:
          ({
            required String shopId,
            required String deviceId,
            bool isAdministrator = false,
          }) {
            return SyncService(
              shopId: shopId,
              deviceId: deviceId,
              isAdministrator: isAdministrator,
              ledger: eventLedger,
              keyManager: shopKeyManager,
              keyExchangeRepository: keyExchange,
              coordination: coordination,
              transportFactory: transportFactory,
            );
          },
    );

    await tester.pumpWidget(KhataApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('Ali Store'), findsOneWidget);
    expect(find.text('Total Receivable Dues'), findsOneWidget);

    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);
    await tester.tap(searchField);
    tester.testTextInput.enterText('A');
    await tester.pump();
    expect(tester.widget<TextField>(searchField).focusNode?.hasFocus, isTrue);
    tester.testTextInput.enterText('Ali');
    await tester.pump();
    expect(tester.widget<TextField>(searchField).focusNode?.hasFocus, isTrue);

    await tester.tap(find.text('Ali Store'));
    await tester.pumpAndSettle();

    expect(find.text('Record Payment'), findsOneWidget);
    expect(find.text('Due'), findsOneWidget);
    expect(find.text('Rs. 12.50'), findsWidgets);
  });
}

class _FakeShopBootstrapService implements ShopBootstrapService {
  @override
  Future<ShopBootstrapResult> bootstrap(String accountId) async {
    return const ShopBootstrapResult.completed();
  }
}

class _FakeDeviceIdentityRepository implements DeviceIdentityRepository {
  @override
  Future<DeviceIdentity> loadOrCreateIdentity() async {
    return const DeviceIdentity(id: 'device-1');
  }
}

class _FakeEventLedgerRepository implements EventLedgerRepository {
  @override
  Stream<void> watchEventAppends(String shopId) => const Stream<void>.empty();

  @override
  Future<int> applyDeferredEvents(String shopId) async => 0;

  @override
  Future<void> acknowledge(String shopId, String eventId) async {}

  @override
  Future<Map<String, int>> deviceSequenceCheckpoints(String shopId) async =>
      const {};

  @override
  Future<List<SyncEvent>> eventsSince(
    String shopId,
    String deviceId,
    int afterSequence, {
    int limit = 100,
  }) async {
    return const [];
  }

  @override
  Future<void> markSent(String shopId, String eventId) async {}

  @override
  Future<List<SyncEvent>> pendingEvents(
    String shopId, {
    int limit = 100,
  }) async {
    return const [];
  }

  @override
  Future<Uint8List?> readAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) async => null;

  @override
  Future<EventApplicationOutcome> receiveEventJson(
    String shopId,
    String rawEventJson,
  ) async {
    return EventApplicationOutcome.applied;
  }

  @override
  Future<void> receiveAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required String contentType,
    required Uint8List bytes,
  }) async {}
}

class _FakeMembershipRepository implements MembershipRepository {
  @override
  Future<String> createMyShop({required String shopName}) async => 'account-1';

  @override
  Future<List<ShopMember>> listMembers(String shopId) async => const [];

  @override
  Future<void> requestMemberRemoval({
    required String shopId,
    required String userId,
  }) async {}

  @override
  Future<void> acknowledgeMemberRemovalSync({
    required String shopId,
    required String deviceId,
  }) async {}

  @override
  Future<void> finalizeMemberRemoval({
    required String shopId,
    required String userId,
  }) async {}

  @override
  Future<ShopMemberAccessState> getMemberAccessState(String shopId) async =>
      ShopMemberAccessState.active;

  @override
  Future<List<ShopMembership>> listMyShops() async {
    return const [
      ShopMembership(
        shopId: 'account-1',
        shopName: 'Test Shop',
        role: ShopMembershipRole.administrator,
        status: ShopMembershipStatus.active,
      ),
    ];
  }
}

class _FakeTrustedDeviceRepository implements TrustedDeviceRepository {
  @override
  Future<void> approve({required String deviceRegistrationId}) async {}

  @override
  Future<List<TrustedDevice>> listDevices(String shopId) async => [
    TrustedDevice(
      registrationId: 'registration-1',
      ownerUserId: 'account-1',
      deviceId: 'device-1',
      status: TrustedDeviceStatus.approved,
      createdAt: DateTime.utc(2026),
    ),
  ];

  @override
  Future<String> register({
    required String shopId,
    required String deviceId,
    String? displayName,
    String? platform,
    String? appVersion,
  }) async => 'registration-1';

  @override
  Future<void> revoke({required String deviceRegistrationId}) async {}
}

class _FakeInvitationRepository implements InvitationRepository {
  @override
  Future<CreatedInvitation> createInvitation({
    required String shopId,
    int ttlMinutes = 1440,
  }) async {
    return CreatedInvitation(
      token: 'a' * 48,
      code: '123456',
      expiresAt: DateTime.now().add(const Duration(minutes: 1440)),
    );
  }

  @override
  Future<List<ShopInvitation>> listInvitations(String shopId) async => const [];

  @override
  Future<String> redeemInvitation(String token) async => 'account-1';

  @override
  Future<String> redeemInvitationByCode(String code) async => 'account-1';

  @override
  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
  }) async {}
}

class _FakeKeyExchangeRepository implements KeyExchangeRepository {
  @override
  Future<Map<String, DevicePublicKeys>> fetchApprovedDeviceKeys(
    String shopId,
  ) async => const {};

  @override
  Future<DevicePublicKeys?> fetchDevicePublicKeys({
    required String shopId,
    required String deviceId,
  }) async => null;

  @override
  Future<List<ReceivedKeyWrap>> fetchMyKeyWraps(String shopId) async =>
      const [];

  @override
  Future<void> publishKeyWrap({
    required String shopId,
    required String toDeviceId,
    required WrappedKeyMaterial material,
  }) async {}

  @override
  Future<void> submitDevicePublicKeys({
    required String shopId,
    required String deviceId,
    required DevicePublicKeys keys,
  }) async {}
}

class _FakeShopKeyManager implements ShopKeyManager {
  @override
  Future<String> currentEd25519PublicKey() async => '';

  @override
  Future<Uint8List> decryptForShop(
    String shopId,
    EncryptedPayload payload,
  ) async => Uint8List(0);

  @override
  Future<EncryptedPayload> encryptForShop(
    String shopId,
    Uint8List plaintext,
  ) async => const EncryptedPayload(nonce: '', ciphertext: '', mac: '');

  @override
  Future<DevicePublicKeys> getOrCreateDevicePublicKeys() async {
    return const DevicePublicKeys(x25519PublicKey: '', ed25519PublicKey: '');
  }

  @override
  Future<Uint8List> getOrCreateShopDataKey(String shopId) async => Uint8List(0);

  @override
  Future<Uint8List> regenerateShopDataKey(String shopId) async => Uint8List(0);

  @override
  Future<bool> hasShopDataKey(String shopId) async => false;

  @override
  Future<void> deleteShopDataKey(String shopId) async {}

  @override
  Future<String> sign(Uint8List bytes) async => '';

  @override
  Future<void> unwrapAndStoreShopDataKey({
    required String shopId,
    required WrappedKeyMaterial material,
  }) async {}

  @override
  Future<bool> verify({
    required Uint8List bytes,
    required String signatureBase64,
    required String ed25519PublicKeyBase64,
  }) async => true;

  @override
  Future<WrappedKeyMaterial> wrapShopDataKey({
    required String shopId,
    required Uint8List recipientX25519PublicKey,
  }) async {
    return const WrappedKeyMaterial(
      protocolVersion: 1,
      senderX25519PublicKey: '',
      nonce: '',
      ciphertext: '',
      mac: '',
    );
  }
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AuthIdentity?> get authStateChanges =>
      Stream.value(const AuthIdentity(id: 'account-1'));

  @override
  AuthIdentity? get currentIdentity =>
      const AuthIdentity(id: 'account-1', email: 'shop@example.test');

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> requestPasswordOtp({required String email}) async {}

  @override
  Future<void> confirmPasswordOtp({
    required String email,
    required String otp,
    required String newPassword,
  }) async {}

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {}
}

class _FakeAccountRepository implements AccountRepository {
  @override
  Future<void> ensureAccountExists(String accountId) async {}
}

class _FakeAttachmentRepository implements AttachmentRepository {
  @override
  Future<String> uploadCustomerPhoto({
    required String accountId,
    required String customerId,
    required AttachmentPayload payload,
  }) async => 'https://example.test/customer.jpg';

  @override
  Future<String> uploadReceipt({
    required String accountId,
    required String customerId,
    required String entryId,
    required AttachmentPayload payload,
  }) async => 'https://example.test/receipt.jpg';
}

class _FakeCustomerRepository implements CustomerRepository {
  _FakeCustomerRepository(this.customer);

  final Customer customer;

  @override
  Stream<Customer?> watchCustomer(String accountId, String customerId) =>
      Stream.value(customer);

  @override
  Stream<List<Customer>> watchCustomers(String accountId) =>
      Stream.value([customer]);

  @override
  Future<String> saveCustomer({
    required String accountId,
    String? customerId,
    required String name,
    required String phone,
    AttachmentPayload? photo,
    String? existingPhotoUrl,
  }) async => customerId ?? customer.id;
}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Stream<ShopSettings> watchSettings(String accountId) =>
      Stream.value(const ShopSettings());

  @override
  Future<void> updateSettings(String accountId, ShopSettings settings) async {}
}

class _FakeRemoteCoordinationService implements RemoteCoordinationService {
  @override
  Future<void> sendSignal(CoordinationSignal signal) async {}

  @override
  Stream<CoordinationSignal> watchSignals({
    required String shopId,
    required String deviceId,
  }) {
    return const Stream.empty();
  }
}

class _FakePeerTransportFactory implements PeerTransportFactory {
  @override
  Future<PeerTransport?> acceptOffer(CoordinationSignal offer) async => null;

  @override
  Future<PeerTransport> connect({
    required String shopId,
    required String localDeviceId,
    required String remoteDeviceId,
    required String sessionId,
  }) {
    throw UnimplementedError();
  }
}

class _FakeTransactionRepository implements TransactionRepository {
  _FakeTransactionRepository(this.createdAt);

  final DateTime createdAt;

  @override
  Future<void> deleteEntry({
    required String accountId,
    required DueEntry entry,
  }) async {}

  @override
  Future<void> recordEntry({
    required String accountId,
    required String customerId,
    required EntryType type,
    required Money amount,
    String? note,
    AttachmentPayload? receipt,
    String? createdBy,
  }) async {}

  @override
  Stream<List<DueEntry>> watchEntries(String accountId, String customerId) {
    return Stream.value([
      DueEntry(
        id: 'entry-1',
        type: EntryType.due,
        amount: Money.parse('12.50'),
        createdAt: createdAt,
      ),
    ]);
  }
}
