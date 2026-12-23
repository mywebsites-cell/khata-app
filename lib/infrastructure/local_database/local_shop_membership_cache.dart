import '../../features/authentication/domain/shop_membership.dart';
import 'khata_database.dart';

class LocalShopMembershipCache {
  const LocalShopMembershipCache(this._database);

  final KhataDatabase _database;

  Future<void> replaceForUser(
    String userId,
    List<ShopMembership> memberships,
  ) async {
    await _database.transaction(() async {
      await (_database.delete(
        _database.cachedShopMemberships,
      )..where((row) => row.userId.equals(userId))).go();
      for (final membership in memberships) {
        if (membership.status != ShopMembershipStatus.active) continue;
        await _database
            .into(_database.cachedShopMemberships)
            .insert(
              CachedShopMembershipsCompanion.insert(
                userId: userId,
                shopId: membership.shopId,
                shopName: membership.shopName,
                role: membership.role.name,
              ),
            );
      }
    });
  }

  Future<List<ShopMembership>> forUser(String userId) async {
    final rows = await (_database.select(
      _database.cachedShopMemberships,
    )..where((row) => row.userId.equals(userId))).get();
    return rows
        .map(
          (row) => ShopMembership(
            shopId: row.shopId,
            shopName: row.shopName,
            role: switch (row.role) {
              'administrator' => ShopMembershipRole.administrator,
              'member' => ShopMembershipRole.member,
              _ => throw StateError('Invalid cached shop role.'),
            },
            status: ShopMembershipStatus.active,
          ),
        )
        .toList(growable: false);
  }
}
