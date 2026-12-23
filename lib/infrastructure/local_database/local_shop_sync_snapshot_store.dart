import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../features/synchronization/domain/shop_sync_snapshot.dart';
import '../../features/synchronization/domain/sync_event.dart';
import 'khata_database.dart';
import 'local_attachment_repository.dart';

class LocalShopSyncSnapshotStore implements ShopSnapshotStore {
  LocalShopSyncSnapshotStore(this._database, this._attachments);

  final KhataDatabase _database;
  final LocalAttachmentRepository _attachments;

  @override
  Future<void> eraseShop(String shopId) async {
    final paths = await _database.eraseShopData(shopId);
    for (final localPath in paths) {
      await _attachments.deleteAttachment(localPath);
    }
  }

  @override
  Future<ShopSnapshotDocument> exportShop(String shopId) async {
    final shop = await (_database.select(
      _database.shops,
    )..where((row) => row.id.equals(shopId))).getSingleOrNull();
    if (shop == null) {
      throw const AppException(
        AppErrorCategory.businessRule,
        'The shop is not available on this device.',
      );
    }

    final customers = await (_database.select(
      _database.customers,
    )..where((row) => row.shopId.equals(shopId))).get();
    final entries = await (_database.select(
      _database.entries,
    )..where((row) => row.shopId.equals(shopId))).get();
    final sequences = await (_database.select(
      _database.deviceSequences,
    )..where((row) => row.shopId.equals(shopId))).get();
    final heads = await (_database.select(
      _database.eventEntityHeads,
    )..where((row) => row.shopId.equals(shopId))).get();

    final attachments = <ShopSnapshotAttachment>[];
    final customerRows = <Map<String, Object?>>[];
    for (final customer in customers) {
      final photo = await _exportAttachment(
        entityType: 'customer',
        entityId: customer.id,
        localPath: customer.photoPath,
      );
      if (photo != null) attachments.add(photo);
      customerRows.add({
        'id': customer.id,
        'name': customer.name,
        'phone': customer.phone,
        'photo_url': customer.photoUrl,
        'photo_attachment_id': photo?.id,
        'balance_minor': customer.balanceMinor,
        'created_at_utc_micros': customer.createdAtUtcMicros,
        'updated_at_utc_micros': customer.updatedAtUtcMicros,
        'revision': customer.revision,
        'deleted_at_utc_micros': customer.deletedAtUtcMicros,
      });
    }

    final entryRows = <Map<String, Object?>>[];
    for (final entry in entries) {
      final receipt = await _exportAttachment(
        entityType: 'entry',
        entityId: entry.id,
        localPath: entry.receiptPath,
      );
      if (receipt != null) attachments.add(receipt);
      entryRows.add({
        'id': entry.id,
        'customer_id': entry.customerId,
        'type': entry.type,
        'amount_minor': entry.amountMinor,
        'note': entry.note,
        'receipt_url': entry.receiptUrl,
        'receipt_attachment_id': receipt?.id,
        'created_at_utc_micros': entry.createdAtUtcMicros,
        'created_by': entry.createdBy,
        'revision': entry.revision,
        'deleted_at_utc_micros': entry.deletedAtUtcMicros,
      });
    }

    final headRows = <Map<String, Object?>>[];
    for (final head in heads) {
      final eventData = await (_database.select(
        _database.syncEvents,
      )..where((row) => row.eventId.equals(head.eventId))).getSingleOrNull();
      if (eventData == null) {
        throw const AppException(
          AppErrorCategory.database,
          'A shop snapshot is missing an entity history record.',
        );
      }
      final eventJson = jsonDecode(eventData.payloadJson);
      final event = _syncEventJson(eventData, eventJson);
      headRows.add({
        'entity_type': head.entityType,
        'entity_id': head.entityId,
        'device_id': head.deviceId,
        'sequence': head.sequence,
        'event_id': head.eventId,
        'event': event,
      });
    }

    return ShopSnapshotDocument(
      shopId: shopId,
      sequenceVector: {
        for (final sequence in sequences)
          sequence.deviceId: sequence.lastSequence,
      },
      state: {
        'shop': {
          'id': shop.id,
          'shop_name': shop.shopName,
          'country_code': shop.countryCode,
          'currency_symbol': shop.currencySymbol,
          'whatsapp_template': shop.whatsappTemplate,
          'updated_at_utc_micros': shop.updatedAtUtcMicros,
          'revision': shop.revision,
        },
        'customers': customerRows,
        'entries': entryRows,
        'event_heads': headRows,
      },
      attachments: attachments,
    );
  }

