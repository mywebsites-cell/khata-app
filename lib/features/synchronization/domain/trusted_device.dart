enum TrustedDeviceStatus { pending, approved, revoked }

class TrustedDevice {
  const TrustedDevice({
    required this.registrationId,
    required this.ownerUserId,
    required this.deviceId,
    required this.status,
    required this.createdAt,
    this.displayName,
    this.platform,
    this.appVersion,
    this.lastSeenAt,
    this.approvedAt,
    this.revokedAt,
  });

  final String registrationId;
  final String ownerUserId;
  final String deviceId;
  final TrustedDeviceStatus status;
  final DateTime createdAt;
  final String? displayName;
  final String? platform;
  final String? appVersion;
  final DateTime? lastSeenAt;
  final DateTime? approvedAt;
  final DateTime? revokedAt;
}
