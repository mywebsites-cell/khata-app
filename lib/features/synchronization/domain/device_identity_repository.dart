import 'device_identity.dart';

/// Loads or creates the cryptographically random identity for this installation.
abstract interface class DeviceIdentityRepository {
  Future<DeviceIdentity> loadOrCreateIdentity();
}
