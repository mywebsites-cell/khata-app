import 'shop_key_manager.dart';

/// Publishes and retrieves the public keys and wrapped keys used during
/// device onboarding. All wrapped-key payloads are end-to-end encrypted;
/// the server only relays ciphertext.
class ReceivedKeyWrap {
  const ReceivedKeyWrap({
    required this.id,
    required this.fromDeviceId,
    required this.material,
  });

  final String id;
  final String fromDeviceId;
  final WrappedKeyMaterial material;
}

abstract interface class KeyExchangeRepository {
  Future<void> submitDevicePublicKeys({
    required String shopId,
    required String deviceId,
    required DevicePublicKeys keys,
  });

  Future<DevicePublicKeys?> fetchDevicePublicKeys({
    required String shopId,
    required String deviceId,
  });

  /// Public keys of every approved device in the shop, keyed by device id.
  ///
  /// Used by the sync engine to authenticate an inbound peer handshake.
  Future<Map<String, DevicePublicKeys>> fetchApprovedDeviceKeys(String shopId);

  Future<void> publishKeyWrap({
    required String shopId,
    required String toDeviceId,
    required WrappedKeyMaterial material,
  });

  Future<List<ReceivedKeyWrap>> fetchMyKeyWraps(String shopId);
}
