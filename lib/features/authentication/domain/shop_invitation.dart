/// Versioned QR invitation payload. Contains only a protocol version and an
/// opaque high-entropy token — never passwords, access tokens, keys, or
/// plaintext business data.
class InvitationPayload {
  const InvitationPayload({required this.version, required this.token});

  static const currentVersion = 1;

  final int version;
  final String token;

  /// Returns just the token when [raw] is a well-formed invitation, otherwise
  /// null. Used to hold an invitation before the user has signed in.
  static String? tryParseToken(String raw) {
    try {
      return parse(raw).token;
    } on FormatException {
      return null;
    }
  }

  static InvitationPayload parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'khata-join') {
      throw const FormatException('Not a valid Khata invitation.');
    }
    final version = int.tryParse(uri.host) ?? -1;
    if (version != currentVersion) {
      throw FormatException('Unsupported invitation version: ${uri.host}');
    }
    final token = uri.queryParameters['t'];
    if (token == null || token.isEmpty) {
      throw const FormatException('Invitation token is missing.');
    }
    if (!RegExp(r'^[a-f0-9]{40,128}$').hasMatch(token)) {
      throw const FormatException('Invitation token is malformed.');
    }
    return InvitationPayload(version: version, token: token);
  }

  String encode() => 'khata-join://$version/?t=${Uri.encodeComponent(token)}';

  Map<String, Object?> toJson() => {'v': version, 't': token};

  @override
  String toString() => encode();
}

enum ShopInvitationStatus { pending, revoked, used, expired }

class ShopInvitation {
  const ShopInvitation({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    required this.usedCount,
    required this.maxUses,
    this.code,
    this.revokedAt,
  });

  final String id;
  final ShopInvitationStatus status;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int usedCount;
  final int maxUses;
  final String? code;
  final DateTime? revokedAt;

  bool get isUsable =>
      status == ShopInvitationStatus.pending &&
      expiresAt.isAfter(DateTime.now().toUtc());
}

class CreatedInvitation {
  const CreatedInvitation({
    required this.token,
    required this.code,
    required this.expiresAt,
  });

  final String token;

  /// Six-digit code the joining user can type instead of scanning the QR.
  final String code;
  final DateTime expiresAt;

  InvitationPayload get payload => InvitationPayload(
    version: InvitationPayload.currentVersion,
    token: token,
  );
}

/// Serialized (but not yet wrapped) representation used by the key exchange.
class KeyExchangeHandshake {
  const KeyExchangeHandshake({
    required this.deviceId,
    required this.x25519PublicKey,
    required this.ed25519PublicKey,
  });

  final String deviceId;
  final String x25519PublicKey;
  final String ed25519PublicKey;
}
