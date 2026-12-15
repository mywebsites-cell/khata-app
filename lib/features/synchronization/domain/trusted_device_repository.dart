import 'trusted_device.dart';

abstract interface class TrustedDeviceRepository {
  Future<String> register({
    required String shopId,
    required String deviceId,
    String? displayName,
    String? platform,
    String? appVersion,
  });

  Future<void> approve({required String deviceRegistrationId});
  Future<void> revoke({required String deviceRegistrationId});
  Future<List<TrustedDevice>> listDevices(String shopId);
}
