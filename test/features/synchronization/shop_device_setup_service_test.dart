import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/features/synchronization/domain/device_identity.dart';
import 'package:khata_app/features/synchronization/domain/device_identity_repository.dart';
import 'package:khata_app/features/synchronization/domain/key_exchange_repository.dart';
import 'package:khata_app/features/synchronization/domain/shop_device_setup_service.dart';
import 'package:khata_app/features/synchronization/domain/shop_key_manager.dart';
import 'package:khata_app/features/synchronization/domain/trusted_device.dart';
import 'package:khata_app/features/synchronization/domain/trusted_device_repository.dart';

void main() {
  test(
    'first administrator device is approved and creates the shop key',
    () async {
      final devices = _FakeTrustedDeviceRepository(
        status: TrustedDeviceStatus.pending,
      );
      final keys = _FakeShopKeyManager();
      final exchange = _FakeKeyExchangeRepository();

      final result = await _service(
        devices: devices,
        keys: keys,
        exchange: exchange,
      ).prepare(shopId: 'shop-1', isAdministrator: true);

      expect(result.readiness, ShopDeviceReadiness.ready);
      expect(devices.approvedRegistrationIds, ['registration-1']);
      expect(exchange.submittedDeviceIds, ['device-1']);
      expect(keys.createdShopKeys, 1);
    },
  );

  test(
    'pending member device still waits for administrator approval',
    () async {
      final devices = _FakeTrustedDeviceRepository(
        status: TrustedDeviceStatus.pending,
      );
      final keys = _FakeShopKeyManager();
      final exchange = _FakeKeyExchangeRepository();

      final result = await _service(
        devices: devices,
        keys: keys,
        exchange: exchange,
      ).prepare(shopId: 'shop-1', isAdministrator: false);

      expect(result.readiness, ShopDeviceReadiness.awaitingApproval);
      expect(devices.approvedRegistrationIds, isEmpty);
      expect(exchange.submittedDeviceIds, ['device-1']);
      expect(keys.createdShopKeys, 0);
    },
  );

  test(
    'auto-approved member device unwraps the shop key before syncing',
    () async {
      final devices = _FakeTrustedDeviceRepository(
        status: TrustedDeviceStatus.approved,
      );
      final keys = _FakeShopKeyManager();
      final exchange = _FakeKeyExchangeRepository()
        ..wraps = const [
          ReceivedKeyWrap(
            id: 'wrap-1',
            fromDeviceId: 'device-admin',
            material: WrappedKeyMaterial(
              protocolVersion: 1,
              senderX25519PublicKey: 'sender',
              nonce: 'nonce',
              ciphertext: 'encrypted',
              mac: 'mac',
            ),
          ),
        ];

      final result = await _service(
        devices: devices,
        keys: keys,
        exchange: exchange,
      ).prepare(shopId: 'shop-1', isAdministrator: false);

      expect(result.readiness, ShopDeviceReadiness.ready);
      expect(devices.approvedRegistrationIds, isEmpty);
      expect(keys.unwrappedKeyCount, 1);
      expect(keys.createdShopKeys, 0);
    },
  );

  test('administrator recovers a lost shop key after a reinstall', () async {
    final devices = _FakeTrustedDeviceRepository(
      status: TrustedDeviceStatus.approved,
      otherDeviceIds: const ['device-brother'],
    );
    final keys = _FakeShopKeyManager();
    final exchange = _FakeKeyExchangeRepository();
    final service = _service(devices: devices, keys: keys, exchange: exchange);

    // With another approved device still present and no key wrap available,
    // the reinstalled administrator is left waiting instead of minting a
    // divergent key automatically.
    final waiting = await service.prepare(
      shopId: 'shop-1',
      isAdministrator: true,
    );
    expect(waiting.readiness, ShopDeviceReadiness.awaitingEncryptionKey);
    expect(keys.createdShopKeys, 0);

    await service.recoverShopKey(shopId: 'shop-1');
    expect(keys.createdShopKeys, 1);

    final recovered = await service.prepare(
      shopId: 'shop-1',
      isAdministrator: true,
    );
    expect(recovered.readiness, ShopDeviceReadiness.ready);
  });

  test('revoked device is not allowed to publish keys or sync', () async {
    final devices = _FakeTrustedDeviceRepository(
      status: TrustedDeviceStatus.revoked,
    );
    final exchange = _FakeKeyExchangeRepository();

    final result = await _service(
      devices: devices,
      keys: _FakeShopKeyManager(),
      exchange: exchange,
    ).prepare(shopId: 'shop-1', isAdministrator: true);

    expect(result.readiness, ShopDeviceReadiness.revoked);
    expect(exchange.submittedDeviceIds, isEmpty);
  });

  test('existing local shop key allows an offline startup', () async {
    final keys = _FakeShopKeyManager()..hasKey = true;
    final result = await _service(
      devices: _FakeTrustedDeviceRepository(
        status: TrustedDeviceStatus.pending,
      ),
      keys: keys,
      exchange: _FakeKeyExchangeRepository(),
    ).prepareFromLocalAccess(shopId: 'shop-1');

    expect(result, isNotNull);
    expect(result!.readiness, ShopDeviceReadiness.ready);
    expect(result.isOfflineReady, isTrue);
    expect(result.registrationId, isNull);
  });

  test('offline startup is denied when this device has no shop key', () async {
    final result = await _service(
      devices: _FakeTrustedDeviceRepository(
        status: TrustedDeviceStatus.pending,
      ),
      keys: _FakeShopKeyManager(),
      exchange: _FakeKeyExchangeRepository(),
    ).prepareFromLocalAccess(shopId: 'shop-1');

    expect(result, isNull);
  });
}

