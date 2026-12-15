import 'coordination_signal.dart';

/// Authenticated signaling channel used to establish peer-to-peer connections.
///
/// Implementations must scope every message to a shop and device pair and must
/// never carry business records or keys.
abstract interface class RemoteCoordinationService {
  Stream<CoordinationSignal> watchSignals({
    required String shopId,
    required String deviceId,
  });

  Future<void> sendSignal(CoordinationSignal signal);
}
