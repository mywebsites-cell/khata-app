import 'dart:convert';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import 'shop_key_manager.dart';
import 'sync_protocol.dart';

/// Raised when a peer message fails structural, cryptographic or policy checks.
class SyncProtocolException implements Exception {
  const SyncProtocolException(this.reason);

  final String reason;

  @override
  String toString() => 'Sync protocol error: $reason';
}

class DecodedSyncMessage {
  const DecodedSyncMessage({required this.message, required this.body});

  final SyncMessage message;
  final Map<String, Object?> body;
}

/// Encodes and decodes signed, optionally encrypted [SyncMessage] envelopes.
///
/// Handshake messages (`hello`, `hello_ack`) are signed but sent in plaintext
/// so both peers can authenticate before the shop data key is shared. Every
/// other message is additionally encrypted with AES-256-GCM using the shop
/// data key, then signed with the sender's Ed25519 key.
class SyncMessageCodec {
  SyncMessageCodec(this._keyManager);

  static const _uuid = Uuid();
  final ShopKeyManager _keyManager;

  Future<SyncMessage> build({
    required SyncMessageType type,
    required String sessionId,
    required String fromDevice,
    required String toDevice,
    required String shopId,
    Map<String, Object?> body = const {},
  }) async {
    final base = SyncMessage(
      protocolVersion: currentSyncProtocolVersion,
      type: type,
      sessionId: sessionId,
      fromDevice: fromDevice,
      toDevice: toDevice,
      shopId: shopId,
      nonce: _uuid.v4(),
      createdAtUtc: DateTime.now().toUtc(),
      signature: '',
      payload: const {},
    );

    final payload = await _encodeBody(base, body);
    final signed = SyncMessage(
      protocolVersion: base.protocolVersion,
      type: base.type,
      sessionId: base.sessionId,
      fromDevice: base.fromDevice,
      toDevice: base.toDevice,
      shopId: base.shopId,
      nonce: base.nonce,
      createdAtUtc: base.createdAtUtc,
      signature: await _keyManager.sign(
        utf8.encode(canonicalSyncJson(_signableMap(base, payload))),
      ),
      payload: payload,
    );
    return signed;
  }

  /// Decodes and authenticates a peer message.
  ///
  /// [senderEd25519PublicKey] must be the peer's server-registered public key.
  Future<DecodedSyncMessage> decode({
    required String rawJson,
    required String senderEd25519PublicKey,
  }) async {
    final rawBytes = utf8.encode(rawJson);
    if (rawBytes.length > maximumSyncMessageBodyBytes * 4) {
      throw const SyncProtocolException('message too large');
    }

    Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const SyncProtocolException('invalid envelope encoding');
    }
    if (decoded is! Map) {
      throw const SyncProtocolException('invalid envelope');
    }

    final message = SyncMessage.fromJson(
      Map<String, Object?>.from(decoded),
    );
    if (!supportedSyncProtocolVersions.contains(message.protocolVersion)) {
      throw const SyncProtocolException('unsupported protocol version');
    }

    final valid = await _keyManager.verify(
      bytes: utf8.encode(
        canonicalSyncJson(_signableMap(message, message.payload)),
      ),
      signatureBase64: message.signature,
      ed25519PublicKeyBase64: senderEd25519PublicKey,
    );
    if (!valid) {
      throw const SyncProtocolException('signature verification failed');
    }

    final body = await _decodeBody(message);
    return DecodedSyncMessage(message: message, body: body);
  }

  Future<Map<String, Object?>> _encodeBody(
    SyncMessage message,
    Map<String, Object?> body,
  ) async {
    if (!message.isEncrypted) return body;
    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(body)));
    if (plaintext.length > maximumSyncMessageBodyBytes) {
      throw const SyncProtocolException('body too large');
    }
    final encrypted = await _keyManager.encryptForShop(
      message.shopId,
      plaintext,
    );
    return encrypted.toJson();
  }

  Future<Map<String, Object?>> _decodeBody(SyncMessage message) async {
    if (!message.isEncrypted) return message.payload;
    final encrypted = EncryptedPayload.fromJson(message.payload);
    final plaintext = await _keyManager.decryptForShop(
      message.shopId,
      encrypted,
    );
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(plaintext));
    } on FormatException {
      throw const SyncProtocolException('invalid body encoding');
    }
    if (decoded is! Map) {
      throw const SyncProtocolException('invalid body');
    }
    return Map<String, Object?>.from(decoded);
  }

  static Map<String, Object?> _signableMap(
    SyncMessage message,
    Map<String, Object?> payload,
  ) {
    return {
      'protocol_version': message.protocolVersion,
      'type': message.type.value,
      'session_id': message.sessionId,
      'from_device': message.fromDevice,
      'to_device': message.toDevice,
      'shop_id': message.shopId,
      'nonce': message.nonce,
      'created_at_utc': message.createdAtUtc.toUtc().toIso8601String(),
      'payload': payload,
    };
  }
}
