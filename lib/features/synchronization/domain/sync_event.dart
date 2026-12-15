import 'dart:convert';

import 'package:crypto/crypto.dart';

const currentSyncEventVersion = 1;
const maximumSyncEventBytes = 256 * 1024;
const maximumSyncEventPayloadBytes = maximumSyncEventBytes - 16 * 1024;
const maximumSyncAttachmentBytes = 20 * 1024 * 1024;
const maximumSyncEventAmountMinor = 99999999999999;
const maximumSyncEventSequence = 9007199254740991;

enum SyncEntityType { customer, entry, shop }

enum SyncEventType {
  customerCreated('customer.created'),
  customerUpdated('customer.updated'),
  entryRecorded('entry.recorded'),
  entryVoided('entry.voided'),
  shopSettingsUpdated('shop.settings_updated');

  const SyncEventType(this.value);

  final String value;

  static SyncEventType parse(String value) {
    return SyncEventType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => throw FormatException('Unknown event type: $value'),
    );
  }
}

class SyncEvent {
  SyncEvent._({
    required this.eventId,
    required this.shopId,
    required this.entityType,
    required this.entityId,
    required this.eventType,
    required this.schemaVersion,
    required this.deviceId,
    required this.actorId,
    required this.createdAtUtc,
    required this.sequence,
    required Map<String, Object?> payload,
    required this.integritySha256,
    required this.causationId,
    required this.correlationId,
  }) : payload = Map.unmodifiable(payload);

  factory SyncEvent.create({
    required String eventId,
    required String shopId,
    required SyncEntityType entityType,
    required String entityId,
    required SyncEventType eventType,
    required String deviceId,
    required DateTime createdAt,
    required int sequence,
    required Map<String, Object?> payload,
    String? actorId,
    String? causationId,
    String? correlationId,
  }) {
    final normalizedPayload = Map<String, Object?>.from(payload);
    _validateFields(
      eventId: eventId,
      shopId: shopId,
      entityType: entityType,
      entityId: entityId,
      deviceId: deviceId,
      eventType: eventType,
      schemaVersion: currentSyncEventVersion,
      sequence: sequence,
      payload: normalizedPayload,
    );
    final content = _contentMap(
      eventId: eventId,
      shopId: shopId,
      entityType: entityType,
      entityId: entityId,
      eventType: eventType,
      schemaVersion: currentSyncEventVersion,
      deviceId: deviceId,
      actorId: actorId,
      createdAtUtc: createdAt.toUtc(),
      sequence: sequence,
      payload: normalizedPayload,
      causationId: causationId,
      correlationId: correlationId,
    );
    return SyncEvent._(
      eventId: eventId,
      shopId: shopId,
      entityType: entityType,
      entityId: entityId,
      eventType: eventType,
      schemaVersion: currentSyncEventVersion,
      deviceId: deviceId,
      actorId: actorId,
      createdAtUtc: createdAt.toUtc(),
      sequence: sequence,
      payload: normalizedPayload,
      integritySha256: _hash(content),
      causationId: causationId,
      correlationId: correlationId,
    );
  }

  factory SyncEvent.fromJson(Map<String, Object?> json) {
    final version = json['schema_version'];
    if (version is! int) {
      throw const FormatException('Invalid event schema version.');
    }
    if (version != currentSyncEventVersion) {
      throw FormatException('Unsupported event schema version: $version');
    }
    final payload = json['payload'];
    if (payload is! Map) {
      throw const FormatException('Invalid event payload.');
    }
    final eventType = SyncEventType.parse(_requiredString(json, 'event_type'));
    final entityType = SyncEntityType.values.firstWhere(
      (type) => type.name == json['entity_type'],
      orElse: () => throw const FormatException('Invalid event entity type.'),
    );
    final createdAtValue = json['created_at_utc'];
    final createdAt = createdAtValue is String
        ? DateTime.tryParse(createdAtValue)
        : null;
    final sequence = json['sequence'];
    if (createdAt == null || sequence is! int) {
      throw const FormatException('Invalid event timestamp or sequence.');
    }

    final event = SyncEvent._(
      eventId: _requiredString(json, 'event_id'),
      shopId: _requiredString(json, 'shop_id'),
      entityType: entityType,
      entityId: _requiredString(json, 'entity_id'),
      eventType: eventType,
      schemaVersion: version,
      deviceId: _requiredString(json, 'device_id'),
      actorId: _optionalString(json, 'actor_id'),
      createdAtUtc: createdAt.toUtc(),
      sequence: sequence,
      payload: Map<String, Object?>.from(payload),
      integritySha256: _requiredString(json, 'integrity_sha256'),
      causationId: _optionalString(json, 'causation_id'),
      correlationId: _optionalString(json, 'correlation_id'),
    );
    _validateFields(
      eventId: event.eventId,
      shopId: event.shopId,
      entityType: event.entityType,
      entityId: event.entityId,
      deviceId: event.deviceId,
      eventType: event.eventType,
      schemaVersion: event.schemaVersion,
      sequence: event.sequence,
      payload: event.payload,
    );
    if (!event.hasValidIntegrity) {
      throw const FormatException('Event integrity check failed.');
    }
    return event;
  }

