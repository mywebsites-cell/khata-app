import 'dart:convert';

/// Current wire protocol version for peer-to-peer synchronization.
const currentSyncProtocolVersion = 1;

/// Supported inbound protocol versions.
const supportedSyncProtocolVersions = [currentSyncProtocolVersion];

/// Maximum plaintext body size (bytes) before chunking must be used.
const maximumSyncMessageBodyBytes = 1024 * 1024;

enum SyncMessageType {
  hello('hello'),
  helloAck('hello_ack'),
  syncRequest('sync_request'),
  checkpoint('checkpoint'),
  eventBatch('event_batch'),
  eventAck('event_ack'),
  missingRequest('missing_request'),
  attachmentChunk('attachment_chunk'),
  attachmentAck('attachment_ack'),
  close('close'),
  error('error');

  const SyncMessageType(this.value);

  final String value;

  static SyncMessageType parse(String value) {
    return SyncMessageType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => throw FormatException('Unknown sync message type: $value'),
    );
  }
}

/// A signed, optionally encrypted protocol envelope.
///
/// [payload] is the wire payload: the plaintext body for handshake messages
/// (`hello`, `hello_ack`) and an AES-256-GCM ciphertext map for every other
/// message type.
class SyncMessage {
  const SyncMessage({
    required this.protocolVersion,
    required this.type,
    required this.sessionId,
    required this.fromDevice,
    required this.toDevice,
    required this.shopId,
    required this.nonce,
    required this.createdAtUtc,
    required this.signature,
    required this.payload,
  });

  final int protocolVersion;
  final SyncMessageType type;
  final String sessionId;
  final String fromDevice;
  final String toDevice;
  final String shopId;
  final String nonce;
  final DateTime createdAtUtc;
  final String signature;
  final Map<String, Object?> payload;

  bool get isEncrypted => type != SyncMessageType.hello &&
      type != SyncMessageType.helloAck;

  Map<String, Object?> toJson() => {
    'protocol_version': protocolVersion,
    'type': type.value,
    'session_id': sessionId,
    'from_device': fromDevice,
    'to_device': toDevice,
    'shop_id': shopId,
    'nonce': nonce,
    'created_at_utc': createdAtUtc.toUtc().toIso8601String(),
    'signature': signature,
    'payload': payload,
  };

  factory SyncMessage.fromJson(Map<String, Object?> json) {
    final version = json['protocol_version'];
    final typeValue = json['type'];
    final sessionId = json['session_id'];
    final fromDevice = json['from_device'];
    final toDevice = json['to_device'];
    final shopId = json['shop_id'];
    final nonce = json['nonce'];
    final createdAtValue = json['created_at_utc'];
    final signature = json['signature'];
    final payload = json['payload'];
    if (version is! int ||
        typeValue is! String ||
        sessionId is! String ||
        fromDevice is! String ||
        toDevice is! String ||
        shopId is! String ||
        nonce is! String ||
        createdAtValue is! String ||
        signature is! String ||
        payload is! Map) {
      throw const FormatException('Invalid sync message envelope.');
    }
    final createdAt = DateTime.tryParse(createdAtValue);
    if (createdAt == null) {
      throw const FormatException('Invalid sync message timestamp.');
    }
    return SyncMessage(
      protocolVersion: version,
      type: SyncMessageType.parse(typeValue),
      sessionId: sessionId,
      fromDevice: fromDevice,
      toDevice: toDevice,
      shopId: shopId,
      nonce: nonce,
      createdAtUtc: createdAt.toUtc(),
      signature: signature,
      payload: Map<String, Object?>.from(payload),
    );
  }
}

/// Canonical JSON encoding used for signing. Keys are sorted and values are
/// encoded deterministically so the same logical message always produces the
/// same signature input.
String canonicalSyncJson(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return '{${keys.map((key) =>
        '${jsonEncode(key)}:${canonicalSyncJson(value[key])}').join(',')}}';
  }
  if (value is List) {
    return '[${value.map(canonicalSyncJson).join(',')}]';
  }
  if (value == null || value is String || value is num || value is bool) {
    return jsonEncode(value);
  }
  throw const FormatException('Sync message contains a non-JSON value.');
}
