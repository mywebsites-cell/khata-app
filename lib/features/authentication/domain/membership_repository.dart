import 'shop_membership.dart';

abstract interface class MembershipRepository {
  Future<List<ShopMembership>> listMyShops();
  Future<String> createMyShop({required String shopName});
  Future<void> requestMemberRemoval({
    required String shopId,
    required String userId,
  });
  Future<void> acknowledgeMemberRemovalSync({
    required String shopId,
    required String deviceId,
  });
  Future<void> finalizeMemberRemoval({
    required String shopId,
    required String userId,
  });
  Future<ShopMemberAccessState> getMemberAccessState(String shopId);
  Future<List<ShopMember>> listMembers(String shopId);
}
