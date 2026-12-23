import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/account/domain/account_repository.dart';
import '../features/account/domain/shop_bootstrap_service.dart';
import '../features/attachments/domain/attachment_repository.dart';
import '../features/authentication/domain/auth_repository.dart';
import '../features/authentication/domain/invitation_repository.dart';
import '../features/authentication/domain/join_intent.dart';
import '../features/authentication/domain/membership_repository.dart';
import '../features/customers/domain/customer_repository.dart';
import '../features/settings/domain/settings_repository.dart';
import '../features/transactions/domain/transaction_repository.dart';
import '../features/synchronization/domain/device_identity_repository.dart';
import '../features/synchronization/domain/event_ledger_repository.dart';
import '../features/synchronization/domain/key_exchange_repository.dart';
import '../features/synchronization/domain/peer_transport.dart';
import '../features/synchronization/domain/remote_coordination_service.dart';
import '../features/synchronization/domain/shop_key_manager.dart';
import '../features/synchronization/domain/sync_service.dart';
import '../features/synchronization/domain/sync_relay_repository.dart';
import '../features/synchronization/domain/sync_relay_service.dart';
import '../features/synchronization/domain/shop_sync_snapshot.dart';
import '../features/synchronization/domain/trusted_device_repository.dart';
import '../core/security/secret_store.dart';
import '../core/security/app_lock_controller.dart';
import '../features/authentication/domain/shop_access_controller.dart';
import '../infrastructure/security/crypto_key_manager.dart';
import '../infrastructure/webrtc/webrtc_peer_transport.dart';
import '../infrastructure/supabase/supabase_remote_coordination_service.dart';
import '../infrastructure/supabase/repositories/supabase_auth_repository.dart';
import '../infrastructure/supabase/repositories/supabase_invitation_repository.dart';
import '../infrastructure/supabase/repositories/supabase_key_exchange_repository.dart';
import '../infrastructure/supabase/repositories/supabase_membership_repository.dart';
import '../infrastructure/supabase/repositories/supabase_trusted_device_repository.dart';
import '../infrastructure/supabase/repositories/supabase_sync_relay_repository.dart';
import '../infrastructure/supabase/supabase_shop_bootstrap_remote_data_source.dart';
import '../infrastructure/local_database/khata_database.dart';
import '../infrastructure/local_database/local_account_repository.dart';
import '../infrastructure/local_database/local_attachment_repository.dart';
import '../infrastructure/local_database/local_customer_repository.dart';
import '../infrastructure/local_database/local_device_identity_repository.dart';
import '../infrastructure/local_database/event_mutation_capture.dart';
import '../infrastructure/local_database/local_event_baseline_service.dart';
import '../infrastructure/local_database/local_event_ledger_repository.dart';
import '../infrastructure/local_database/local_shop_sync_snapshot_store.dart';
import '../infrastructure/local_database/local_shop_membership_cache.dart';
import '../infrastructure/local_database/local_settings_repository.dart';
import '../infrastructure/local_database/local_shop_bootstrap_service.dart';
import '../infrastructure/local_database/local_transaction_repository.dart';

/// Creates a per-shop [SyncService] bound to the current device.
typedef SyncServiceFactory =
    SyncService Function({
      required String shopId,
      required String deviceId,
      bool isAdministrator,
    });

class AppDependencies {
  const AppDependencies({
    required this.authRepository,
    required this.accountRepository,
    required this.attachmentRepository,
    required this.customerRepository,
    required this.settingsRepository,
    required this.transactionRepository,
    required this.shopBootstrapService,
    required this.deviceIdentityRepository,
    required this.eventLedgerRepository,
    required this.membershipRepository,
    required this.trustedDeviceRepository,
    required this.invitationRepository,
    required this.keyExchangeRepository,
    required this.shopKeyManager,
    required this.remoteCoordinationService,
    required this.peerTransportFactory,
    required this.syncServiceFactory,
    this.joinIntent,
    this.syncRelayRepository,
    this.appLockController,
    this.shopSnapshotStore,
  });

  final AuthRepository authRepository;
  final AccountRepository accountRepository;
  final AttachmentRepository attachmentRepository;
  final CustomerRepository customerRepository;
  final SettingsRepository settingsRepository;
  final TransactionRepository transactionRepository;
  final ShopBootstrapService shopBootstrapService;
  final DeviceIdentityRepository deviceIdentityRepository;
  final EventLedgerRepository eventLedgerRepository;
  final MembershipRepository membershipRepository;
  final TrustedDeviceRepository trustedDeviceRepository;
  final InvitationRepository invitationRepository;
  final KeyExchangeRepository keyExchangeRepository;
  final ShopKeyManager shopKeyManager;
  final RemoteCoordinationService remoteCoordinationService;
  final PeerTransportFactory peerTransportFactory;
  final SyncServiceFactory syncServiceFactory;
  final JoinIntent? joinIntent;
  final SyncRelayRepository? syncRelayRepository;
  final AppLockController? appLockController;
  final ShopSnapshotStore? shopSnapshotStore;