  Future<ShopSnapshotAttachment?> _exportAttachment({
    required String entityType,
    required String entityId,
    required String? localPath,
  }) async {
    if (localPath == null) return null;
    final file = File(localPath);
    if (!await file.exists()) {
      throw const AppException(
        AppErrorCategory.storage,
        'A shop image is missing; the snapshot was not published.',
      );
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw const AppException(
        AppErrorCategory.storage,
        'A shop image is empty; the snapshot was not published.',
      );
    }
    if (bytes.length > maximumSyncAttachmentBytes) {
      throw const AppException(
        AppErrorCategory.storage,
        'A shop image exceeds the snapshot size limit.',
      );
    }
    final extension = localPath.toLowerCase();
    final contentType = extension.endsWith('.png')
        ? 'image/png'
        : extension.endsWith('.webp')
        ? 'image/webp'
        : 'image/jpeg';
    return ShopSnapshotAttachment(
      id: '${entityType}_${entityId}_image',
      contentType: contentType,
      sha256: sha256.convert(bytes).toString(),
      byteLength: bytes.length,
      bytes: bytes,
    );
  }

  @override
  Future<void> applyShop(
    ShopSnapshotDocument snapshot, {
    required String snapshotId,
  }) async {
    final paths = <String, String>{};
    final createdPaths = <String>[];
    final oldPaths = <String>{
      ...((await (_database.select(
            _database.customers,
          )..where((row) => row.shopId.equals(snapshot.shopId))).get())
          .map((row) => row.photoPath)
          .whereType<String>()),
      ...((await (_database.select(
            _database.entries,
          )..where((row) => row.shopId.equals(snapshot.shopId))).get())
          .map((row) => row.receiptPath)
          .whereType<String>()),
    };
    try {
      for (final attachment in snapshot.attachments) {
        final bytes = attachment.bytes;
        if (bytes == null ||
            bytes.length != attachment.byteLength ||
            sha256.convert(bytes).toString() != attachment.sha256) {
          throw const FormatException('Snapshot image integrity check failed.');
        }
        final localPath = await _attachments.saveImportedAttachment(
          bytes,
          stableKey: 'snapshot_${snapshotId}_${attachment.sha256}',
          contentType: attachment.contentType,
        );
        paths[attachment.id] = localPath;
        createdPaths.add(localPath);
      }
      await _database.transaction(() async {
        await _mergeSnapshot(snapshot, paths);
      });
      for (final oldPath in oldPaths) {
        if (!await _isAttachmentReferenced(oldPath)) {
          await _attachments.deleteAttachment(oldPath);
        }
      }
    } catch (_) {
      for (final path in createdPaths) {
        if (!await _isAttachmentReferenced(path)) {
          await _attachments.deleteAttachment(path);
        }
      }
      rethrow;
    }
  }

  Future<bool> _isAttachmentReferenced(String localPath) async {
    final customer = await (_database.select(
      _database.customers,
    )..where((row) => row.photoPath.equals(localPath))).getSingleOrNull();
    if (customer != null) return true;
    return (await (_database.select(_database.entries)
              ..where((row) => row.receiptPath.equals(localPath)))
            .getSingleOrNull()) !=
        null;
  }

