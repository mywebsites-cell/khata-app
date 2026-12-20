import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exception.dart';
import '../../../features/synchronization/domain/shop_key_manager.dart';
import '../../../features/synchronization/domain/shop_sync_snapshot.dart';
import '../../../features/synchronization/domain/sync_relay_repository.dart';
import '../supabase_error_mapper.dart';

class SupabaseSyncRelayRepository implements SyncRelayRepository {
  SupabaseSyncRelayRepository(this._client);

  static const _bucket = 'shop-sync-relay';

  final SupabaseClient _client;

  @override
  Future<ShopSyncSnapshot> fetchSnapshot({
    required String shopId,
    required String deviceId,
  }) {
    return SupabaseErrorMapper.protect<ShopSyncSnapshot>(
      operation: 'sync_relay.fetch_snapshot',
      fallbackMessage: 'Unable to fetch the latest shop snapshot.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final response = await _client.rpc(
          'get_shop_sync_snapshot',
          params: {'p_shop_id': shopId, 'p_device_id': deviceId},
        );
        if (response is! List || response.isEmpty || response.first is! Map) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid shop snapshot response.',
          );
        }
        final row = Map<String, dynamic>.from(response.first as Map);
        final rawVector = row['sequence_vector'];
        if (rawVector is! Map) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid snapshot sequence vector.',
          );
        }
        final vector = <String, int>{};
        for (final entry in rawVector.entries) {
          final value = entry.value;
          final sequence = value is int
              ? value
              : value is String
              ? int.tryParse(value)
              : null;
          if (entry.key is! String || sequence == null || sequence < 0) {
            throw const AppException(
              AppErrorCategory.database,
              'Invalid snapshot sequence vector.',
            );
          }
          vector[entry.key as String] = sequence;
        }
        final rawPayload = row['encrypted_payload'];
        final rawSnapshotId = row['snapshot_id'];
        final rawGeneration = row['generation'];
        final requiresSnapshot = row['requires_snapshot'];
        if (requiresSnapshot is! bool) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid snapshot freshness response.',
          );
        }
        if (rawSnapshotId == null) {
          if (rawGeneration != null || rawPayload != null) {
            throw const AppException(
              AppErrorCategory.database,
              'Incomplete shop snapshot response.',
            );
          }
          return ShopSyncSnapshot(
            snapshotId: null,
            generation: null,
            sequenceVector: vector,
            payload: null,
            requiresSnapshot: requiresSnapshot,
          );
        }
        if (rawSnapshotId is! String ||
            rawGeneration is! int ||
            rawGeneration <= 0 ||
            rawPayload is! Map) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid shop snapshot response.',
          );
        }
        return ShopSyncSnapshot(
          snapshotId: rawSnapshotId,
          generation: rawGeneration,
          sequenceVector: vector,
          payload: EncryptedPayload.fromJson(
            Map<String, Object?>.from(rawPayload),
          ),
          requiresSnapshot: requiresSnapshot,
        );
      },
    );
  }

  @override
  Future<PublishedShopSnapshot> publishSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required Map<String, int> sequenceVector,
    required EncryptedPayload payload,
  }) {
    return SupabaseErrorMapper.protect<PublishedShopSnapshot>(
      operation: 'sync_relay.publish_snapshot',
      fallbackMessage: 'Unable to update the shop snapshot.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final response = await _client.rpc(
          'publish_shop_sync_snapshot',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_snapshot_id': snapshotId,
            'p_sequence_vector': sequenceVector,
            'p_encrypted_payload': payload.toJson(),
          },
        );
        if (response is! Map) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid shop snapshot publish response.',
          );
        }
        final result = Map<String, dynamic>.from(response);
        final generation = result['generation'];
        if (generation is! int || generation <= 0) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid shop snapshot publish response.',
          );
        }
        return PublishedShopSnapshot(generation: generation);
      },
    );
  }

  @override
  Future<List<String>> acknowledgeSnapshot({
    required String shopId,
    required String deviceId,
    required String snapshotId,
    required int generation,
  }) {
    return SupabaseErrorMapper.protect<List<String>>(
      operation: 'sync_relay.acknowledge_snapshot',
      fallbackMessage: 'Unable to confirm the shop snapshot.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final response = await _client.rpc(
          'acknowledge_shop_sync_snapshot',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_snapshot_id': snapshotId,
            'p_generation': generation,
          },
        );
        if (response is! Map ||
            response['pruned_event_ids'] is! List ||
            (response['pruned_event_ids'] as List).any(
              (eventId) => eventId is! String,
            )) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid snapshot acknowledgment response.',
          );
        }
        return (response['pruned_event_ids'] as List).cast<String>();
      },
    );
  }

  @override
  Future<void> uploadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required ShopSnapshotAttachment attachment,
    required Uint8List encryptedBytes,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'sync_relay.upload_snapshot_attachment',
      fallbackMessage: 'Unable to upload a snapshot image.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        await _client.storage
            .from(_bucket)
            .uploadBinary(
              _snapshotAttachmentPath(shopId, snapshotId, attachment.id),
              encryptedBytes,
              fileOptions: const FileOptions(
                contentType: 'application/octet-stream',
                upsert: true,
              ),
            );
      },
    );
  }

  @override
  Future<Uint8List?> downloadSnapshotAttachment({
    required String shopId,
    required String snapshotId,
    required String attachmentId,
  }) {
    return SupabaseErrorMapper.protect<Uint8List?>(
      operation: 'sync_relay.download_snapshot_attachment',
      fallbackMessage: 'Unable to download a snapshot image.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        try {
          return await _client.storage
              .from(_bucket)
              .download(
                _snapshotAttachmentPath(shopId, snapshotId, attachmentId),
              );
        } on StorageException catch (error) {
          if (error.statusCode == '404') return null;
          rethrow;
        }
      },
    );
  }

  @override
  Future<int> processStorageCleanupQueue({
    required String shopId,
    required String deviceId,
    int limit = 20,
  }) {
    if (limit < 1 || limit > 100) {
      throw ArgumentError.value(limit, 'limit', 'Must be between 1 and 100.');
    }
    return SupabaseErrorMapper.protect<int>(
      operation: 'sync_relay.process_storage_cleanup',
      fallbackMessage: 'Unable to clean up old encrypted shop images.',
      defaultCategory: AppErrorCategory.storage,
      action: () async {
        var processed = 0;
        for (var index = 0; index < limit; index++) {
          final response = await _client.rpc(
            'claim_sync_relay_storage_cleanup',
            params: {'p_shop_id': shopId, 'p_device_id': deviceId},
          );
          if (response is! List) {
            throw const AppException(
              AppErrorCategory.database,
              'Invalid storage cleanup response.',
            );
          }
          if (response.isEmpty) break;
          if (response.length != 1 || response.first is! Map) {
            throw const AppException(
              AppErrorCategory.database,
              'Invalid storage cleanup response.',
            );
          }

          final job = Map<String, dynamic>.from(response.first as Map);
          final rawId = job['cleanup_id'];
          final cleanupId = rawId is int
              ? rawId
              : rawId is String
              ? int.tryParse(rawId)
              : null;
          final prefix = job['object_prefix'];
          if (cleanupId == null ||
              cleanupId <= 0 ||
              prefix is! String ||
              !prefix.startsWith('$shopId/') ||
              prefix.split('/').any((part) => part == '.' || part == '..')) {
            throw const AppException(
              AppErrorCategory.database,
              'Invalid storage cleanup job.',
            );
          }

          await _deletePrefix(prefix);
          final completed = await _client.rpc(
            'complete_sync_relay_storage_cleanup',
            params: {
              'p_shop_id': shopId,
              'p_device_id': deviceId,
              'p_cleanup_id': cleanupId,
            },
          );
          if (completed is! bool || !completed) {
            throw const AppException(
              AppErrorCategory.database,
              'Storage cleanup lease expired before completion.',
            );
          }
          processed++;
        }
        return processed;
      },
    );
  }

  @override
  Future<bool> uploadEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
    required int sequence,
    required EncryptedPayload payload,
  }) {
    return SupabaseErrorMapper.protect<bool>(
      operation: 'sync_relay.upload_event',
      fallbackMessage: 'Unable to queue an encrypted shop update.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final response = await _client.rpc(
          'upload_sync_relay_event',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_event_id': eventId,
            'p_sequence': sequence,
            'p_encrypted_payload': payload.toJson(),
          },
        );
        if (response is! bool) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid encrypted update upload response.',
          );
        }
        return response;
      },
    );
  }

  @override
  Future<List<EncryptedRelayEvent>> fetchPendingEvents({
    required String shopId,
    required String deviceId,
    int limit = 100,
  }) {
    return SupabaseErrorMapper.protect<List<EncryptedRelayEvent>>(
      operation: 'sync_relay.fetch_events',
      fallbackMessage: 'Unable to fetch encrypted shop updates.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final rows = await _client.rpc(
          'fetch_pending_sync_relay_events',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_limit': limit,
          },
        );
        if (rows is! List) {
          throw const AppException(
            AppErrorCategory.database,
            'Invalid encrypted update response.',
          );
        }
        return rows
            .map((raw) {
              final row = Map<String, dynamic>.from(raw as Map);
              final rawPayload = row['encrypted_payload'];
              if (rawPayload is! Map) {
                throw const AppException(
                  AppErrorCategory.database,
                  'Invalid encrypted update payload.',
                );
              }
              final payload = Map<String, Object?>.from(rawPayload);
              final sequence = row['event_sequence'];
              if (sequence is! int) {
                throw const AppException(
                  AppErrorCategory.database,
                  'Invalid encrypted update sequence.',
                );
              }
              final createdAt = DateTime.tryParse(
                row['created_at'] as String? ?? '',
              );
              if (createdAt == null) {
                throw const AppException(
                  AppErrorCategory.database,
                  'Invalid encrypted update timestamp.',
                );
              }
              return EncryptedRelayEvent(
                eventId: row['event_id'] as String,
                senderDeviceId: row['sender_device_id'] as String,
                sequence: sequence,
                payload: EncryptedPayload.fromJson(payload),
                createdAt: createdAt.toUtc(),
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Future<void> acknowledgeEvent({
    required String shopId,
    required String deviceId,
    required String eventId,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'sync_relay.acknowledge_event',
      fallbackMessage: 'Unable to confirm a received shop update.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        await _client.rpc(
          'acknowledge_sync_relay_event',
          params: {
            'p_shop_id': shopId,
            'p_device_id': deviceId,
            'p_event_id': eventId,
          },
        );
      },
    );
  }

  @override
  Future<void> uploadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
    required Uint8List encryptedBytes,
  }) {
    return SupabaseErrorMapper.protect<void>(
      operation: 'sync_relay.upload_attachment',
      fallbackMessage: 'Unable to queue an encrypted shop image.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final objectPath = _attachmentPath(shopId, eventId, attachmentId);
        final existing = await _client.storage
            .from(_bucket)
            .list(path: '$shopId/$eventId');
        if (existing.any((item) => item.name == '$attachmentId.bin')) return;
        await _client.storage
            .from(_bucket)
            .uploadBinary(
              objectPath,
              encryptedBytes,
              fileOptions: const FileOptions(
                contentType: 'application/octet-stream',
                upsert: true,
              ),
            );
      },
    );
  }

  @override
  Future<Uint8List?> downloadAttachment({
    required String shopId,
    required String eventId,
    required String attachmentId,
  }) {
    return SupabaseErrorMapper.protect<Uint8List?>(
      operation: 'sync_relay.download_attachment',
      fallbackMessage: 'Unable to download an encrypted shop image.',
      defaultCategory: AppErrorCategory.network,
      action: () async {
        final path = _attachmentPath(shopId, eventId, attachmentId);
        try {
          return await _client.storage.from(_bucket).download(path);
        } on StorageException catch (error) {
          if (error.statusCode == '404') return null;
          rethrow;
        }
      },
    );
  }

  @override
  Stream<void> watchShopEvents(String shopId) {
    final controller = StreamController<void>();
    RealtimeChannel? channel;
    controller.onListen = () {
      channel = _client
          .channel('sync_relay_$shopId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'sync_relay_events',
            filters: [
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'shop_id',
                value: shopId,
              ),
            ],
            callback: (_) {
              if (!controller.isClosed) controller.add(null);
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'shop_sync_snapshots',
            filters: [
              PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'shop_id',
                value: shopId,
              ),
            ],
            callback: (_) {
              if (!controller.isClosed) controller.add(null);
            },
          )
          .subscribe();
    };
    controller.onCancel = () async {
      final active = channel;
      if (active != null) await _client.removeChannel(active);
    };
    return controller.stream;
  }

  static String _attachmentPath(
    String shopId,
    String eventId,
    String attachmentId,
  ) => '$shopId/$eventId/$attachmentId.bin';

  static String _snapshotAttachmentPath(
    String shopId,
    String snapshotId,
    String attachmentId,
  ) => '$shopId/snapshots/$snapshotId/$attachmentId.bin';

  Future<void> _deletePrefix(String prefix) async {
    final bucket = _client.storage.from(_bucket);
    while (true) {
      final files = await bucket.list(
        path: prefix,
        searchOptions: const SearchOptions(limit: 100, offset: 0),
      );
      if (files.isEmpty) return;
      await bucket.remove(
        files.map((file) => '$prefix/${file.name}').toList(growable: false),
      );
    }
  }
}