  factory AppDependencies.fromSupabase(
    SupabaseClient client, {
    required KhataDatabase database,
  }) {
    final accountRepository = LocalAccountRepository(database);
    final membershipRepository = SupabaseMembershipRepository(
      client,
      cache: LocalShopMembershipCache(database),
    );
    final appLockController = AppLockController(
      secretStore: SecureSecretStore(),
      authenticator: LocalDeviceAuthenticator(LocalAuthentication()),
    );
    final attachmentRepository = LocalAttachmentRepository();
    final deviceIdentityRepository = LocalDeviceIdentityRepository(database);
    final eventCapture = EventMutationCapture(
      database: database,
      deviceIdentityRepository: deviceIdentityRepository,
    );
    final keyExchangeRepository = SupabaseKeyExchangeRepository(client);
    final syncRelayRepository = SupabaseSyncRelayRepository(client);
    final shopKeyManager = CryptoKeyManager(SecureSecretStore());
    final coordination = SupabaseRemoteCoordinationService(client);
    final transportFactory = WebRtcPeerTransportFactory(
      coordination: coordination,
    );
    final eventLedgerRepository = LocalEventLedgerRepository(
      database,
      attachmentRepository,
    );
    final snapshotStore = LocalShopSyncSnapshotStore(
      database,
      attachmentRepository,
    );
    final syncRelayService = SyncRelayService(
      ledger: eventLedgerRepository,
      keyManager: shopKeyManager,
      relay: syncRelayRepository,
      snapshotStore: snapshotStore,
    );
    return AppDependencies(
      authRepository: SupabaseAuthRepository(client),
      accountRepository: accountRepository,
      attachmentRepository: attachmentRepository,
      customerRepository: LocalCustomerRepository(
        database: database,
        accountRepository: accountRepository,
        attachmentRepository: attachmentRepository,
        eventCapture: eventCapture,
      ),
      settingsRepository: LocalSettingsRepository(
        database: database,
        accountRepository: accountRepository,
        eventCapture: eventCapture,
      ),
      transactionRepository: LocalTransactionRepository(
        database: database,
        attachmentRepository: attachmentRepository,
        eventCapture: eventCapture,
      ),
      shopBootstrapService: LocalShopBootstrapService(
        database: database,
        accountRepository: accountRepository,
        remoteDataSource: SupabaseShopBootstrapRemoteDataSource(client),
        attachmentStore: attachmentRepository,
        baselineService: LocalEventBaselineService(database),
      ),
      deviceIdentityRepository: deviceIdentityRepository,
      eventLedgerRepository: eventLedgerRepository,
      membershipRepository: membershipRepository,
      trustedDeviceRepository: SupabaseTrustedDeviceRepository(client),
      invitationRepository: SupabaseInvitationRepository(client),
      keyExchangeRepository: keyExchangeRepository,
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
              ledger: eventLedgerRepository,
              keyManager: shopKeyManager,
              keyExchangeRepository: keyExchangeRepository,
              coordination: coordination,
              transportFactory: transportFactory,
              relayService: syncRelayService,
              membershipRepository: membershipRepository,
            );
          },
      syncRelayRepository: syncRelayRepository,
      appLockController: appLockController,
      shopSnapshotStore: snapshotStore,
    );
  }

  Widget provideTo(Widget child) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<AccountRepository>.value(value: accountRepository),
        Provider<AttachmentRepository>.value(value: attachmentRepository),
        Provider<CustomerRepository>.value(value: customerRepository),
        Provider<SettingsRepository>.value(value: settingsRepository),
        Provider<TransactionRepository>.value(value: transactionRepository),
        Provider<ShopBootstrapService>.value(value: shopBootstrapService),
        Provider<DeviceIdentityRepository>.value(
          value: deviceIdentityRepository,
        ),
        Provider<EventLedgerRepository>.value(value: eventLedgerRepository),
        Provider<MembershipRepository>.value(value: membershipRepository),
        Provider<TrustedDeviceRepository>.value(value: trustedDeviceRepository),
        Provider<InvitationRepository>.value(value: invitationRepository),
        Provider<KeyExchangeRepository>.value(value: keyExchangeRepository),
        Provider<ShopKeyManager>.value(value: shopKeyManager),
        Provider<RemoteCoordinationService>.value(
          value: remoteCoordinationService,
        ),
        Provider<PeerTransportFactory>.value(value: peerTransportFactory),
        Provider<SyncServiceFactory>.value(value: syncServiceFactory),
        if (syncRelayRepository != null)
          Provider<SyncRelayRepository>.value(value: syncRelayRepository!),
        Provider<AppLockController?>.value(value: appLockController),
        ChangeNotifierProvider<ShopAccessController>(
          create: (_) => ShopAccessController(),
        ),
        Provider<ShopSnapshotStore?>.value(value: shopSnapshotStore),
        ChangeNotifierProvider<JoinIntent>.value(
          value: joinIntent ?? JoinIntent(),
        ),
      ],
      child: child,
    );
  }
}