  Future<void> _mergeSnapshot(
    ShopSnapshotDocument snapshot,
    Map<String, String> attachmentPaths,
  ) async {
    final shop = _asMap(snapshot.state['shop'], 'shop');
    if (_requiredString(shop, 'id') != snapshot.shopId) {
      throw const FormatException('Snapshot shop identity does not match.');
    }
    final customers = _asMapList(snapshot.state['customers'], 'customers');
    final entries = _asMapList(snapshot.state['entries'], 'entries');
    final headRows = _asMapList(snapshot.state['event_heads'], 'event_heads');
    final existingShop = await (_database.select(
      _database.shops,
    )..where((row) => row.id.equals(snapshot.shopId))).getSingleOrNull();
    if (existingShop == null) {
      await _database
          .into(_database.shops)
          .insert(
            ShopsCompanion.insert(
              id: snapshot.shopId,
              shopName: Value(shop['shop_name']! as String),
              countryCode: Value(shop['country_code']! as String),
              currencySymbol: Value(shop['currency_symbol']! as String),
              whatsappTemplate: Value(shop['whatsapp_template']! as String),
              updatedAtUtcMicros: shop['updated_at_utc_micros']! as int,
              revision: Value(shop['revision']! as int),
            ),
          );
    }

    final localDevice = await (_database.select(
      _database.localDeviceIdentities,
    )..where((row) => row.id.equals(1))).getSingleOrNull();
    final localPending = <String>{};
    if (localDevice != null) {
      final pending =
          await (_database.select(_database.syncEvents).join([
                innerJoin(
                  _database.syncEventOutbox,
                  _database.syncEventOutbox.eventId.equalsExp(
                    _database.syncEvents.eventId,
                  ),
                ),
              ])..where(
                _database.syncEvents.shopId.equals(snapshot.shopId) &
                    _database.syncEvents.deviceId.equals(localDevice.deviceId) &
                    _database.syncEventOutbox.status.isIn(['pending', 'sent']),
              ))
              .get();
      final coveredEventIds = <String>[];
      for (final row in pending) {
        final event = row.readTable(_database.syncEvents);
        final coveredSequence = snapshot.sequenceVector[event.deviceId] ?? 0;
        if (event.sequence <= coveredSequence) {
          coveredEventIds.add(event.eventId);
        } else {
          localPending.add('${event.entityType}:${event.entityId}');
        }
      }
      final acknowledgedAt = DateTime.now().toUtc().microsecondsSinceEpoch;
      for (var start = 0; start < coveredEventIds.length; start += 500) {
        final end = (start + 500).clamp(0, coveredEventIds.length).toInt();
        final eventIds = coveredEventIds.sublist(start, end);
        await (_database.update(_database.syncEventOutbox)..where(
              (row) =>
                  row.eventId.isIn(eventIds) &
                  row.status.isIn(['pending', 'sent']),
            ))
            .write(
              SyncEventOutboxCompanion(
                status: const Value('acknowledged'),
                acknowledgedAtUtcMicros: Value(acknowledgedAt),
              ),
            );
      }
    }

    final incomingHeads = <String, Map<String, Object?>>{};
    for (final head in headRows) {
      final key = '${head['entity_type']}:${head['entity_id']}';
      final headDevice = _requiredString(head, 'device_id');
      if (_requiredInt(head, 'sequence') >
          (snapshot.sequenceVector[headDevice] ?? 0)) {
        throw const FormatException(
          'Snapshot history exceeds its sequence vector.',
        );
      }
      if (incomingHeads.containsKey(key)) {
        throw const FormatException('Duplicate snapshot entity history.');
      }
      incomingHeads[key] = head;
    }
    final incomingWins = <String, bool>{};
    for (final entry in incomingHeads.entries) {
      incomingWins[entry.key] = await _incomingHeadWins(
        entry.key,
        entry.value,
        localPending,
        snapshot.shopId,
      );
    }
    for (final head in incomingHeads.values) {
      final event = _asMap(head['event'], 'event head event');
      final key = '${head['entity_type']}:${head['entity_id']}';
      await _storeHeadEvent(
        head,
        event,
        snapshot.shopId,
        advanceHead: !localPending.contains(key),
      );
    }

    if (existingShop != null &&
        await _snapshotWins(
          'shop:${snapshot.shopId}',
          'shop',
          snapshot.shopId,
          incomingWins,
          localPending,
          snapshot.shopId,
        )) {
      await (_database.update(
        _database.shops,
      )..where((row) => row.id.equals(snapshot.shopId))).write(
        ShopsCompanion(
          shopName: Value(shop['shop_name']! as String),
          countryCode: Value(shop['country_code']! as String),
          currencySymbol: Value(shop['currency_symbol']! as String),
          whatsappTemplate: Value(shop['whatsapp_template']! as String),
          updatedAtUtcMicros: Value(shop['updated_at_utc_micros']! as int),
          revision: Value(shop['revision']! as int),
        ),
      );
    }

    final snapshotCustomerIds = <String>{};
    for (final row in customers) {
      final id = _requiredString(row, 'id');
      if (!snapshotCustomerIds.add(id)) {
        throw const FormatException('Duplicate customer in shop snapshot.');
      }
      final key = 'customer:$id';
      if (!await _snapshotWins(
        key,
        'customer',
        id,
        incomingWins,
        localPending,
        snapshot.shopId,
      )) {
        continue;
      }
      final photoId = row['photo_attachment_id'];
      final photoPath = photoId == null ? null : attachmentPaths[photoId];
      if (photoId != null && photoPath == null) {
        throw const FormatException('Snapshot customer image is missing.');
      }
      final current = await (_database.select(
        _database.customers,
      )..where((item) => item.id.equals(id))).getSingleOrNull();
      if (current != null && current.shopId != snapshot.shopId) {
        throw const FormatException(
          'Snapshot customer belongs to a different shop.',
        );
      }
      final values = CustomersCompanion(
        id: Value(id),
        shopId: Value(snapshot.shopId),
        name: Value(_requiredString(row, 'name')),
        phone: Value(_requiredString(row, 'phone')),
        photoUrl: Value(row['photo_url'] as String?),
        photoPath: Value(photoPath),
        createdAtUtcMicros: Value(_requiredInt(row, 'created_at_utc_micros')),
        updatedAtUtcMicros: Value(_requiredInt(row, 'updated_at_utc_micros')),
        revision: Value(_requiredInt(row, 'revision')),
        deletedAtUtcMicros: Value(row['deleted_at_utc_micros'] as int?),
        hasLocalChanges: const Value(false),
      );
      if (current == null) {
        await _database.into(_database.customers).insert(values);
      } else {
        await (_database.update(
          _database.customers,
        )..where((item) => item.id.equals(id))).write(values);
      }
    }

    final snapshotEntryIds = <String>{};
    for (final row in entries) {
      final id = _requiredString(row, 'id');
      if (!snapshotEntryIds.add(id)) {
        throw const FormatException('Duplicate entry in shop snapshot.');
      }
      final key = 'entry:$id';
      if (!await _snapshotWins(
        key,
        'entry',
        id,
        incomingWins,
        localPending,
        snapshot.shopId,
      )) {
        continue;
      }
      final receiptId = row['receipt_attachment_id'];
      final receiptPath = receiptId == null ? null : attachmentPaths[receiptId];
      if (receiptId != null && receiptPath == null) {
        throw const FormatException('Snapshot receipt image is missing.');
      }
      final current = await (_database.select(
        _database.entries,
      )..where((item) => item.id.equals(id))).getSingleOrNull();
      if (current != null && current.shopId != snapshot.shopId) {
        throw const FormatException(
          'Snapshot entry belongs to a different shop.',
        );
      }
      final values = EntriesCompanion(
        id: Value(id),
        shopId: Value(snapshot.shopId),
        customerId: Value(_requiredString(row, 'customer_id')),
        type: Value(_requiredString(row, 'type')),
        amountMinor: Value(_requiredInt(row, 'amount_minor')),
        note: Value(row['note'] as String?),
        receiptUrl: Value(row['receipt_url'] as String?),
        receiptPath: Value(receiptPath),
        createdAtUtcMicros: Value(_requiredInt(row, 'created_at_utc_micros')),
        createdBy: Value(row['created_by'] as String?),
        revision: Value(_requiredInt(row, 'revision')),
        deletedAtUtcMicros: Value(row['deleted_at_utc_micros'] as int?),
        hasLocalChanges: const Value(false),
      );
      if (current == null) {
        await _database.into(_database.entries).insert(values);
      } else {
        await (_database.update(
          _database.entries,
        )..where((item) => item.id.equals(id))).write(values);
      }
    }

    for (final entry in snapshot.sequenceVector.entries) {
      final current =
          await (_database.select(_database.deviceSequences)..where(
                (row) =>
                    row.shopId.equals(snapshot.shopId) &
                    row.deviceId.equals(entry.key),
              ))
              .getSingleOrNull();
      if (current == null || current.lastSequence < entry.value) {
        await _database
            .into(_database.deviceSequences)
            .insertOnConflictUpdate(
              DeviceSequencesCompanion.insert(
                shopId: snapshot.shopId,
                deviceId: entry.key,
                lastSequence: entry.value,
              ),
            );
      }
    }

    final mergedEntries = await (_database.select(
      _database.entries,
    )..where((row) => row.shopId.equals(snapshot.shopId))).get();
    final balances = <String, int>{};
    for (final entry in mergedEntries) {
      if (entry.deletedAtUtcMicros != null) continue;
      final delta = entry.type == 'due'
          ? entry.amountMinor
          : -entry.amountMinor;
      balances.update(
        entry.customerId,
        (balance) => balance + delta,
        ifAbsent: () => delta,
      );
    }
    final shopCustomers = await (_database.select(
      _database.customers,
    )..where((row) => row.shopId.equals(snapshot.shopId))).get();
    for (final customer in shopCustomers) {
      await (_database.update(
        _database.customers,
      )..where((row) => row.id.equals(customer.id))).write(
        CustomersCompanion(balanceMinor: Value(balances[customer.id] ?? 0)),
      );
    }
  }