  final String eventId;
  final String shopId;
  final SyncEntityType entityType;
  final String entityId;
  final SyncEventType eventType;
  final int schemaVersion;
  final String deviceId;
  final String? actorId;
  final DateTime createdAtUtc;
  final int sequence;
  final Map<String, Object?> payload;
  final String integritySha256;
  final String? causationId;
  final String? correlationId;

  bool get hasValidIntegrity =>
      integritySha256 ==
      _hash(
        _contentMap(
          eventId: eventId,
          shopId: shopId,
          entityType: entityType,
          entityId: entityId,
          eventType: eventType,
          schemaVersion: schemaVersion,
          deviceId: deviceId,
          actorId: actorId,
          createdAtUtc: createdAtUtc,
          sequence: sequence,
          payload: payload,
          causationId: causationId,
          correlationId: correlationId,
        ),
      );

  Map<String, Object?> toJson() {
    return {
      ..._contentMap(
        eventId: eventId,
        shopId: shopId,
        entityType: entityType,
        entityId: entityId,
        eventType: eventType,
        schemaVersion: schemaVersion,
        deviceId: deviceId,
        actorId: actorId,
        createdAtUtc: createdAtUtc,
        sequence: sequence,
        payload: payload,
        causationId: causationId,
        correlationId: correlationId,
      ),
      'integrity_sha256': integritySha256,
    };
  }

  static void _validateFields({
    required String eventId,
    required String shopId,
    required SyncEntityType entityType,
    required String entityId,
    required String deviceId,
    required SyncEventType eventType,
    required int schemaVersion,
    required int sequence,
    required Map<String, Object?> payload,
  }) {
    for (final (label, value) in [
      ('event_id', eventId),
      ('shop_id', shopId),
      ('entity_id', entityId),
      ('device_id', deviceId),
    ]) {
      if (value.isEmpty || value.length > 128) {
        throw FormatException('Invalid event $label.');
      }
    }
    if (schemaVersion != currentSyncEventVersion) {
      throw FormatException('Unsupported event schema version: $schemaVersion');
    }
    if (sequence <= 0 || sequence > maximumSyncEventSequence) {
      throw const FormatException('Event sequence is out of range.');
    }
    final expected = _payloadFields[eventType]!;
    if (entityType != entityTypeFor(eventType)) {
      throw const FormatException('Event entity and action do not match.');
    }
    final keys = payload.keys.toSet();
    if (!keys.containsAll(expected.required) ||
        keys
            .difference(expected.required.union(expected.optional))
            .isNotEmpty) {
      throw FormatException('Invalid payload fields for ${eventType.value}.');
    }
    for (final key in expected.required.union(expected.optional)) {
      if (payload.containsKey(key) &&
          payload[key] is! String &&
          payload[key] is! int &&
          payload[key] != null) {
        throw FormatException('Invalid payload value for $key.');
      }
    }
    switch (eventType) {
      case SyncEventType.customerCreated:
      case SyncEventType.customerUpdated:
        _requireNonEmptyString(payload, 'name');
        _requireString(payload, 'phone');
        _validateAttachmentReference(payload);
      case SyncEventType.entryRecorded:
        _requireNonEmptyString(payload, 'customer_id');
        final type = payload['type'];
        final amount = payload['amount_minor'];
        if ((type != 'due' && type != 'paid') ||
            amount is! int ||
            amount <= 0 ||
            amount > maximumSyncEventAmountMinor) {
          throw const FormatException('Invalid financial entry payload.');
        }
        if (payload['note'] != null && payload['note'] is! String) {
          throw const FormatException('Invalid financial entry note.');
        }
        _validateAttachmentReference(payload);
      case SyncEventType.entryVoided:
        _requireNonEmptyString(payload, 'entry_id');
        if (payload['entry_id'] != entityId) {
          throw const FormatException(
            'Voided entry ID must match the event entity ID.',
          );
        }
        if (payload['reason'] != null && payload['reason'] is! String) {
          throw const FormatException('Invalid void reason.');
        }
      case SyncEventType.shopSettingsUpdated:
        if (entityId != shopId) {
          throw const FormatException(
            'Shop settings event must use the shop as its entity.',
          );
        }
        for (final key in [
          'shop_name',
          'country_code',
          'currency_symbol',
          'whatsapp_template',
        ]) {
          _requireString(payload, key);
        }
    }
    final encoded = utf8.encode(_canonicalJson(payload));
    if (encoded.length > maximumSyncEventPayloadBytes) {
      throw const FormatException('Event payload exceeds the size limit.');
    }
  }

