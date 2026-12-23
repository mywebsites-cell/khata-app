enum ShopMembershipRole { administrator, member }

enum ShopMembershipStatus { invited, active, suspended, revoked }

class ShopMembership {
  const ShopMembership({
    required this.shopId,
    required this.shopName,
    required this.role,
    required this.status,
  });

  final String shopId;
  final String shopName;
  final ShopMembershipRole role;
  final ShopMembershipStatus status;

  bool get isAdministrator => role == ShopMembershipRole.administrator;
}

class ShopMember {
  const ShopMember({
    required this.userId,
    required this.role,
    required this.status,
    required this.createdAt,
    this.removalPending = false,
    this.displayName,
    this.revokedAt,
  });

  final String userId;
  final ShopMembershipRole role;
  final ShopMembershipStatus status;
  final DateTime createdAt;
  final bool removalPending;
  final String? displayName;
  final DateTime? revokedAt;
}

enum ShopMemberAccessState { active, removalPending, revoked }