  Future<void> _storeHeadEvent(
    Map<String, Object?> head,
    Map<String, Object?> event,
    String shopId, {
    required bool advanceHead,
  }) async {
    if (_requiredString(head, 'event_id') !=
            _requiredString(event, 'event_id') ||
        _requiredString(event, 'shop_id') != shopId ||
        _requiredString(head, 'entity_type') !=
            _requiredString(event, 'entity_type') ||
        _requiredString(head, 'entity_id') !=
            _requiredString(event, 'entity_id') ||
        _requiredString(head, 'device_id') !=
            _requiredString(event, 'device_id') ||
        _requiredInt(head, 'sequence') != _requiredInt(event, 'sequence')) {
      throw const FormatException('Snapshot entity history does not match.');
    }
    final existing =
        await (_database.select(
              _database.syncEvents,
            )..where((row) => row.eventId.equals(event['event_id']! as String)))
            .getSingleOrNull();
    if (existing != null) {
      if (existing.integritySha256 != event['integrity_sha256']) {
        throw const FormatException(
          'Snapshot event conflicts with local history.',
        );
      }
    } else {
      final collision =
          await (_database.select(_database.syncEvents)..where(
                (row) =>
                    row.shopId.equals(shopId) &
                    row.deviceId.equals(event['device_id']! as String) &
                    row.sequence.equals(event['sequence']! as int),
              ))
              .getSingleOrNull();
      if (collision != null) {
        throw const FormatException(
          'Snapshot sequence conflicts with local history.',
        );
      }
      final rawEvent = Map<String, Object?>.from(event);
      final decodedEvent = SyncEvent.fromJson(rawEvent);
      await _database
          .into(_database.syncEvents)
          .insert(
            SyncEventsCompanion.insert(
              eventId: decodedEvent.eventId,
              shopId: decodedEvent.shopId,
              entityType: decodedEvent.entityType.name,
              entityId: decodedEvent.entityId,
              eventType: decodedEvent.eventType.value,
              schemaVersion: decodedEvent.schemaVersion,
              deviceId: decodedEvent.deviceId,
              actorId: Value(decodedEvent.actorId),
              createdAtUtcMicros: toUtcMicros(decodedEvent.createdAtUtc),
              sequence: decodedEvent.sequence,
              payloadJson: jsonEncode(decodedEvent.payload),
              integritySha256: decodedEvent.integritySha256,
              causationId: Value(decodedEvent.causationId),
              correlationId: Value(decodedEvent.correlationId),
            ),
          );
      await _database
          .into(_database.syncEventOutbox)
          .insert(
            SyncEventOutboxCompanion.insert(
              eventId: decodedEvent.eventId,
              status: const Value('acknowledged'),
            ),
          );
      await _database
          .into(_database.processedEvents)
          .insert(
            ProcessedEventsCompanion.insert(
              eventId: decodedEvent.eventId,
              shopId: decodedEvent.shopId,
              outcome: const Value('applied'),
              processedAtUtcMicros: DateTime.now()
                  .toUtc()
                  .microsecondsSinceEpoch,
            ),
          );
    }

    final decoded = SyncEvent.fromJson(Map<String, Object?>.from(event));
    if (!advanceHead) return;
    final currentHead =
        await (_database.select(_database.eventEntityHeads)..where(
              (row) =>
                  row.shopId.equals(shopId) &
                  row.entityType.equals(decoded.entityType.name) &
                  row.entityId.equals(decoded.entityId),
            ))
            .getSingleOrNull();
    if (currentHead == null ||
        _headOrder(
              decoded.deviceId,
              decoded.sequence,
              decoded.eventId,
              currentHead.deviceId,
              currentHead.sequence,
              currentHead.eventId,
            ) >
            0) {
      await _database
          .into(_database.eventEntityHeads)
          .insertOnConflictUpdate(
            EventEntityHeadsCompanion.insert(
              shopId: shopId,
              entityType: decoded.entityType.name,
              entityId: decoded.entityId,
              deviceId: decoded.deviceId,
              sequence: decoded.sequence,
              eventId: decoded.eventId,
            ),
          );
    }
  }

