enum SyncStatusPhase {
  offline,
  discovering,
  connecting,
  authenticating,
  synchronizing,
  upToDate,
  waitingForPeer,
  error,
}

/// User-facing synchronization state for a single shop.
class SyncStatus {
  const SyncStatus({
    required this.phase,
    this.progress,
    this.message,
    this.lastSyncedAt,
    this.error,
  });

  final SyncStatusPhase phase;
  final double? progress; // 0.0..1.0 when known
  final String? message;
  final DateTime? lastSyncedAt;
  final Object? error;

  bool get isActive =>
      phase == SyncStatusPhase.discovering ||
      phase == SyncStatusPhase.connecting ||
      phase == SyncStatusPhase.authenticating ||
      phase == SyncStatusPhase.synchronizing;

  static const SyncStatus offline = SyncStatus(
    phase: SyncStatusPhase.offline,
  );

  SyncStatus copyWith({
    SyncStatusPhase? phase,
    double? progress,
    String? message,
    DateTime? lastSyncedAt,
    Object? error,
  }) {
    return SyncStatus(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      error: error ?? this.error,
    );
  }
}
