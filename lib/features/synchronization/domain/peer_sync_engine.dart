import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import '../../../core/logging/app_logger.dart';
import 'event_ledger_repository.dart';
import 'peer_transport.dart';
import 'shop_key_manager.dart';
import 'sync_event.dart';
import 'sync_message_codec.dart';
import 'sync_protocol.dart';
import 'sync_session.dart';

/// Maximum events carried in a single [SyncMessageType.eventBatch].
const peerSyncEventBatchSize = 50;

/// Byte chunk size for [SyncMessageType.attachmentChunk]. Base64 expansion
/// keeps each chunk comfortably under the protocol body limit.
const peerSyncAttachmentChunkBytes = 256 * 1024;

/// Drives one peer-to-peer synchronization session over an open [PeerTransport].
///
/// The engine implements the full protocol: Ed25519-authenticated handshake,
/// AES-256-GCM encrypted bodies, anti-entropy via device-sequence checkpoints,
/// missing-event exchange, chunked attachment transfer and durable
/// receive-before-ack. It is transport-agnostic so it can be tested over an
/// in-memory loopback channel without a WebRTC stack.
class PeerSyncEngine {
  PeerSyncEngine({
    required this.shopId,
    required this.myDeviceId,
    required this.myEd25519PublicKey,
    required this.peerDeviceId,
    required this.peerEd25519PublicKey,
    required this.ledger,
    required this.keyManager,
    required this.isInitiator,
    required this.sessionId,
    SyncMessageCodec? codec,
    Duration messageTimeout = const Duration(seconds: 30),
    Duration closeDrainTimeout = const Duration(seconds: 1),
  }) : codec = codec ?? SyncMessageCodec(keyManager),
       _messageTimeout = messageTimeout,
       _closeDrainTimeout = closeDrainTimeout;

  final String shopId;
  final String myDeviceId;
  final String myEd25519PublicKey;
  final String peerDeviceId;
  final String peerEd25519PublicKey;
  final EventLedgerRepository ledger;
  final ShopKeyManager keyManager;
  final SyncMessageCodec codec;
  final bool isInitiator;
  final String sessionId;
  final Duration _messageTimeout;
  final Duration _closeDrainTimeout;

  final _phases = StreamController<SyncSessionPhase>.broadcast();
  late final SyncSessionGuard _guard = SyncSessionGuard.forSession(sessionId);

  Stream<SyncSessionPhase> get phases => _phases.stream;

  final _incoming = StreamController<DecodedSyncMessage>();
  final ListQueue<DecodedSyncMessage> _queue = ListQueue();
  Completer<DecodedSyncMessage>? _waiter;
  Future<void> _decodeChain = Future.value();

  StreamSubscription<Uint8List>? _transportSubscription;
  StreamSubscription<DecodedSyncMessage>? _incomingSubscription;
  PeerTransport? _transport;

  bool _authenticated = false;
  bool _sentSyncRequest = false;
  bool _sentClose = false;
  bool _receivedClose = false;
  bool _transportClosed = false;
  Object? _failure;
  final Set<String> _sentEventIds = {};
  final Map<String, _PendingAttachment> _pendingAttachments = {};

  int _appliedCount = 0;
  int _receivedCount = 0;
  int _duplicateCount = 0;
  int _quarantinedCount = 0;
  int _sentCount = 0;

