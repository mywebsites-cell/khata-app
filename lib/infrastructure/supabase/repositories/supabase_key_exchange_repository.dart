import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/synchronization/domain/key_exchange_repository.dart';
import '../../../features/synchronization/domain/shop_key_manager.dart';
import '../supabase_error_mapper.dart';

class SupabaseKeyExchangeRepository implements KeyExchangeRepository {
  SupabaseKeyExchangeRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DevicePublicKeys?> fetchDevicePublicKeys({
    required String shopId,
    required String deviceId,
  }) {
    return SupabaseErrorMapper.protect<DevicePublicKeys?>(
      operation: 'key_exchange.fetch_public_keys',
      fallbackMessage: 'Unable to fetch device keys.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'get_device_public_keys',
          params: {'p_shop_id': shopId, 'p_device_public_id': deviceId},
        );
        if (rows is! List || rows.isEmpty) return null;
        final map = Map<String, dynamic>.from(rows.first as Map);
        final x = map['x25519_public_key'];
        final e = map['ed25519_public_key'];
        if (x is! String || e is! String || x.isEmpty || e.isEmpty) {
          return null;
        }
        return DevicePublicKeys(x25519PublicKey: x, ed25519PublicKey: e);
      },
    );
  }

  @override
  Future<Map<String, DevicePublicKeys>> fetchApprovedDeviceKeys(String shopId) {
    return SupabaseErrorMapper.protect<Map<String, DevicePublicKeys>>(
      operation: 'key_exchange.fetch_approved_keys',
      fallbackMessage: 'Unable to fetch peer device keys.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'list_approved_device_public_keys',
          params: {'p_shop_id': shopId},
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid device key response.',
          );
        }
        final result = <String, DevicePublicKeys>{};
        for (final raw in rows) {
          final map = Map<String, dynamic>.from(raw as Map);
          final deviceId = map['device_public_id'];
          final x = map['x25519_public_key'];
          final e = map['ed25519_public_key'];
          if (deviceId is String &&
              deviceId.isNotEmpty &&
              x is String &&
              x.isNotEmpty &&
              e is String &&
              e.isNotEmpty) {
            result[deviceId] = DevicePublicKeys(
              x25519PublicKey: x,
              ed25519PublicKey: e,
            );
          }
        }
        return result;
      },
    );
  }

  @override
  Future<List<ReceivedKeyWrap>> fetchMyKeyWraps(String shopId) {
    return SupabaseErrorMapper.protect<List<ReceivedKeyWrap>>(
      operation: 'key_exchange.fetch_wraps',
      fallbackMessage: 'Unable to fetch key material.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        final rows = await _client.rpc(
          'fetch_my_key_wraps',
          params: {'p_shop_id': shopId},
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid key wrap response.',
          );
        }
        return rows
            .map((raw) {
              final map = Map<String, dynamic>.from(raw as Map);
              final encoded = map['wrapped_key'] as String;
              final material = WrappedKeyMaterial.fromJson(
                Map<String, Object?>.from(jsonDecode(encoded) as Map),
              );
              return ReceivedKeyWrap(
                id: map['id'] as String,
                fromDeviceId: map['from_device_id'] as String? ?? '',
                material: material,
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<void> publishKeyWrap({
    required String shopId,
    required String toDeviceId,
    required WrappedKeyMaterial material,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'key_exchange.publish_wrap',
      fallbackMessage: 'Unable to publish key material.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'publish_key_wrap',
          params: {
            'p_shop_id': shopId,
            'p_to_device_id': toDeviceId,
            'p_wrapped_key': jsonEncode(material.toJson()),
          },
        );
      },
    );
  }

  @override
  Future<void> submitDevicePublicKeys({
    required String shopId,
    required String deviceId,
    required DevicePublicKeys keys,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'key_exchange.submit_public_keys',
      fallbackMessage: 'Unable to publish device keys.',
      defaultCategory: AppErrorCategory.authorization,
      action: () async {
        await _client.rpc(
          'submit_device_public_keys',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_x25519_public_key': keys.x25519PublicKey,
            'p_ed25519_public_key': keys.ed25519PublicKey,
          },
        );
      },
    );
  }
}
