import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/authentication/domain/membership_repository.dart';
import '../../../features/authentication/domain/shop_membership.dart';
import '../supabase_error_mapper.dart';

class SupabaseMembershipRepository implements MembershipRepository {
  SupabaseMembershipRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> revokeMember({required String shopId, required String userId}) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'memberships.revoke',
      fallbackMessage: 'Unable to revoke this member.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'revoke_shop_member',
          params: {'p_shop_id': shopId, 'p_user_id': userId},
        );
      },
    );
  }

  @override
  Future<List<ShopMember>> listMembers(String shopId) {
    return SupabaseErrorMapper.protect<List<ShopMember>>(
      operation: 'memberships.list_members',
      fallbackMessage: 'Unable to load members.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'list_shop_members',
          params: {'p_shop_id': shopId},
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid member list response.',
          );
        }
        return rows
            .map((raw) {
              final map = Map<String, dynamic>.from(raw as Map);
              return ShopMember(
                userId: map['user_id'] as String,
                role: map['role'] == 'administrator'
                    ? ShopMembershipRole.administrator
                    : ShopMembershipRole.member,
                status: map['status'] == 'active'
                    ? ShopMembershipStatus.active
                    : _membershipStatus(map['status'] as String?),
                createdAt:
                    DateTime.tryParse(map['created_at'] as String? ?? '') ??
                    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
                displayName: map['display_name'] as String?,
                revokedAt: map['revoked_at'] == null
                    ? null
                    : DateTime.tryParse(map['revoked_at'] as String),
              );
            })
            .toList(growable: false);
      },
    );
  }

  static ShopMembershipStatus _membershipStatus(String? value) {
    return switch (value) {
      'invited' => ShopMembershipStatus.invited,
      'suspended' => ShopMembershipStatus.suspended,
      'revoked' => ShopMembershipStatus.revoked,
      _ => ShopMembershipStatus.active,
    };
  }

  @override
  Future<String> createMyShop({required String shopName}) {
    return SupabaseErrorMapper.protect<String>(
      operation: 'memberships.create_shop',
      fallbackMessage: 'Unable to create the shop.',
      action: () async {
        final value = await _client.rpc(
          'create_my_shop',
          params: {'p_shop_name': shopName.trim()},
        );
        if (value is! String || value.isEmpty) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid shop creation response.',
          );
        }
        return value;
      },
    );
  }

  @override
  Future<List<ShopMembership>> listMyShops() {
    return SupabaseErrorMapper.protect<List<ShopMembership>>(
      operation: 'memberships.list',
      fallbackMessage: 'Unable to load your shops.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc('list_my_shops');
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid membership response.',
          );
        }
        return rows
            .map((raw) {
              if (raw is! Map) {
                throw const AppException(
                  AppErrorCategory.database,
                  'Invalid membership response.',
                );
              }
              final map = Map<String, dynamic>.from(raw);
              return ShopMembership(
                shopId: map['shop_id'] as String,
                shopName: map['shop_name'] as String? ?? 'Shop Khata',
                role: map['role'] == 'administrator'
                    ? ShopMembershipRole.administrator
                    : ShopMembershipRole.member,
                status: map['membership_status'] == 'active'
                    ? ShopMembershipStatus.active
                    : ShopMembershipStatus.revoked,
              );
            })
            .toList(growable: false);
      },
    );
  }
}