  Future<SyncSessionResult> run(PeerTransport transport) async {
    _transport = transport;
    _setPhase(SyncSessionPhase.connecting);

    _incomingSubscription = _incoming.stream.listen(
      _enqueue,
      onError: (Object error) => _fail(error),
    );
    _transportSubscription = transport.messages.listen(
      _onRawMessage,
      onError: (Object error) => _fail(error),
      onDone: _onTransportClosed,
    );

    try {
      _setPhase(SyncSessionPhase.authenticating);
      if (isInitiator) await _sendHello();

      while (!_shouldFinish) {
        final message = await _nextMessage();
        if (message == null) break;
        await _dispatch(message);
      }

      // The close handshake can complete while the peer still has trailing
      // acknowledgements in flight (the peer acks batches it receives after
      // it has already sent `close`). Drain briefly so outbox state is
      // updated before the transport is torn down.
      await _drainTrailingMessages();

      if (_failure != null) {
        return _result(SyncSessionPhase.failed, error: _failure);
      }
      if (!_authenticated) {
        return _result(
          SyncSessionPhase.failed,
          error: const SyncProtocolException('handshake did not complete'),
        );
      }
      return _result(SyncSessionPhase.upToDate);
    } on SyncProtocolException catch (error) {
      _failure = error;
      return _result(SyncSessionPhase.failed, error: error);
    } catch (error) {
      _failure = error;
      return _result(SyncSessionPhase.failed, error: error);
    } finally {
      await _shutdown();
    }
  }

  bool get _shouldFinish => (_receivedClose && _sentClose) || _failure != null;

