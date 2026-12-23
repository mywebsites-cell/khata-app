import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khata_app/features/authentication/domain/shop_membership.dart';
import 'package:khata_app/infrastructure/local_database/khata_database.dart';
import 'package:khata_app/infrastructure/local_database/local_shop_membership_cache.dart';

void main() {
  test('caches active memberships separately for each user', () async {
    final database = KhataDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final cache = LocalShopMembershipCache(database);

    await cache.replaceForUser('user-1', const [
      ShopMembership(
        shopId: 'shop-admin',
        shopName: 'Admin Shop',
        role: ShopMembershipRole.administrator,
        status: ShopMembershipStatus.active,
      ),
      ShopMembership(
        shopId: 'shop-revoked',
        shopName: 'Revoked Shop',
        role: ShopMembershipRole.member,
        status: ShopMembershipStatus.revoked,
      ),
    ]);

    final cached = await cache.forUser('user-1');
    expect(cached, hasLength(1));
    expect(cached.single.shopId, 'shop-admin');
    expect(cached.single.role, ShopMembershipRole.administrator);
    expect(cached.single.status, ShopMembershipStatus.active);
    expect(await cache.forUser('user-2'), isEmpty);

    await cache.replaceForUser('user-1', const []);
    expect(await cache.forUser('user-1'), isEmpty);
  });
}
