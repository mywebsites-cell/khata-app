import 'shop_invitation.dart';

/// Administrator-scoped invitation management and member redemption.
abstract interface class InvitationRepository {
  Future<CreatedInvitation> createInvitation({
    required String shopId,
    int ttlMinutes = 1440,
  });

  Future<List<ShopInvitation>> listInvitations(String shopId);

  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
  });

  /// Redeems a token for the signed-in user and returns the joined shop ID.
  Future<String> redeemInvitation(String token);

  /// Redeems a 6-digit code for the signed-in user and returns the joined
  /// shop ID.
  Future<String> redeemInvitationByCode(String code);
}