  void _enqueue(DecodedSyncMessage message) {
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      _waiter = null;
      waiter.complete(message);
    } else {
      _queue.add(message);
    }
  }

  void _onRawMessage(Uint8List bytes) {
    _decodeChain = _decodeChain.then((_) => _decodeOne(bytes));
  }

  Future<void> _decodeOne(Uint8List bytes) async {
    try {
      final decoded = await codec.decode(
        rawJson: utf8.decode(bytes),
        senderEd25519PublicKey: peerEd25519PublicKey,
      );
      final message = decoded.message;
      if (message.sessionId != sessionId) {
        throw const SyncProtocolException('session mismatch');
      }
      if (message.fromDevice != peerDeviceId) {
        throw const SyncProtocolException('unexpected sender');
      }
      if (message.shopId != shopId) {
        throw const SyncProtocolException('shop mismatch');
      }
      if (!_guard.admit(
        nonce: message.nonce,
        createdAtUtc: message.createdAtUtc,
      )) {
        throw const SyncProtocolException('replayed or stale message');
      }
      _incoming.add(decoded);
    } catch (error) {
      _fail(error);
    }
  }

  void _onTransportClosed() {
    _transportClosed = true;
    _failure ??= const SyncProtocolException('peer disconnected');
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      _waiter = null;
      waiter.completeError(const SyncProtocolException('peer disconnected'));
    }
  }

  Future<DecodedSyncMessage?> _nextMessage([Duration? timeout]) async {
    if (_queue.isNotEmpty) return _queue.removeFirst();
    if (_transportClosed || _failure != null) return null;
    final completer = Completer<DecodedSyncMessage>();
    _waiter = completer;
    try {
      return await completer.future.timeout(timeout ?? _messageTimeout);
    } on TimeoutException {
      return null;
    } on SyncProtocolException {
      return null;
    } finally {
      if (identical(_waiter, completer)) _waiter = null;
    }
  }

  /// Drains any messages queued or in flight after the close handshake, so
  /// trailing acknowledgements are applied before teardown.
  Future<void> _drainTrailingMessages() async {
    while (_failure == null && !_transportClosed) {
      final message = await _nextMessage(_closeDrainTimeout);
      if (message == null) break;
      await _dispatch(message);
    }
  }

  Future<void> _dispatch(DecodedSyncMessage decoded) async {
    final type = decoded.message.type;
    switch (type) {
      case SyncMessageType.hello:
        await _handleHello(decoded);
        break;
      case SyncMessageType.helloAck:
        await _handleHelloAck(decoded);
        break;
      case SyncMessageType.syncRequest:
        await _handleSyncRequest(decoded);
        break;
      case SyncMessageType.eventBatch:
        await _handleEventBatch(decoded);
        break;
      case SyncMessageType.attachmentChunk:
        await _handleAttachmentChunk(decoded);
        break;
      case SyncMessageType.eventAck:
        await _handleEventAck(decoded);
        break;
      case SyncMessageType.close:
        await _handleClose(decoded);
        break;
      case SyncMessageType.checkpoint:
      case SyncMessageType.missingRequest:
      case SyncMessageType.attachmentAck:
      case SyncMessageType.error:
        break;
    }
  }

  // --- Handshake -----------------------------------------------------------

  Future<void> _sendHello() async {
    final message = await codec.build(
      type: SyncMessageType.hello,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {
        'device_id': myDeviceId,
        'ed25519_public_key': myEd25519PublicKey,
        'protocol_version': currentSyncProtocolVersion,
      },
    );
    await _sendMessage(message);
  }

  Future<void> _handleHello(DecodedSyncMessage decoded) async {
    if (isInitiator) throw const SyncProtocolException('unexpected hello');
    final body = decoded.body;
    if (body['ed25519_public_key'] != peerEd25519PublicKey) {
      throw const SyncProtocolException('peer key mismatch');
    }
    _authenticated = true;
    final ack = await codec.build(
      type: SyncMessageType.helloAck,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {
        'device_id': myDeviceId,
        'ed25519_public_key': myEd25519PublicKey,
        'protocol_version': currentSyncProtocolVersion,
      },
    );
    await _sendMessage(ack);
    await _sendSyncRequest();
  }

  Future<void> _handleHelloAck(DecodedSyncMessage decoded) async {
    if (!isInitiator) throw const SyncProtocolException('unexpected hello ack');
    if (decoded.body['ed25519_public_key'] != peerEd25519PublicKey) {
      throw const SyncProtocolException('peer key mismatch');
    }
    _authenticated = true;
    await _sendSyncRequest();
  }

  // --- Checkpoint exchange --------------------------------------------------

  Future<void> _sendSyncRequest() async {
    if (_sentSyncRequest) return;
    _sentSyncRequest = true;
    final checkpoints = await ledger.deviceSequenceCheckpoints(shopId);
    final message = await codec.build(
      type: SyncMessageType.syncRequest,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {'checkpoints': checkpoints},
    );
    await _sendMessage(message);
  }

  Future<void> _handleSyncRequest(DecodedSyncMessage decoded) async {
    final raw = decoded.body['checkpoints'];
    final peerCheckpoints = raw is Map
        ? raw.map(
            (key, value) => MapEntry(key.toString(), value is int ? value : 0),
          )
        : <String, int>{};
    await _respondWithMissingEvents(peerCheckpoints);
  }

  Future<void> _respondWithMissingEvents(
    Map<String, int> peerCheckpoints,
  ) async {
    final myCheckpoints = await ledger.deviceSequenceCheckpoints(shopId);
    for (final deviceId in myCheckpoints.keys) {
      var after = peerCheckpoints[deviceId] ?? 0;
      while (true) {
        final events = await ledger.eventsSince(
          shopId,
          deviceId,
          after,
          limit: peerSyncEventBatchSize,
        );
        if (events.isEmpty) break;
        await _sendEventBatch(events);
        after = events.last.sequence;
        if (events.length < peerSyncEventBatchSize) break;
      }
    }
    await _sendClose();
  }

  // --- Event exchange -------------------------------------------------------

  Future<void> _sendEventBatch(List<SyncEvent> events) async {
    final message = await codec.build(
      type: SyncMessageType.eventBatch,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {
        'events': events.map((event) => jsonEncode(event.toJson())).toList(),
      },
    );
    await _sendMessage(message);
    _sentCount += events.length;
    for (final event in events) {
      _sentEventIds.add(event.eventId);
    }
    await _sendAttachmentsFor(events);
  }

  Future<void> _sendAttachmentsFor(List<SyncEvent> events) async {
    for (final event in events) {
      final attachmentId = event.payload['attachment_id'];
      if (attachmentId is! String || attachmentId.isEmpty) continue;
      final bytes = await ledger.readAttachment(
        shopId: shopId,
        eventId: event.eventId,
        attachmentId: attachmentId,
      );
      if (bytes == null || bytes.isEmpty) {
        throw const SyncProtocolException(
          'a saved event attachment is missing',
        );
      }
      final contentType = event.payload['attachment_content_type'] as String;
      final sha256 = event.payload['attachment_sha256'] as String;
      await _sendAttachmentChunks(
        eventId: event.eventId,
        attachmentId: attachmentId,
        contentType: contentType,
        sha256: sha256,
        bytes: bytes,
      );
    }
  }

  Future<void> _sendAttachmentChunks({
    required String eventId,
    required String attachmentId,
    required String contentType,
    required String sha256,
    required Uint8List bytes,
  }) async {
    var offset = 0;
    while (offset < bytes.length) {
      final end = offset + peerSyncAttachmentChunkBytes;
      final chunk = bytes.sublist(
        offset,
        end > bytes.length ? bytes.length : end,
      );
      final message = await codec.build(
        type: SyncMessageType.attachmentChunk,
        sessionId: sessionId,
        fromDevice: myDeviceId,
        toDevice: peerDeviceId,
        shopId: shopId,
        body: {
          'event_id': eventId,
          'attachment_id': attachmentId,
          'content_type': contentType,
          'sha256': sha256,
          'total_bytes': bytes.length,
          'offset': offset,
          'chunk_base64': base64Encode(chunk),
        },
      );
      await _sendMessage(message);
      offset = end;
    }
  }

  Future<void> _handleEventBatch(DecodedSyncMessage decoded) async {
    final rawEvents = decoded.body['events'];
    if (rawEvents is! List) {
      throw const SyncProtocolException('invalid event batch');
    }
    final outcomes = <String, String>{};
    for (final raw in rawEvents) {
      if (raw is! String) {
        throw const SyncProtocolException('invalid event envelope');
      }
      _receivedCount++;
      final outcome = await ledger.receiveEventJson(shopId, raw);
      outcomes[_eventIdFromJson(raw)] = outcome.name;
      switch (outcome) {
        case EventApplicationOutcome.applied:
          _appliedCount++;
          break;
        case EventApplicationOutcome.duplicate:
          _duplicateCount++;
          break;
        case EventApplicationOutcome.quarantined:
          _quarantinedCount++;
          break;
        case EventApplicationOutcome.deferred:
        case EventApplicationOutcome.rejected:
          break;
      }
    }
    final ack = await codec.build(
      type: SyncMessageType.eventAck,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {'outcomes': outcomes},
    );
    await _sendMessage(ack);
  }

  Future<void> _handleEventAck(DecodedSyncMessage decoded) async {
    final raw = decoded.body['outcomes'];
    if (raw is! Map) {
      throw const SyncProtocolException('invalid event acknowledgement');
    }
    for (final entry in raw.entries) {
      final eventId = entry.key.toString();
      if (!_sentEventIds.contains(eventId)) continue;
      switch (entry.value) {
        case 'applied':
        case 'duplicate':
          await ledger.acknowledge(shopId, eventId);
          break;
        case 'deferred':
          break;
        case 'rejected':
        case 'quarantined':
          throw const SyncProtocolException(
            'peer rejected a synchronized event',
          );
        default:
          throw const SyncProtocolException(
            'invalid event acknowledgement outcome',
          );
      }
    }
  }

  // --- Attachments ----------------------------------------------------------

  Future<void> _handleAttachmentChunk(DecodedSyncMessage decoded) async {
    final body = decoded.body;
    final eventId = body['event_id'];
    final attachmentId = body['attachment_id'];
    final contentType = body['content_type'];
    final sha256 = body['sha256'];
    final totalBytes = body['total_bytes'];
    final offset = body['offset'];
    final chunkBase64 = body['chunk_base64'];
    if (eventId is! String ||
        attachmentId is! String ||
        contentType is! String ||
        sha256 is! String ||
        totalBytes is! int ||
        offset is! int ||
        chunkBase64 is! String) {
      throw const SyncProtocolException('invalid attachment chunk');
    }

    final key = '$eventId:$attachmentId';
    final pending = _pendingAttachments.putIfAbsent(
      key,
      () => _PendingAttachment(
        eventId: eventId,
        attachmentId: attachmentId,
        contentType: contentType,
        sha256: sha256,
        totalBytes: totalBytes,
      ),
    );
    final chunk = base64Decode(chunkBase64);
    pending.addChunk(offset, chunk);

    if (pending.isComplete) {
      final bytes = pending.assemble();
      if (bytes.length != totalBytes) {
        throw const SyncProtocolException('attachment length mismatch');
      }
      await ledger.receiveAttachment(
        shopId: shopId,
        eventId: eventId,
        attachmentId: attachmentId,
        contentType: contentType,
        bytes: bytes,
      );
      await ledger.applyDeferredEvents(shopId);
      _pendingAttachments.remove(key);
    }
  }

  // --- Close -----------------------------------------------------------------

  Future<void> _sendClose() async {
    if (_sentClose) return;
    _sentClose = true;
    final message = await codec.build(
      type: SyncMessageType.close,
      sessionId: sessionId,
      fromDevice: myDeviceId,
      toDevice: peerDeviceId,
      shopId: shopId,
      body: {'reason': 'complete'},
    );
    await _sendMessage(message);
  }

  Future<void> _handleClose(DecodedSyncMessage decoded) async {
    _receivedClose = true;
  }

  // --- Helpers ----------------------------------------------------------------

  Future<void> _sendMessage(SyncMessage message) async {
    final transport = _transport;
    if (transport == null) {
      throw const SyncProtocolException('transport not available');
    }
    await transport.send(
      Uint8List.fromList(utf8.encode(jsonEncode(message.toJson()))),
    );
  }

  String _eventIdFromJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is Map && decoded['event_id'] is String) {
        return decoded['event_id'] as String;
      }
    } on FormatException {
      // fall through
    }
    return '';
  }

  void _fail(Object error) {
    _failure = error;
    if (error is SyncProtocolException) {
      AppLogger.error(
        operation: 'peer_sync',
        error: error,
        stackTrace: StackTrace.current,
      );
    }
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      _waiter = null;
      waiter.completeError(error);
    }
  }

  void _setPhase(SyncSessionPhase phase) {
    if (!_phases.isClosed) _phases.add(phase);
  }

  SyncSessionResult _result(SyncSessionPhase phase, {Object? error}) {
    return SyncSessionResult(
      phase: phase,
      sentCount: _sentCount,
      receivedCount: _receivedCount,
      appliedCount: _appliedCount,
      duplicateCount: _duplicateCount,
      quarantinedCount: _quarantinedCount,
      error: error,
    );
  }

  Future<void> _shutdown() async {
    if (!_phases.isClosed) await _phases.close();
    await _incomingSubscription?.cancel();
    _incomingSubscription = null;
    await _transportSubscription?.cancel();
    _transportSubscription = null;
  }
}

class _PendingAttachment {
  _PendingAttachment({
    required this.eventId,
    required this.attachmentId,
    required this.contentType,
    required this.sha256,
    required this.totalBytes,
  });

  final String eventId;
  final String attachmentId;
  final String contentType;
  final String sha256;
  final int totalBytes;
  final Map<int, Uint8List> _chunks = {};

  int get _receivedBytes => _chunks.values.fold(0, (sum, c) => sum + c.length);

  bool get isComplete => _receivedBytes >= totalBytes;

  void addChunk(int offset, Uint8List chunk) {
    _chunks[offset] = chunk;
  }

  Uint8List assemble() {
    final offsets = _chunks.keys.toList()..sort();
    final builder = BytesBuilder(copy: false);
    for (final offset in offsets) {
      builder.add(_chunks[offset]!);
    }
    return builder.takeBytes();
  }
}
