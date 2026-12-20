import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';

import '../../core/logging/app_logger.dart';
import '../../core/security/secret_store.dart';
import '../../features/synchronization/domain/sync_relay_service.dart';
import '../../features/synchronization/domain/trusted_device.dart';
import '../local_database/khata_database.dart';
import '../local_database/local_attachment_repository.dart';
import '../local_database/local_device_identity_repository.dart';
import '../local_database/local_event_ledger_repository.dart';
import '../local_database/local_shop_sync_snapshot_store.dart';
import '../security/crypto_key_manager.dart';
import '../supabase/repositories/supabase_membership_repository.dart';
import '../supabase/repositories/supabase_sync_relay_repository.dart';
import '../supabase/repositories/supabase_trusted_device_repository.dart';
import '../../supabase_config.dart';

const androidSyncRelayTaskName = 'khata.encrypted_sync_relay';
const androidSyncRelayUniqueName = 'khata-periodic-encrypted-sync';

@pragma('vm:entry-point')
void androidSyncBackgroundDispatcher() {
  Workmanager().executeTask((taskName, _) async {
    if (taskName != androidSyncRelayTaskName) return true;
    WidgetsFlutterBinding.ensureInitialized();

    KhataDatabase? database;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) return true;

      database = await KhataDatabase.openShared();
      final identity = await LocalDeviceIdentityRepository(
        database,
      ).loadOrCreateIdentity();
      final memberships = await SupabaseMembershipRepository(
        client,
      ).listMyShops();
      final trustedDevices = SupabaseTrustedDeviceRepository(client);
      final attachmentStore = LocalAttachmentRepository();
      final keyManager = CryptoKeyManager(SecureSecretStore());
      final relay = SupabaseSyncRelayRepository(client);
      final syncRelay = SyncRelayService(
        ledger: LocalEventLedgerRepository(database, attachmentStore),
        keyManager: keyManager,
        relay: relay,
        snapshotStore: LocalShopSyncSnapshotStore(database, attachmentStore),
      );

      for (final membership in memberships) {
        final devices = await trustedDevices.listDevices(membership.shopId);
        final current = devices.where(
          (device) => device.deviceId == identity.id,
        );
        if (current.isEmpty ||
            current.first.status != TrustedDeviceStatus.approved ||
            !await keyManager.hasShopDataKey(membership.shopId)) {
          continue;
        }
        await syncRelay.runOnce(
          shopId: membership.shopId,
          deviceId: identity.id,
        );
      }
      return true;
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: 'sync_relay.background',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      if (database != null) await KhataDatabase.closeShared();
    }
  });
}

Future<void> scheduleAndroidSyncRelay() async {
  await Workmanager().initialize(androidSyncBackgroundDispatcher);
  await Workmanager().registerPeriodicTask(
    androidSyncRelayUniqueName,
    androidSyncRelayTaskName,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}