  Future<bool> _incomingHeadWins(
    String key,
    Map<String, Object?> incoming,
    Set<String> localPending,
    String shopId,
  ) async {
    if (localPending.contains(key)) return false;
    final entityType = _requiredString(incoming, 'entity_type');
    final entityId = _requiredString(incoming, 'entity_id');
    final currentHead =
        await (_database.select(_database.eventEntityHeads)..where(
              (row) =>
                  row.shopId.equals(shopId) &
                  row.entityType.equals(entityType) &
                  row.entityId.equals(entityId),
            ))
            .getSingleOrNull();
    if (currentHead == null) return true;
    final event = _asMap(incoming['event'], 'event head event');
    if (event['causation_id'] == currentHead.eventId) return true;
    return _headOrder(
          _requiredString(incoming, 'device_id'),
          _requiredInt(incoming, 'sequence'),
          _requiredString(incoming, 'event_id'),
          currentHead.deviceId,
          currentHead.sequence,
          currentHead.eventId,
        ) >
        0;
  }

  Future<bool> _snapshotWins(
    String key,
    String entityType,
    String entityId,
    Map<String, bool> incomingWins,
    Set<String> localPending,
    String shopId,
  ) async {
    if (localPending.contains(key)) return false;
    final incomingWon = incomingWins[key];
    if (incomingWon != null) return incomingWon;
    final existingHead =
        await (_database.select(_database.eventEntityHeads)..where(
              (row) =>
                  row.shopId.equals(shopId) &
                  row.entityType.equals(entityType) &
                  row.entityId.equals(entityId),
            ))
            .getSingleOrNull();
    return existingHead == null;
  }

