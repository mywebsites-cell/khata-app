import 'dart:typed_data';

/// Value types and contract for end-to-end key management.
///
/// Uses X25519 for key agreement, HKDF for key derivation and AES-256-GCM for
/// authenticated encryption — established primitives from the `cryptography`
/// package. Private keys never leave platform secure storage.

class DevicePublicKeys {
  const DevicePublicKeys({
    required this.x25519PublicKey,
    required this.ed25519PublicKey,
  });

  final String x25519PublicKey; // base64
  final String ed25519PublicKey; // base64
}

/// A shop data key encrypted to a recipient device's X25519 public key.
class WrappedKeyMaterial {
  const WrappedKeyMaterial({
    required this.protocolVersion,
    required this.senderX25519PublicKey,
    required this.nonce,
    required this.ciphertext,
    required this.mac,
  });

  final int protocolVersion;
  final String senderX25519PublicKey; // base64
  final String nonce; // base64
  final String ciphertext; // base64
  final String mac; // base64 AES-GCM tag

  Map<String, Object?> toJson() => {
    'protocol_version': protocolVersion,
    'sender_x25519_public_key': senderX25519PublicKey,
    'nonce': nonce,
    'ciphertext': ciphertext,
    'mac': mac,
  };

  static WrappedKeyMaterial fromJson(Map<String, Object?> json) {
    return WrappedKeyMaterial(
      protocolVersion: json['protocol_version'] as int,
      senderX25519PublicKey: json['sender_x25519_public_key'] as String,
      nonce: json['nonce'] as String,
      ciphertext: json['ciphertext'] as String,
      mac: json['mac'] as String,
    );
  }
}

/// An authenticated-encrypted payload (AES-256-GCM).
class EncryptedPayload {
  const EncryptedPayload({
    required this.nonce,
    required this.ciphertext,
    required this.mac,
  });

  final String nonce; // base64
  final String ciphertext; // base64
  final String mac; // base64

  Map<String, Object?> toJson() => {
    'nonce': nonce,
    'ciphertext': ciphertext,
    'mac': mac,
  };

  static EncryptedPayload fromJson(Map<String, Object?> json) {
    return EncryptedPayload(
      nonce: json['nonce'] as String,
      ciphertext: json['ciphertext'] as String,
      mac: json['mac'] as String,
    );
  }
}

abstract interface class ShopKeyManager {
  Future<DevicePublicKeys> getOrCreateDevicePublicKeys();

  Future<Uint8List> getOrCreateShopDataKey(String shopId);

  /// Deletes any stored shop data key and mints a fresh one.
  Future<Uint8List> regenerateShopDataKey(String shopId);

  Future<bool> hasShopDataKey(String shopId);

  Future<void> deleteShopDataKey(String shopId);

  Future<WrappedKeyMaterial> wrapShopDataKey({
    required String shopId,
    required Uint8List recipientX25519PublicKey,
  });

  Future<void> unwrapAndStoreShopDataKey({
    required String shopId,
    required WrappedKeyMaterial material,
  });

  Future<EncryptedPayload> encryptForShop(String shopId, Uint8List plaintext);

  Future<Uint8List> decryptForShop(String shopId, EncryptedPayload payload);

  Future<String> sign(Uint8List bytes);

  Future<bool> verify({
    required Uint8List bytes,
    required String signatureBase64,
    required String ed25519PublicKeyBase64,
  });

  Future<String> currentEd25519PublicKey();
}
