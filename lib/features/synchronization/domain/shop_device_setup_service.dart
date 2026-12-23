import 'device_identity.dart';
import 'device_identity_repository.dart';
import 'key_exchange_repository.dart';
import 'shop_key_manager.dart';
import 'trusted_device.dart';
import 'trusted_device_repository.dart';

enum ShopDeviceReadiness {
  ready,
  awaitingApproval,
  awaitingEncryptionKey,
  revoked,
}

class ShopDeviceSetupResult {
  const ShopDeviceSetupResult({
    required this.device,
    required this.registrationId,
    required this.readiness,
    this.isOfflineReady = false,
  });

  final DeviceIdentity device;
  final String? registrationId;
  final ShopDeviceReadiness readiness;
  final bool isOfflineReady;
}

class ShopDeviceSetupService {
  const ShopDeviceSetupService({
    required DeviceIdentityRepository deviceIdentityRepository,
    required TrustedDeviceRepository trustedDeviceRepository,
    required KeyExchangeRepository keyExchangeRepository,
    required ShopKeyManager shopKeyManager,
  }) : _deviceIdentityRepository = deviceIdentityRepository,
       _trustedDeviceRepository = trustedDeviceRepository,
       _keyExchangeRepository = keyExchangeRepository,
       _shopKeyManager = shopKeyManager;

  final DeviceIdentityRepository _deviceIdentityRepository;
  final TrustedDeviceRepository _trustedDeviceRepository;
  final KeyExchangeRepository _keyExchangeRepository;
  final ShopKeyManager _shopKeyManager;

  Future<ShopDeviceSetupResult> prepare({
    required String shopId,
    required bool isAdministrator,
  }) async {
    final device = await _deviceIdentityRepository.loadOrCreateIdentity();
    final registrationId = await _trustedDeviceRepository.register(
      shopId: shopId,
      deviceId: device.id,
      displayName: device.displayName,
    );
    var devices = await _trustedDeviceRepository.listDevices(shopId);
    var current = _findDevice(devices, device.id);

    if (current.status == TrustedDeviceStatus.revoked) {
      return ShopDeviceSetupResult(
        device: device,
        registrationId: registrationId,
        readiness: ShopDeviceReadiness.revoked,
      );
    }

    // Administrator devices are trusted automatically so brothers sharing a
    // single account can join from a second phone without a manual approval
    // step. Invited member accounts still require an administrator to approve
    // their device.
    if (isAdministrator && current.status == TrustedDeviceStatus.pending) {
      await _trustedDeviceRepository.approve(
        deviceRegistrationId: current.registrationId,
      );
      devices = await _trustedDeviceRepository.listDevices(shopId);
      current = _findDevice(devices, device.id);
    }

    final publicKeys = await _shopKeyManager.getOrCreateDevicePublicKeys();
    await _keyExchangeRepository.submitDevicePublicKeys(
      shopId: shopId,
      deviceId: device.id,
      keys: publicKeys,
    );

    if (current.status != TrustedDeviceStatus.approved) {
      return ShopDeviceSetupResult(
        device: device,
        registrationId: registrationId,
        readiness: current.status == TrustedDeviceStatus.revoked
            ? ShopDeviceReadiness.revoked
            : ShopDeviceReadiness.awaitingApproval,
      );
    }

    var hasShopKey = await _shopKeyManager.hasShopDataKey(shopId);
    if (!hasShopKey) {
      final wraps = await _keyExchangeRepository.fetchMyKeyWraps(shopId);
      if (wraps.isNotEmpty) {
        await _shopKeyManager.unwrapAndStoreShopDataKey(
          shopId: shopId,
          material: wraps.first.material,
        );
        hasShopKey = await _shopKeyManager.hasShopDataKey(shopId);
      }
    }

    final approvedDevices = devices
        .where((entry) => entry.status == TrustedDeviceStatus.approved)
        .toList(growable: false);
    final hasRevokedDevices = devices.any(
      (entry) => entry.status == TrustedDeviceStatus.revoked,
    );
    if (!hasShopKey &&
        isAdministrator &&
        !hasRevokedDevices &&
        approvedDevices.length == 1 &&
        approvedDevices.single.deviceId == device.id) {
      await _shopKeyManager.getOrCreateShopDataKey(shopId);
      hasShopKey = true;
    }

    return ShopDeviceSetupResult(
      device: device,
      registrationId: registrationId,
      readiness: hasShopKey
          ? ShopDeviceReadiness.ready
          : ShopDeviceReadiness.awaitingEncryptionKey,
    );
  }

  Future<ShopDeviceSetupResult?> prepareFromLocalAccess({
    required String shopId,
  }) async {
    final device = await _deviceIdentityRepository.loadOrCreateIdentity();
    if (!await _shopKeyManager.hasShopDataKey(shopId)) return null;
    return ShopDeviceSetupResult(
      device: device,
      registrationId: null,
      readiness: ShopDeviceReadiness.ready,
      isOfflineReady: true,
    );
  }

  /// Recovers a shop administrator whose device lost its locally stored shop
  /// key (for example after the app was uninstalled and reinstalled).
  ///
  /// The authoritative customer and ledger records are re-imported from
  /// Supabase during bootstrap, so minting a fresh key here is safe: the shop
  /// key only protects the offline peer-to-peer event ledger. Any un-synced
  /// offline changes still held on another device should be synced before
  /// recovering.
  Future<void> recoverShopKey({required String shopId}) async {
    await _shopKeyManager.regenerateShopDataKey(shopId);
  }

  static TrustedDevice _findDevice(List<TrustedDevice> devices, String id) {
    for (final device in devices) {
      if (device.deviceId == id) return device;
    }
    throw StateError('The registered device was not returned by the server.');
  }
}
