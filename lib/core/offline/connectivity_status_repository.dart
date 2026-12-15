enum ConnectivityStatus { unknown, online, offline }

/// Contract for future connectivity monitoring; no implementation is active yet.
abstract interface class ConnectivityStatusRepository {
  Stream<ConnectivityStatus> watchStatus();

  Future<ConnectivityStatus> currentStatus();
}
