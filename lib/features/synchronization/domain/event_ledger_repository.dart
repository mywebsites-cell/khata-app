import 'dart:typed_data';

import 'sync_event.dart';

enum EventApplicationOutcome {
  applied,
  duplicate,
  deferred,
  rejected,
  quarantined,
}

abstract interface class EventLedgerRepository {
  Stream<void> watchEventAppends(String shopId);

  Future<List<SyncEvent>> pendingEvents(String shopId, {int limit = 100});

  /// Highest applied [SyncEvent.sequence] per producing device for a shop.
  ///
  /// Used during anti-entropy to advertise what this replica already has so a
  /// peer can compute which events it is missing.
  Future<Map<String, int>> deviceSequenceCheckpoints(String shopId);

  /// Events produced by [deviceId] with a sequence greater than [afterSequence],
  /// ordered ascending by sequence.
  ///
  /// Used to serve missing events to a peer during anti-entropy.
  Future<List<SyncEvent>> eventsSince(
    String shopId,
    String deviceId,
    int afterSequence, {
    int limit = 100,
  });

  Future<void> markSent(String shopId, String eventId);

  Future<void> acknowledge(String shopId, String eventId);

  Future<EventApplicationOutcome> receiveEventJson(
    String shopId,
    String rawEventJson,
  );

  Future<void> receiveAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required String contentType,
    required Uint8List bytes,
  });

  /// Raw bytes of a locally stored event attachment, or `null` when this
  /// replica does not (yet) have it. Used when transferring attachments to a
  /// peer.
  Future<Uint8List?> readAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  });

  Future<int> applyDeferredEvents(String shopId);
}
