/// A signaling message relayed through the coordination service.
///
/// Only connection metadata (SDP/ICE) is ever placed here. Business records,
/// keys and tokens must never be routed through signaling.
class CoordinationSignal {
  const CoordinationSignal({
    required this.shopId,
    required this.fromDeviceId,
    required this.toDeviceId,
    required this.type,
    required this.payload,
    this.sessionId,
  });

  final String shopId;
  final String fromDeviceId;
  final String toDeviceId;
  final String type;
  final String? sessionId;
  final Map<String, Object?> payload;

  factory CoordinationSignal.fromJson(Map<String, Object?> json) {
    return CoordinationSignal(
      shopId: json['shop_id'] as String? ?? '',
      fromDeviceId: json['from_device_id'] as String? ?? '',
      toDeviceId: json['to_device_id'] as String? ?? '',
      type: json['signal_type'] as String? ?? '',
      sessionId: json['session_id'] as String?,
      payload: _payload(json['payload']),
    );
  }

  static Map<String, Object?> _payload(Object? value) {
    if (value is Map) return Map<String, Object?>.from(value);
    return const {};
  }
}
