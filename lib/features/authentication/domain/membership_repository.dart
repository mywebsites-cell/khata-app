import 'shop_membership.dart';

abstract interface class MembershipRepository {
  Future<List<ShopMembership>> listMyShops();
  Future<String> createMyShop({required String shopName});
  Future<void> revokeMember({required String shopId, required String userId});
  Future<List<ShopMember>> listMembers(String shopId);
}
