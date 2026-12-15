enum SynchronizationStatus {
  unavailable,
  idle,
  syncing,
  pendingChanges,
  failed,
}

/// Contract for future synchronization status reporting; not wired into the UI.
abstract interface class SynchronizationStatusRepository {
  Stream<SynchronizationStatus> watchStatus(String accountId);
}