  static SyncEntityType entityTypeFor(SyncEventType eventType) {
    return switch (eventType) {
      SyncEventType.customerCreated ||
      SyncEventType.customerUpdated => SyncEntityType.customer,
      SyncEventType.entryRecorded ||
      SyncEventType.entryVoided => SyncEntityType.entry,
      SyncEventType.shopSettingsUpdated => SyncEntityType.shop,
    };
  }

  static void _validateAttachmentReference(Map<String, Object?> payload) {
    final keys = [
      'attachment_id',
      'attachment_sha256',
      'attachment_content_type',
    ];
    final present = keys.where(payload.containsKey).length;
    if (present != 0 && present != keys.length) {
      throw const FormatException('Incomplete event attachment reference.');
    }
    if (present == keys.length) {
      _requireNonEmptyString(payload, 'attachment_id');
      final contentType = _requireNonEmptyString(
        payload,
        'attachment_content_type',
      );
      if (!const {
        'image/jpeg',
        'image/png',
        'image/webp',
      }.contains(contentType)) {
        throw const FormatException('Unsupported event attachment type.');
      }
      final hash = _requireNonEmptyString(payload, 'attachment_sha256');
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(hash)) {
        throw const FormatException('Invalid attachment checksum.');
      }
    }
  }

  static final Map<SyncEventType, _PayloadFields> _payloadFields = {
    SyncEventType.customerCreated: const _PayloadFields(
      required: {'name', 'phone'},
      optional: {
        'attachment_id',
        'attachment_sha256',
        'attachment_content_type',
      },
    ),
    SyncEventType.customerUpdated: const _PayloadFields(
      required: {'name', 'phone'},
      optional: {
        'attachment_id',
        'attachment_sha256',
        'attachment_content_type',
      },
    ),
    SyncEventType.entryRecorded: const _PayloadFields(
      required: {'customer_id', 'type', 'amount_minor'},
      optional: {
        'note',
        'attachment_id',
        'attachment_sha256',
        'attachment_content_type',
      },
    ),
    SyncEventType.entryVoided: const _PayloadFields(
      required: {'entry_id'},
      optional: {'reason'},
    ),
    SyncEventType.shopSettingsUpdated: const _PayloadFields(
      required: {
        'shop_name',
        'country_code',
        'currency_symbol',
        'whatsapp_template',
      },
    ),
  };

  static Map<String, Object?> _contentMap({
    required String eventId,
    required String shopId,
    required SyncEntityType entityType,
    required String entityId,
    required SyncEventType eventType,
    required int schemaVersion,
    required String deviceId,
    required String? actorId,
    required DateTime createdAtUtc,
    required int sequence,
    required Map<String, Object?> payload,
    required String? causationId,
    required String? correlationId,
  }) {
    return {
      'event_id': eventId,
      'shop_id': shopId,
      'entity_type': entityType.name,
      'entity_id': entityId,
      'event_type': eventType.value,
      'schema_version': schemaVersion,
      'device_id': deviceId,
      'actor_id': actorId,
      'created_at_utc': createdAtUtc.toIso8601String(),
      'sequence': sequence,
      'payload': payload,
      'causation_id': causationId,
      'correlation_id': correlationId,
    };
  }

  static String _hash(Map<String, Object?> value) {
    return sha256.convert(utf8.encode(_canonicalJson(value))).toString();
  }

  static String _canonicalJson(Object? value) {
    if (value is Map) {
      final keys = value.keys.cast<String>().toList()..sort();
      return '{${keys.map((key) => '${jsonEncode(key)}:'
          '${_canonicalJson(value[key])}').join(',')}}';
    }
    if (value is List) {
      return '[${value.map(_canonicalJson).join(',')}]';
    }
    if (value == null || value is String || value is num || value is bool) {
      return jsonEncode(value);
    }
    throw const FormatException('Event contains a non-JSON value.');
  }

  static String _requiredString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Invalid event field: $key.');
  }

  static String? _optionalString(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is String) return value;
    throw FormatException('Invalid event field: $key.');
  }

  static String _requireString(Map<String, Object?> payload, String key) {
    final value = payload[key];
    if (value is String) return value;
    throw FormatException('Invalid event payload field: $key.');
  }

  static String _requireNonEmptyString(
    Map<String, Object?> payload,
    String key,
  ) {
    final value = _requireString(payload, key);
    if (value.isEmpty) {
      throw FormatException('Invalid event payload field: $key.');
    }
    return value;
  }
}

class _PayloadFields {
  const _PayloadFields({required this.required, this.optional = const {}});

  final Set<String> required;
  final Set<String> optional;
}
