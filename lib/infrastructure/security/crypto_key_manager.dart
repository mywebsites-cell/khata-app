import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../core/security/secret_store.dart';
import '../../features/synchronization/domain/shop_key_manager.dart';

/// X25519 + HKDF-SHA256 + AES-256-GCM + Ed25519 key management.
///
/// Private keys are stored in [SecretStore] (platform secure storage in
/// production). Public keys are derived on demand and are safe to publish.
class CryptoKeyManager implements ShopKeyManager {
  CryptoKeyManager(this._secrets);

  static const _wrapProtocolVersion = 1;
  static const _x25519SeedKey = 'khata.crypto.x25519.seed';
  static const _ed25519SeedKey = 'khata.crypto.ed25519.seed';
  static const _shopKeyPrefix = 'khata.crypto.shop.';

  final SecretStore _secrets;
  final X25519 _x25519 = X25519();
  final Ed25519 _ed25519 = Ed25519();
  final AesGcm _aes = AesGcm.with256bits();
  final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  @override
  Future<DevicePublicKeys> getOrCreateDevicePublicKeys() async {
    final x = await _x25519KeyPair();
    final e = await _ed25519KeyPair();
    final xPublic = await x.extractPublicKey();
    final ePublic = await e.extractPublicKey();
    return DevicePublicKeys(
      x25519PublicKey: base64Encode(xPublic.bytes),
      ed25519PublicKey: base64Encode(ePublic.bytes),
    );
  }

  @override
  Future<String> currentEd25519PublicKey() async {
    final keys = await getOrCreateDevicePublicKeys();
    return keys.ed25519PublicKey;
  }

  /// Loads (or generates and persists) a key pair from a stored seed.
  Future<SimpleKeyPair> _getOrCreateSeedPair({
    required String storageKey,
    required Future<SimpleKeyPair> Function() newKeyPair,
    required Future<SimpleKeyPair> Function(List<int> seed) newKeyPairFromSeed,
  }) async {
    final existing = await _secrets.read(storageKey);
    if (existing != null && existing.isNotEmpty) {
      return newKeyPairFromSeed(base64Decode(existing));
    }
    final pair = await newKeyPair();
    final privateBytes = await pair.extractPrivateKeyBytes();
    await _secrets.write(storageKey, base64Encode(privateBytes));
    return pair;
  }

  Future<SimpleKeyPair> _x25519KeyPair() => _getOrCreateSeedPair(
    storageKey: _x25519SeedKey,
    newKeyPair: _x25519.newKeyPair,
    newKeyPairFromSeed: _x25519.newKeyPairFromSeed,
  );

  Future<SimpleKeyPair> _ed25519KeyPair() => _getOrCreateSeedPair(
    storageKey: _ed25519SeedKey,
    newKeyPair: _ed25519.newKeyPair,
    newKeyPairFromSeed: _ed25519.newKeyPairFromSeed,
  );

  @override
  Future<Uint8List> getOrCreateShopDataKey(String shopId) async {
    final key = '$_shopKeyPrefix$shopId';
    final existing = await _secrets.read(key);
    if (existing != null && existing.isNotEmpty) {
      return Uint8List.fromList(base64Decode(existing));
    }
    final dataKey = await _aes.newSecretKey();
    final bytes = await dataKey.extractBytes();
    await _secrets.write(key, base64Encode(bytes));
    return Uint8List.fromList(bytes);
  }

  @override
  Future<Uint8List> regenerateShopDataKey(String shopId) async {
    await _secrets.delete('$_shopKeyPrefix$shopId');
    return getOrCreateShopDataKey(shopId);
  }

  @override
  Future<bool> hasShopDataKey(String shopId) async {
    final existing = await _secrets.read('$_shopKeyPrefix$shopId');
    return existing != null && existing.isNotEmpty;
  }

  @override
  Future<void> deleteShopDataKey(String shopId) =>
      _secrets.delete('$_shopKeyPrefix$shopId');

