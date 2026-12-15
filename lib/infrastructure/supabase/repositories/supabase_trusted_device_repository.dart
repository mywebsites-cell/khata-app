import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/synchronization/domain/trusted_device.dart';
import '../../../features/synchronization/domain/trusted_device_repository.dart';
import '../supabase_error_mapper.dart';

class SupabaseTrustedDeviceRepository implements TrustedDeviceRepository {
  SupabaseTrustedDeviceRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String> register({
    required String shopId,
    required String deviceId,
    String? displayName,
    String? platform,
    String? appVersion,
  }) {
    return SupabaseErrorMapper.protect<String>(
      operation: 'device.register',
      fallbackMessage: 'Unable to register this device.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final value = await _client.rpc(
          'register_trusted_device',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_display_name': displayName,
            'p_platform': platform,
            'p_app_version': appVersion,
          },
        );
        if (value is! String || value.isEmpty) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid device registration response.',
          );
        }
        return value;
      },
    );
  }

  @override
  Future<List<TrustedDevice>> listDevices(String shopId) {
    return SupabaseErrorMapper.protect<List<TrustedDevice>>(
      operation: 'device.list',
      fallbackMessage: 'Unable to load devices.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'list_shop_devices',
          params: {'p_shop_id': shopId},
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid device list response.',
          );
        }
        return rows.map((raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          return TrustedDevice(
            registrationId: map['device_id'] as String,
            ownerUserId: map['owner_user_id'] as String,
            deviceId: map['device_public_id'] as String,
            status: _deviceStatus(map['status'] as String?),
            createdAt:
                DateTime.tryParse(map['created_at'] as String? ?? '') ??
                    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            displayName: map['display_name'] as String?,
            platform: map['platform'] as String?,
            appVersion: map['app_version'] as String?,
            lastSeenAt: map['last_seen_at'] == null
                ? null
                : DateTime.tryParse(map['last_seen_at'] as String),
            approvedAt: map['approved_at'] == null
                ? null
                : DateTime.tryParse(map['approved_at'] as String),
            revokedAt: map['revoked_at'] == null
                ? null
                : DateTime.tryParse(map['revoked_at'] as String),
          );
        }).toList(growable: false);
      },
    );
  }

  static TrustedDeviceStatus _deviceStatus(String? value) {
    return switch (value) {
      'approved' => TrustedDeviceStatus.approved,
      'revoked' => TrustedDeviceStatus.revoked,
      _ => TrustedDeviceStatus.pending,
    };
  }

  @override
  Future<void> approve({required String deviceRegistrationId}) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'device.approve',
      fallbackMessage: 'Unable to approve this device.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'approve_trusted_device',
          params: {'p_device_id': deviceRegistrationId},
        );
      },
    );
  }

  @override
  Future<void> revoke({required String deviceRegistrationId}) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'device.revoke',
      fallbackMessage: 'Unable to revoke this device.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'revoke_trusted_device',
          params: {'p_device_id': deviceRegistrationId},
        );
      },
    );
  }
}
