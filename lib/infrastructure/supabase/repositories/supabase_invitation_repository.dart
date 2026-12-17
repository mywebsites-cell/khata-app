import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/authentication/domain/invitation_repository.dart';
import '../../../features/authentication/domain/shop_invitation.dart';
import '../supabase_error_mapper.dart';

class SupabaseInvitationRepository implements InvitationRepository {
  SupabaseInvitationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<CreatedInvitation> createInvitation({
    required String shopId,
    int ttlMinutes = 1440,
  }) {
    return SupabaseErrorMapper.protect<CreatedInvitation>(
      operation: 'invitations.create',
      fallbackMessage: 'Unable to create an invitation.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'create_shop_invitation',
          params: {'p_shop_id': shopId, 'p_ttl_minutes': ttlMinutes},
        );
        final map = _firstRow(rows);
        final token = map['token'];
        final code = map['code'];
        final expiresAt = DateTime.tryParse(map['expires_at'] as String? ?? '');
        if (token is! String ||
            token.isEmpty ||
            code is! String ||
            code.isEmpty ||
            expiresAt == null) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid invitation response.',
          );
        }
        return CreatedInvitation(
          token: token,
          code: code,
          expiresAt: expiresAt,
        );
      },
    );
  }

  @override
  Future<List<ShopInvitation>> listInvitations(String shopId) {
    return SupabaseErrorMapper.protect<List<ShopInvitation>>(
      operation: 'invitations.list',
      fallbackMessage: 'Unable to load invitations.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'list_shop_invitations',
          params: {'p_shop_id': shopId},
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid invitation list response.',
          );
        }
        return rows.map((raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          return ShopInvitation(
            id: map['id'] as String,
            status: _status(map['status'] as String?),
            createdAt:
                DateTime.tryParse(map['created_at'] as String? ?? '') ??
                    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            expiresAt:
                DateTime.tryParse(map['expires_at'] as String? ?? '') ??
                    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            usedCount: (map['used_count'] as int?) ?? 0,
            maxUses: (map['max_uses'] as int?) ?? 1,
            code: map['code'] as String?,
            revokedAt: map['revoked_at'] == null
                ? null
                : DateTime.tryParse(map['revoked_at'] as String),
          );
        }).toList(growable: false);
      },
    );
  }

  @override
  Future<String> redeemInvitation(String token) {
    return SupabaseErrorMapper.protect<String>(
      operation: 'invitations.redeem',
      fallbackMessage: 'Unable to join the shop.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final value = await _client.rpc(
          'redeem_shop_invitation',
          params: {'p_token': token},
        );
        if (value is! String || value.isEmpty) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid join response.',
          );
        }
        return value;
      },
    );
  }

  @override
  Future<String> redeemInvitationByCode(String code) {
    return SupabaseErrorMapper.protect<String>(
      operation: 'invitations.redeem',
      fallbackMessage: 'Unable to join the shop.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final value = await _client.rpc(
          'redeem_shop_invitation_by_code',
          params: {'p_code': code},
        );
        if (value is! String || value.isEmpty) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid join response.',
          );
        }
        return value;
      },
    );
  }

  @override
  Future<void> revokeInvitation({
    required String shopId,
    required String invitationId,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'invitations.revoke',
      fallbackMessage: 'Unable to revoke the invitation.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'revoke_shop_invitation',
          params: {'p_shop_id': shopId, 'p_invitation_id': invitationId},
        );
      },
    );
  }

  static Map<String, dynamic> _firstRow(dynamic rows) {
    if (rows is List && rows.isNotEmpty) {
      return Map<String, dynamic>.from(rows.first as Map);
    }
    throw const AppException(
      AppErrorCategory.database,
      'Invalid invitation response.',
    );
  }

  static ShopInvitationStatus _status(String? value) {
    return switch (value) {
      'revoked' => ShopInvitationStatus.revoked,
      'used' => ShopInvitationStatus.used,
      'expired' => ShopInvitationStatus.expired,
      _ => ShopInvitationStatus.pending,
    };
  }
}
