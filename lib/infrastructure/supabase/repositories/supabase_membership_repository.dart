import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/authentication/domain/membership_repository.dart';
import '../../../features/authentication/domain/shop_membership.dart';
import '../../local_database/local_shop_membership_cache.dart';
import '../supabase_error_mapper.dart';

class SupabaseMembershipRepository implements MembershipRepository {
  SupabaseMembershipRepository(this._client, {LocalShopMembershipCache? cache})
    : _cache = cache;

  final SupabaseClient _client;
  final LocalShopMembershipCache? _cache;

  @override
  Future<void> requestMemberRemoval({
    required String shopId,
    required String userId,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'memberships.request_removal',
      fallbackMessage: 'Unable to request member removal.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'request_shop_member_removal',
          params: {'p_shop_id': shopId, 'p_user_id': userId},
        );
      },
    );
  }

  @override
  Future<void> acknowledgeMemberRemovalSync({
    required String shopId,
    required String deviceId,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'memberships.acknowledge_removal_sync',
      fallbackMessage: 'Unable to confirm this device has synchronized.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'acknowledge_shop_member_removal_sync',
          params: {'p_shop_id': shopId, 'p_device_id': deviceId},
        );
      },
    );
  }

  @override
  Future<void> finalizeMemberRemoval({
    required String shopId,
    required String userId,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'memberships.finalize_removal',
      fallbackMessage:
          'Removal is waiting for all member devices and the owner to sync.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'finalize_shop_member_removal',
          params: {'p_shop_id': shopId, 'p_user_id': userId},
        );
      },
    );
  }

  @override
  Future<ShopMemberAccessState> getMemberAccessState(String shopId) {
    return SupabaseErrorMapper.protect<ShopMemberAccessState>(
      operation: 'memberships.get_access_state',
      fallbackMessage: 'Unable to verify access to this shop.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final response = await _client.rpc(
          'get_shop_member_access_state',
          params: {'p_shop_id': shopId},
        );
        return switch (response) {
          'active' => ShopMemberAccessState.active,
          'removal_pending' => ShopMemberAccessState.removalPending,
          'revoked' => ShopMemberAccessState.revoked,
          _ => throw const AppException(
            AppErrorCategory.database,
            'Invalid shop access state response.',
          ),
        };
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
                removalPending: map['removal_pending'] == true,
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
        try {
          final memberships = await _fetchMyShops();
          final userId = _client.auth.currentUser?.id;
          if (userId != null) {
            await _cache?.replaceForUser(userId, memberships);
          }
          return memberships;
        } catch (error) {
          if (!_isNetworkError(error)) rethrow;
          final userId = _client.auth.currentUser?.id;
          if (userId == null) rethrow;
          final cached = await _cache?.forUser(userId) ?? const [];
          if (cached.isEmpty) rethrow;
          return cached;
        }
      },
    );
  }

  Future<List<ShopMembership>> _fetchMyShops() async {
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
  }

  static bool _isNetworkError(Object error) {
    return error is SocketException ||
        error is TimeoutException ||
        error is HttpException ||
        error is ClientException ||
        error is AppException && error.category == AppErrorCategory.network;
  }
}