  @override
  Future<WrappedKeyMaterial> wrapShopDataKey({
    required String shopId,
    required Uint8List recipientX25519PublicKey,
  }) async {
    final sender = await _x25519KeyPair();
    final senderPublic = await sender.extractPublicKey();
    final dataKey = await getOrCreateShopDataKey(shopId);
    final wrappingKey = await _deriveWrapKey(
      sender,
      recipientX25519PublicKey,
      senderPublic.bytes,
    );
    final box = await _aes.encrypt(
      dataKey,
      secretKey: wrappingKey,
      nonce: _aes.newNonce(),
    );
    return WrappedKeyMaterial(
      protocolVersion: _wrapProtocolVersion,
      senderX25519PublicKey: base64Encode(senderPublic.bytes),
      nonce: base64Encode(box.nonce),
      ciphertext: base64Encode(box.cipherText),
      mac: base64Encode(box.mac.bytes),
    );
  }

  @override
  Future<void> unwrapAndStoreShopDataKey({
    required String shopId,
    required WrappedKeyMaterial material,
  }) async {
    if (material.protocolVersion != _wrapProtocolVersion) {
      throw StateError('Unsupported key-wrap protocol version.');
    }
    final recipient = await _x25519KeyPair();
    final senderPublicBytes = base64Decode(material.senderX25519PublicKey);
    final wrappingKey = await _deriveWrapKey(
      recipient,
      senderPublicBytes,
      senderPublicBytes,
    );
    final box = SecretBox(
      base64Decode(material.ciphertext),
      nonce: base64Decode(material.nonce),
      mac: Mac(base64Decode(material.mac)),
    );
    final dataKey = await _aes.decrypt(box, secretKey: wrappingKey);
    await _secrets.write('$_shopKeyPrefix$shopId', base64Encode(dataKey));
  }

  Future<SecretKey> _deriveWrapKey(
    SimpleKeyPair local,
    List<int> remotePublicKeyBytes,
    List<int> peerPublicKeyBytes,
  ) async {
    final shared = await _x25519.sharedSecretKey(
      keyPair: local,
      remotePublicKey: SimplePublicKey(
        remotePublicKeyBytes,
        type: KeyPairType.x25519,
      ),
    );
    return _hkdf.deriveKey(
      secretKey: shared,
      nonce: peerPublicKeyBytes,
      info: utf8.encode('khata.shopkey.v1'),
    );
  }

  @override
  Future<EncryptedPayload> encryptForShop(
    String shopId,
    Uint8List plaintext,
  ) async {
    final dataKey = await getOrCreateShopDataKey(shopId);
    final box = await _aes.encrypt(
      plaintext,
      secretKey: SecretKey(dataKey),
      nonce: _aes.newNonce(),
    );
    return EncryptedPayload(
      nonce: base64Encode(box.nonce),
      ciphertext: base64Encode(box.cipherText),
      mac: base64Encode(box.mac.bytes),
    );
  }

  @override
  Future<Uint8List> decryptForShop(
    String shopId,
    EncryptedPayload payload,
  ) async {
    final dataKey = await getOrCreateShopDataKey(shopId);
    final box = SecretBox(
      base64Decode(payload.ciphertext),
      nonce: base64Decode(payload.nonce),
      mac: Mac(base64Decode(payload.mac)),
    );
    final decrypted = await _aes.decrypt(box, secretKey: SecretKey(dataKey));
    return Uint8List.fromList(decrypted);
  }

  @override
  Future<String> sign(Uint8List bytes) async {
    final pair = await _ed25519KeyPair();
    final signature = await _ed25519.sign(bytes, keyPair: pair);
    return base64Encode(signature.bytes);
  }

  @override
  Future<bool> verify({
    required Uint8List bytes,
    required String signatureBase64,
    required String ed25519PublicKeyBase64,
  }) async {
    final publicKey = SimplePublicKey(
      base64Decode(ed25519PublicKeyBase64),
      type: KeyPairType.ed25519,
    );
    final signature = Signature(
      base64Decode(signatureBase64),
      publicKey: publicKey,
    );
    return _ed25519.verify(bytes, signature: signature);
  }
}
