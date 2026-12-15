enum SyncSessionPhase {
  idle,
  connecting,
  authenticating,
  synchronizing,
  upToDate,
  closing,
  failed,
}

/// Per-connection replay and freshness guard.
///
/// A session is short-lived and identified by a fresh random [sessionId]. Each
/// accepted message must carry a unique nonce and a timestamp within the
/// allowed clock-skew window. This bounds replay without requiring durable
/// per-message state.
class SyncSessionGuard {
  SyncSessionGuard.forSession(
    this.sessionId, {
    this.maxClockSkew = const Duration(minutes: 5),
  }) : startedAt = DateTime.now().toUtc();

  final String sessionId;
  final DateTime startedAt;
  final Duration maxClockSkew;
  final Set<String> _seenNonces = {};

  /// Returns `true` when the message is fresh and has not been replayed.
  bool admit({required String nonce, required DateTime createdAtUtc}) {
    if (_seenNonces.contains(nonce)) return false;
    final now = DateTime.now().toUtc();
    if (createdAtUtc.isAfter(now.add(maxClockSkew)) ||
        createdAtUtc.isBefore(now.subtract(maxClockSkew))) {
      return false;
    }
    _seenNonces.add(nonce);
    return true;
  }
}

/// Immutable result of a completed sync session.
class SyncSessionResult {
  const SyncSessionResult({
    required this.phase,
    this.sentCount = 0,
    this.receivedCount = 0,
    this.appliedCount = 0,
    this.duplicateCount = 0,
    this.quarantinedCount = 0,
    this.error,
  });

  final SyncSessionPhase phase;
  final int sentCount;
  final int receivedCount;
  final int appliedCount;
  final int duplicateCount;
  final int quarantinedCount;
  final Object? error;

  bool get isSuccessful => phase == SyncSessionPhase.upToDate && error == null;
}
