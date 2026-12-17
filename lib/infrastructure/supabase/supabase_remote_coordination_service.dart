import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/coordination_signal.dart';
import '../../features/synchronization/domain/remote_coordination_service.dart';
import 'supabase_error_mapper.dart';

/// Supabase Realtime-backed signaling channel for WebRTC peer discovery.
///
/// Only SDP/ICE connection metadata is relayed through the `sync_signals`
/// table. Business records, keys, and tokens are never placed here. The
/// server-side `signals_select_peer` row-level-security policy and
/// `send_sync_signal` RPC enforce that both parties are approved members of
/// the same shop.
class SupabaseRemoteCoordinationService implements RemoteCoordinationService {
  SupabaseRemoteCoordinationService(this._client);

  final SupabaseClient _client;

  @override
  Stream<CoordinationSignal> watchSignals({
    required String shopId,
    required String deviceId,
  }) {
    final controller = StreamController<CoordinationSignal>();
    RealtimeChannel? channel;

    controller.onListen = () {
      channel = _client
          .channel('sync_signals_$deviceId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'sync_signals',
            filters: [
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'shop_id',
                value: shopId,
              ),
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'to_device_id',
                value: deviceId,
              ),
            ],
            callback: (payload) {
              if (controller.isClosed) return;
              controller.add(_toSignal(payload.newRecord));
            },
          )
          .subscribe();
    };

    controller.onCancel = () async {
      final active = channel;
      if (active != null) {
        await _client.removeChannel(active);
      }
    };

    return controller.stream;
  }

  static CoordinationSignal _toSignal(Map<String, dynamic> record) {
    final rawPayload = record['payload'];
    final payload = rawPayload is Map
        ? Map<String, Object?>.from(rawPayload)
        : <String, Object?>{};
    return CoordinationSignal(
      shopId: record['shop_id'] as String? ?? '',
      fromDeviceId: record['from_device_id'] as String? ?? '',
      toDeviceId: record['to_device_id'] as String? ?? '',
      type: record['signal_type'] as String? ?? '',
      sessionId: payload['session_id'] as String?,
      payload: payload,
    );
  }

  @override
  Future<void> sendSignal(CoordinationSignal signal) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'coordination.send_signal',
      fallbackMessage: 'Unable to reach the peer device.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final payload = Map<String, Object?>.from(signal.payload);
        final sessionId = signal.sessionId;
        if (sessionId != null) {
          payload['session_id'] = sessionId;
        }
        await _client.rpc(
          'send_sync_signal',
          params: {
            'p_shop_id': signal.shopId,
            'p_from_device_id': signal.fromDeviceId,
            'p_to_device_id': signal.toDeviceId,
            'p_signal_type': signal.type,
            'p_payload': payload,
          },
        );
      },
    );
  }
}