ShopDeviceSetupService _service({
  required _FakeTrustedDeviceRepository devices,
  required _FakeShopKeyManager keys,
  required _FakeKeyExchangeRepository exchange,
}) {
  return ShopDeviceSetupService(
    deviceIdentityRepository: _FakeDeviceIdentityRepository(),
    trustedDeviceRepository: devices,
    keyExchangeRepository: exchange,
    shopKeyManager: keys,
  );
}

class _FakeDeviceIdentityRepository implements DeviceIdentityRepository {
  @override
  Future<DeviceIdentity> loadOrCreateIdentity() async =>
      const DeviceIdentity(id: 'device-1');
}

class _FakeTrustedDeviceRepository implements TrustedDeviceRepository {
  _FakeTrustedDeviceRepository({
    required this.status,
    this.otherDeviceIds = const [],
  });

  TrustedDeviceStatus status;
  final List<String> otherDeviceIds;
  final List<String> approvedRegistrationIds = [];

  @override
  Future<void> approve({required String deviceRegistrationId}) async {
    approvedRegistrationIds.add(deviceRegistrationId);
    status = TrustedDeviceStatus.approved;
  }

  @override
  Future<List<TrustedDevice>> listDevices(String shopId) async => [
    TrustedDevice(
      registrationId: 'registration-1',
      ownerUserId: 'user-1',
      deviceId: 'device-1',
      status: status,
      createdAt: DateTime.utc(2026),
    ),
    for (final id in otherDeviceIds)
      TrustedDevice(
        registrationId: 'registration-$id',
        ownerUserId: 'user-1',
        deviceId: id,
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

class _FakeKeyExchangeRepository implements KeyExchangeRepository {
  List<ReceivedKeyWrap> wraps = const [];
  final List<String> submittedDeviceIds = [];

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
  Future<List<ReceivedKeyWrap>> fetchMyKeyWraps(String shopId) async => wraps;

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
  }) async {
    submittedDeviceIds.add(deviceId);
  }
}

class _FakeShopKeyManager implements ShopKeyManager {
  bool hasKey = false;
  int createdShopKeys = 0;
  int unwrappedKeyCount = 0;

  @override
  Future<String> currentEd25519PublicKey() async => 'ed25519';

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
  Future<DevicePublicKeys> getOrCreateDevicePublicKeys() async =>
      const DevicePublicKeys(
        x25519PublicKey: 'x25519',
        ed25519PublicKey: 'ed25519',
      );

  @override
  Future<Uint8List> getOrCreateShopDataKey(String shopId) async {
    hasKey = true;
    createdShopKeys++;
    return Uint8List(32);
  }

  @override
  Future<Uint8List> regenerateShopDataKey(String shopId) async {
    hasKey = true;
    createdShopKeys++;
    return Uint8List(32);
  }

  @override
  Future<bool> hasShopDataKey(String shopId) async => hasKey;

  @override
  Future<void> deleteShopDataKey(String shopId) async {
    hasKey = false;
  }

  @override
  Future<void> unwrapAndStoreShopDataKey({
    required String shopId,
    required WrappedKeyMaterial material,
  }) async {
    hasKey = true;
    unwrappedKeyCount++;
  }

  @override
  Future<String> sign(Uint8List bytes) async => '';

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
  }) async => const WrappedKeyMaterial(
    protocolVersion: 1,
    senderX25519PublicKey: '',
    nonce: '',
    ciphertext: '',
    mac: '',
  );
}