  @override
  Future<AppliedShopSnapshot?> lastApplied(String shopId) async {
    final state = await (_database.select(
      _database.shopSyncSnapshotStates,
    )..where((row) => row.shopId.equals(shopId))).getSingleOrNull();
    if (state == null) return null;
    return AppliedShopSnapshot(
      snapshotId: state.snapshotId,
      generation: state.generation,
    );
  }

  @override
  Future<void> markApplied(
    String shopId,
    String snapshotId,
    int generation,
  ) async {
    await _database
        .into(_database.shopSyncSnapshotStates)
        .insertOnConflictUpdate(
          ShopSyncSnapshotStatesCompanion.insert(
            shopId: shopId,
            snapshotId: snapshotId,
            generation: generation,
            appliedAtUtcMicros: DateTime.now().toUtc().microsecondsSinceEpoch,
          ),
        );
  }

  static Map<String, Object?> _asMap(Object? value, String field) {
    if (value is! Map) throw FormatException('Invalid snapshot $field.');
    return Map<String, Object?>.from(value);
  }

  static List<Map<String, Object?>> _asMapList(Object? value, String field) {
    if (value is! List) throw FormatException('Invalid snapshot $field.');
    return value.map((item) => _asMap(item, field)).toList(growable: false);
  }

  static String _requiredString(Map<String, Object?> map, String field) {
    final value = map[field];
    if (value is String) return value;
    throw FormatException('Invalid snapshot field: $field.');
  }

  static int _requiredInt(Map<String, Object?> map, String field) {
    final value = map[field];
    if (value is int) return value;
    throw FormatException('Invalid snapshot field: $field.');
  }

  static int _headOrder(
    String leftDevice,
    int leftSequence,
    String leftEventId,
    String rightDevice,
    int rightSequence,
    String rightEventId,
  ) {
    final deviceOrder = leftDevice.compareTo(rightDevice);
    if (deviceOrder != 0) return deviceOrder;
    final sequenceOrder = leftSequence.compareTo(rightSequence);
    if (sequenceOrder != 0) return sequenceOrder;
    return leftEventId.compareTo(rightEventId);
  }

  static Map<String, Object?> _syncEventJson(
    SyncEventData event,
    Object? payload,
  ) {
    if (payload is! Map) {
      throw const FormatException('Invalid local event payload.');
    }
    final createdAt = fromUtcMicros(event.createdAtUtcMicros).toIso8601String();
    return {
      'event_id': event.eventId,
      'shop_id': event.shopId,
      'entity_type': event.entityType,
      'entity_id': event.entityId,
      'event_type': event.eventType,
      'schema_version': event.schemaVersion,
      'device_id': event.deviceId,
      'actor_id': event.actorId,
      'created_at_utc': createdAt,
      'sequence': event.sequence,
      'payload': Map<String, Object?>.from(payload),
      'integrity_sha256': event.integritySha256,
      'causation_id': event.causationId,
      'correlation_id': event.correlationId,
    };
  }
}
