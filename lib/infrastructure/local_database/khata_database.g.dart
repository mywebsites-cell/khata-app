// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'khata_database.dart';

// ignore_for_file: type=lint
class $ShopsTable extends Shops with TableInfo<$ShopsTable, Shop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('My Shop Khata'),
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('92'),
  );
  static const VerificationMeta _currencySymbolMeta = const VerificationMeta(
    'currencySymbol',
  );
  @override
  late final GeneratedColumn<String> currencySymbol = GeneratedColumn<String>(
    'currency_symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Rs.'),
  );
  static const VerificationMeta _whatsappTemplateMeta = const VerificationMeta(
    'whatsappTemplate',
  );
  @override
  late final GeneratedColumn<String> whatsappTemplate = GeneratedColumn<String>(
    'whatsapp_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(
      'Assalam-o-Alaikum {name}, your total pending due is {amount}. '
      'Please clear it at your earliest convenience.',
    ),
  );
  static const VerificationMeta _updatedAtUtcMicrosMeta =
      const VerificationMeta('updatedAtUtcMicros');
  @override
  late final GeneratedColumn<int> updatedAtUtcMicros = GeneratedColumn<int>(
    'updated_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hasLocalChangesMeta = const VerificationMeta(
    'hasLocalChanges',
  );
  @override
  late final GeneratedColumn<bool> hasLocalChanges = GeneratedColumn<bool>(
    'has_local_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_local_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shopName,
    countryCode,
    currencySymbol,
    whatsappTemplate,
    updatedAtUtcMicros,
    revision,
    hasLocalChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shops';
  @override
  VerificationContext validateIntegrity(
    Insertable<Shop> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    }
    if (data.containsKey('currency_symbol')) {
      context.handle(
        _currencySymbolMeta,
        currencySymbol.isAcceptableOrUnknown(
          data['currency_symbol']!,
          _currencySymbolMeta,
        ),
      );
    }
    if (data.containsKey('whatsapp_template')) {
      context.handle(
        _whatsappTemplateMeta,
        whatsappTemplate.isAcceptableOrUnknown(
          data['whatsapp_template']!,
          _whatsappTemplateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_utc_micros')) {
      context.handle(
        _updatedAtUtcMicrosMeta,
        updatedAtUtcMicros.isAcceptableOrUnknown(
          data['updated_at_utc_micros']!,
          _updatedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMicrosMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('has_local_changes')) {
      context.handle(
        _hasLocalChangesMeta,
        hasLocalChanges.isAcceptableOrUnknown(
          data['has_local_changes']!,
          _hasLocalChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Shop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shop(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      currencySymbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_symbol'],
      )!,
      whatsappTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}whatsapp_template'],
      )!,
      updatedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_micros'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      hasLocalChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_local_changes'],
      )!,
    );
  }

  @override
  $ShopsTable createAlias(String alias) {
    return $ShopsTable(attachedDatabase, alias);
  }
}

class Shop extends DataClass implements Insertable<Shop> {
  final String id;
  final String shopName;
  final String countryCode;
  final String currencySymbol;
  final String whatsappTemplate;
  final int updatedAtUtcMicros;
  final int revision;
  final bool hasLocalChanges;
  const Shop({
    required this.id,
    required this.shopName,
    required this.countryCode,
    required this.currencySymbol,
    required this.whatsappTemplate,
    required this.updatedAtUtcMicros,
    required this.revision,
    required this.hasLocalChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_name'] = Variable<String>(shopName);
    map['country_code'] = Variable<String>(countryCode);
    map['currency_symbol'] = Variable<String>(currencySymbol);
    map['whatsapp_template'] = Variable<String>(whatsappTemplate);
    map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros);
    map['revision'] = Variable<int>(revision);
    map['has_local_changes'] = Variable<bool>(hasLocalChanges);
    return map;
  }

  ShopsCompanion toCompanion(bool nullToAbsent) {
    return ShopsCompanion(
      id: Value(id),
      shopName: Value(shopName),
      countryCode: Value(countryCode),
      currencySymbol: Value(currencySymbol),
      whatsappTemplate: Value(whatsappTemplate),
      updatedAtUtcMicros: Value(updatedAtUtcMicros),
      revision: Value(revision),
      hasLocalChanges: Value(hasLocalChanges),
    );
  }

  factory Shop.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shop(
      id: serializer.fromJson<String>(json['id']),
      shopName: serializer.fromJson<String>(json['shopName']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      currencySymbol: serializer.fromJson<String>(json['currencySymbol']),
      whatsappTemplate: serializer.fromJson<String>(json['whatsappTemplate']),
      updatedAtUtcMicros: serializer.fromJson<int>(json['updatedAtUtcMicros']),
      revision: serializer.fromJson<int>(json['revision']),
      hasLocalChanges: serializer.fromJson<bool>(json['hasLocalChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopName': serializer.toJson<String>(shopName),
      'countryCode': serializer.toJson<String>(countryCode),
      'currencySymbol': serializer.toJson<String>(currencySymbol),
      'whatsappTemplate': serializer.toJson<String>(whatsappTemplate),
      'updatedAtUtcMicros': serializer.toJson<int>(updatedAtUtcMicros),
      'revision': serializer.toJson<int>(revision),
      'hasLocalChanges': serializer.toJson<bool>(hasLocalChanges),
    };
  }

  Shop copyWith({
    String? id,
    String? shopName,
    String? countryCode,
    String? currencySymbol,
    String? whatsappTemplate,
    int? updatedAtUtcMicros,
    int? revision,
    bool? hasLocalChanges,
  }) => Shop(
    id: id ?? this.id,
    shopName: shopName ?? this.shopName,
    countryCode: countryCode ?? this.countryCode,
    currencySymbol: currencySymbol ?? this.currencySymbol,
    whatsappTemplate: whatsappTemplate ?? this.whatsappTemplate,
    updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
    revision: revision ?? this.revision,
    hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
  );
  Shop copyWithCompanion(ShopsCompanion data) {
    return Shop(
      id: data.id.present ? data.id.value : this.id,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      currencySymbol: data.currencySymbol.present
          ? data.currencySymbol.value
          : this.currencySymbol,
      whatsappTemplate: data.whatsappTemplate.present
          ? data.whatsappTemplate.value
          : this.whatsappTemplate,
      updatedAtUtcMicros: data.updatedAtUtcMicros.present
          ? data.updatedAtUtcMicros.value
          : this.updatedAtUtcMicros,
      revision: data.revision.present ? data.revision.value : this.revision,
      hasLocalChanges: data.hasLocalChanges.present
          ? data.hasLocalChanges.value
          : this.hasLocalChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shop(')
          ..write('id: $id, ')
          ..write('shopName: $shopName, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('whatsappTemplate: $whatsappTemplate, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros, ')
          ..write('revision: $revision, ')
          ..write('hasLocalChanges: $hasLocalChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shopName,
    countryCode,
    currencySymbol,
    whatsappTemplate,
    updatedAtUtcMicros,
    revision,
    hasLocalChanges,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shop &&
          other.id == this.id &&
          other.shopName == this.shopName &&
          other.countryCode == this.countryCode &&
          other.currencySymbol == this.currencySymbol &&
          other.whatsappTemplate == this.whatsappTemplate &&
          other.updatedAtUtcMicros == this.updatedAtUtcMicros &&
          other.revision == this.revision &&
          other.hasLocalChanges == this.hasLocalChanges);
}

class ShopsCompanion extends UpdateCompanion<Shop> {
  final Value<String> id;
  final Value<String> shopName;
  final Value<String> countryCode;
  final Value<String> currencySymbol;
  final Value<String> whatsappTemplate;
  final Value<int> updatedAtUtcMicros;
  final Value<int> revision;
  final Value<bool> hasLocalChanges;
  final Value<int> rowid;
  const ShopsCompanion({
    this.id = const Value.absent(),
    this.shopName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.whatsappTemplate = const Value.absent(),
    this.updatedAtUtcMicros = const Value.absent(),
    this.revision = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopsCompanion.insert({
    required String id,
    this.shopName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.whatsappTemplate = const Value.absent(),
    required int updatedAtUtcMicros,
    this.revision = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAtUtcMicros = Value(updatedAtUtcMicros);
  static Insertable<Shop> custom({
    Expression<String>? id,
    Expression<String>? shopName,
    Expression<String>? countryCode,
    Expression<String>? currencySymbol,
    Expression<String>? whatsappTemplate,
    Expression<int>? updatedAtUtcMicros,
    Expression<int>? revision,
    Expression<bool>? hasLocalChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopName != null) 'shop_name': shopName,
      if (countryCode != null) 'country_code': countryCode,
      if (currencySymbol != null) 'currency_symbol': currencySymbol,
      if (whatsappTemplate != null) 'whatsapp_template': whatsappTemplate,
      if (updatedAtUtcMicros != null)
        'updated_at_utc_micros': updatedAtUtcMicros,
      if (revision != null) 'revision': revision,
      if (hasLocalChanges != null) 'has_local_changes': hasLocalChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopsCompanion copyWith({
    Value<String>? id,
    Value<String>? shopName,
    Value<String>? countryCode,
    Value<String>? currencySymbol,
    Value<String>? whatsappTemplate,
    Value<int>? updatedAtUtcMicros,
    Value<int>? revision,
    Value<bool>? hasLocalChanges,
    Value<int>? rowid,
  }) {
    return ShopsCompanion(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      countryCode: countryCode ?? this.countryCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      whatsappTemplate: whatsappTemplate ?? this.whatsappTemplate,
      updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
      revision: revision ?? this.revision,
      hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (currencySymbol.present) {
      map['currency_symbol'] = Variable<String>(currencySymbol.value);
    }
    if (whatsappTemplate.present) {
      map['whatsapp_template'] = Variable<String>(whatsappTemplate.value);
    }
    if (updatedAtUtcMicros.present) {
      map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (hasLocalChanges.present) {
      map['has_local_changes'] = Variable<bool>(hasLocalChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopsCompanion(')
          ..write('id: $id, ')
          ..write('shopName: $shopName, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('whatsappTemplate: $whatsappTemplate, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros, ')
          ..write('revision: $revision, ')
          ..write('hasLocalChanges: $hasLocalChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedShopMembershipsTable extends CachedShopMemberships
    with TableInfo<$CachedShopMembershipsTable, CachedShopMembership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedShopMembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  @override
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, shopId, shopName, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_shop_memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedShopMembership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    } else if (isInserting) {
      context.missing(_shopNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, shopId};
  @override
  CachedShopMembership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedShopMembership(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  $CachedShopMembershipsTable createAlias(String alias) {
    return $CachedShopMembershipsTable(attachedDatabase, alias);
  }
}

class CachedShopMembership extends DataClass
    implements Insertable<CachedShopMembership> {
  final String userId;
  final String shopId;
  final String shopName;
  final String role;
  const CachedShopMembership({
    required this.userId,
    required this.shopId,
    required this.shopName,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['shop_id'] = Variable<String>(shopId);
    map['shop_name'] = Variable<String>(shopName);
    map['role'] = Variable<String>(role);
    return map;
  }

  CachedShopMembershipsCompanion toCompanion(bool nullToAbsent) {
    return CachedShopMembershipsCompanion(
      userId: Value(userId),
      shopId: Value(shopId),
      shopName: Value(shopName),
      role: Value(role),
    );
  }

  factory CachedShopMembership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedShopMembership(
      userId: serializer.fromJson<String>(json['userId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      shopName: serializer.fromJson<String>(json['shopName']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'shopId': serializer.toJson<String>(shopId),
      'shopName': serializer.toJson<String>(shopName),
      'role': serializer.toJson<String>(role),
    };
  }

  CachedShopMembership copyWith({
    String? userId,
    String? shopId,
    String? shopName,
    String? role,
  }) => CachedShopMembership(
    userId: userId ?? this.userId,
    shopId: shopId ?? this.shopId,
    shopName: shopName ?? this.shopName,
    role: role ?? this.role,
  );
  CachedShopMembership copyWithCompanion(CachedShopMembershipsCompanion data) {
    return CachedShopMembership(
      userId: data.userId.present ? data.userId.value : this.userId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedShopMembership(')
          ..write('userId: $userId, ')
          ..write('shopId: $shopId, ')
          ..write('shopName: $shopName, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, shopId, shopName, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedShopMembership &&
          other.userId == this.userId &&
          other.shopId == this.shopId &&
          other.shopName == this.shopName &&
          other.role == this.role);
}

class CachedShopMembershipsCompanion
    extends UpdateCompanion<CachedShopMembership> {
  final Value<String> userId;
  final Value<String> shopId;
  final Value<String> shopName;
  final Value<String> role;
  final Value<int> rowid;
  const CachedShopMembershipsCompanion({
    this.userId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.shopName = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedShopMembershipsCompanion.insert({
    required String userId,
    required String shopId,
    required String shopName,
    required String role,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       shopId = Value(shopId),
       shopName = Value(shopName),
       role = Value(role);
  static Insertable<CachedShopMembership> custom({
    Expression<String>? userId,
    Expression<String>? shopId,
    Expression<String>? shopName,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (shopId != null) 'shop_id': shopId,
      if (shopName != null) 'shop_name': shopName,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedShopMembershipsCompanion copyWith({
    Value<String>? userId,
    Value<String>? shopId,
    Value<String>? shopName,
    Value<String>? role,
    Value<int>? rowid,
  }) {
    return CachedShopMembershipsCompanion(
      userId: userId ?? this.userId,
      shopId: shopId ?? this.shopId,
      shopName: shopName ?? this.shopName,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedShopMembershipsCompanion(')
          ..write('userId: $userId, ')
          ..write('shopId: $shopId, ')
          ..write('shopName: $shopName, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, LocalCustomer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtUtcMicrosMeta =
      const VerificationMeta('createdAtUtcMicros');
  @override
  late final GeneratedColumn<int> createdAtUtcMicros = GeneratedColumn<int>(
    'created_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMicrosMeta =
      const VerificationMeta('updatedAtUtcMicros');
  @override
  late final GeneratedColumn<int> updatedAtUtcMicros = GeneratedColumn<int>(
    'updated_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedAtUtcMicrosMeta =
      const VerificationMeta('deletedAtUtcMicros');
  @override
  late final GeneratedColumn<int> deletedAtUtcMicros = GeneratedColumn<int>(
    'deleted_at_utc_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasLocalChangesMeta = const VerificationMeta(
    'hasLocalChanges',
  );
  @override
  late final GeneratedColumn<bool> hasLocalChanges = GeneratedColumn<bool>(
    'has_local_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_local_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shopId,
    name,
    phone,
    photoUrl,
    photoPath,
    balanceMinor,
    createdAtUtcMicros,
    updatedAtUtcMicros,
    revision,
    deletedAtUtcMicros,
    hasLocalChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCustomer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc_micros')) {
      context.handle(
        _createdAtUtcMicrosMeta,
        createdAtUtcMicros.isAcceptableOrUnknown(
          data['created_at_utc_micros']!,
          _createdAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMicrosMeta);
    }
    if (data.containsKey('updated_at_utc_micros')) {
      context.handle(
        _updatedAtUtcMicrosMeta,
        updatedAtUtcMicros.isAcceptableOrUnknown(
          data['updated_at_utc_micros']!,
          _updatedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMicrosMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('deleted_at_utc_micros')) {
      context.handle(
        _deletedAtUtcMicrosMeta,
        deletedAtUtcMicros.isAcceptableOrUnknown(
          data['deleted_at_utc_micros']!,
          _deletedAtUtcMicrosMeta,
        ),
      );
    }
    if (data.containsKey('has_local_changes')) {
      context.handle(
        _hasLocalChangesMeta,
        hasLocalChanges.isAcceptableOrUnknown(
          data['has_local_changes']!,
          _hasLocalChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      )!,
      createdAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_micros'],
      )!,
      updatedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_micros'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deletedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc_micros'],
      ),
      hasLocalChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_local_changes'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class LocalCustomer extends DataClass implements Insertable<LocalCustomer> {
  final String id;
  final String shopId;
  final String name;
  final String phone;
  final String? photoUrl;
  final String? photoPath;
  final int balanceMinor;
  final int createdAtUtcMicros;
  final int updatedAtUtcMicros;
  final int revision;
  final int? deletedAtUtcMicros;
  final bool hasLocalChanges;
  const LocalCustomer({
    required this.id,
    required this.shopId,
    required this.name,
    required this.phone,
    this.photoUrl,
    this.photoPath,
    required this.balanceMinor,
    required this.createdAtUtcMicros,
    required this.updatedAtUtcMicros,
    required this.revision,
    this.deletedAtUtcMicros,
    required this.hasLocalChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['balance_minor'] = Variable<int>(balanceMinor);
    map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros);
    map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || deletedAtUtcMicros != null) {
      map['deleted_at_utc_micros'] = Variable<int>(deletedAtUtcMicros);
    }
    map['has_local_changes'] = Variable<bool>(hasLocalChanges);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      shopId: Value(shopId),
      name: Value(name),
      phone: Value(phone),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      balanceMinor: Value(balanceMinor),
      createdAtUtcMicros: Value(createdAtUtcMicros),
      updatedAtUtcMicros: Value(updatedAtUtcMicros),
      revision: Value(revision),
      deletedAtUtcMicros: deletedAtUtcMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtcMicros),
      hasLocalChanges: Value(hasLocalChanges),
    );
  }

  factory LocalCustomer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomer(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      balanceMinor: serializer.fromJson<int>(json['balanceMinor']),
      createdAtUtcMicros: serializer.fromJson<int>(json['createdAtUtcMicros']),
      updatedAtUtcMicros: serializer.fromJson<int>(json['updatedAtUtcMicros']),
      revision: serializer.fromJson<int>(json['revision']),
      deletedAtUtcMicros: serializer.fromJson<int?>(json['deletedAtUtcMicros']),
      hasLocalChanges: serializer.fromJson<bool>(json['hasLocalChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'photoPath': serializer.toJson<String?>(photoPath),
      'balanceMinor': serializer.toJson<int>(balanceMinor),
      'createdAtUtcMicros': serializer.toJson<int>(createdAtUtcMicros),
      'updatedAtUtcMicros': serializer.toJson<int>(updatedAtUtcMicros),
      'revision': serializer.toJson<int>(revision),
      'deletedAtUtcMicros': serializer.toJson<int?>(deletedAtUtcMicros),
      'hasLocalChanges': serializer.toJson<bool>(hasLocalChanges),
    };
  }

  LocalCustomer copyWith({
    String? id,
    String? shopId,
    String? name,
    String? phone,
    Value<String?> photoUrl = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    int? balanceMinor,
    int? createdAtUtcMicros,
    int? updatedAtUtcMicros,
    int? revision,
    Value<int?> deletedAtUtcMicros = const Value.absent(),
    bool? hasLocalChanges,
  }) => LocalCustomer(
    id: id ?? this.id,
    shopId: shopId ?? this.shopId,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    balanceMinor: balanceMinor ?? this.balanceMinor,
    createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
    updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
    revision: revision ?? this.revision,
    deletedAtUtcMicros: deletedAtUtcMicros.present
        ? deletedAtUtcMicros.value
        : this.deletedAtUtcMicros,
    hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
  );
  LocalCustomer copyWithCompanion(CustomersCompanion data) {
    return LocalCustomer(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      createdAtUtcMicros: data.createdAtUtcMicros.present
          ? data.createdAtUtcMicros.value
          : this.createdAtUtcMicros,
      updatedAtUtcMicros: data.updatedAtUtcMicros.present
          ? data.updatedAtUtcMicros.value
          : this.updatedAtUtcMicros,
      revision: data.revision.present ? data.revision.value : this.revision,
      deletedAtUtcMicros: data.deletedAtUtcMicros.present
          ? data.deletedAtUtcMicros.value
          : this.deletedAtUtcMicros,
      hasLocalChanges: data.hasLocalChanges.present
          ? data.hasLocalChanges.value
          : this.hasLocalChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomer(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPath: $photoPath, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros, ')
          ..write('revision: $revision, ')
          ..write('deletedAtUtcMicros: $deletedAtUtcMicros, ')
          ..write('hasLocalChanges: $hasLocalChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shopId,
    name,
    phone,
    photoUrl,
    photoPath,
    balanceMinor,
    createdAtUtcMicros,
    updatedAtUtcMicros,
    revision,
    deletedAtUtcMicros,
    hasLocalChanges,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomer &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.photoUrl == this.photoUrl &&
          other.photoPath == this.photoPath &&
          other.balanceMinor == this.balanceMinor &&
          other.createdAtUtcMicros == this.createdAtUtcMicros &&
          other.updatedAtUtcMicros == this.updatedAtUtcMicros &&
          other.revision == this.revision &&
          other.deletedAtUtcMicros == this.deletedAtUtcMicros &&
          other.hasLocalChanges == this.hasLocalChanges);
}

class CustomersCompanion extends UpdateCompanion<LocalCustomer> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> name;
  final Value<String> phone;
  final Value<String?> photoUrl;
  final Value<String?> photoPath;
  final Value<int> balanceMinor;
  final Value<int> createdAtUtcMicros;
  final Value<int> updatedAtUtcMicros;
  final Value<int> revision;
  final Value<int?> deletedAtUtcMicros;
  final Value<bool> hasLocalChanges;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.createdAtUtcMicros = const Value.absent(),
    this.updatedAtUtcMicros = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAtUtcMicros = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String shopId,
    required String name,
    this.phone = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    required int createdAtUtcMicros,
    required int updatedAtUtcMicros,
    this.revision = const Value.absent(),
    this.deletedAtUtcMicros = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shopId = Value(shopId),
       name = Value(name),
       createdAtUtcMicros = Value(createdAtUtcMicros),
       updatedAtUtcMicros = Value(updatedAtUtcMicros);
  static Insertable<LocalCustomer> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? photoUrl,
    Expression<String>? photoPath,
    Expression<int>? balanceMinor,
    Expression<int>? createdAtUtcMicros,
    Expression<int>? updatedAtUtcMicros,
    Expression<int>? revision,
    Expression<int>? deletedAtUtcMicros,
    Expression<bool>? hasLocalChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (photoPath != null) 'photo_path': photoPath,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (createdAtUtcMicros != null)
        'created_at_utc_micros': createdAtUtcMicros,
      if (updatedAtUtcMicros != null)
        'updated_at_utc_micros': updatedAtUtcMicros,
      if (revision != null) 'revision': revision,
      if (deletedAtUtcMicros != null)
        'deleted_at_utc_micros': deletedAtUtcMicros,
      if (hasLocalChanges != null) 'has_local_changes': hasLocalChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? shopId,
    Value<String>? name,
    Value<String>? phone,
    Value<String?>? photoUrl,
    Value<String?>? photoPath,
    Value<int>? balanceMinor,
    Value<int>? createdAtUtcMicros,
    Value<int>? updatedAtUtcMicros,
    Value<int>? revision,
    Value<int?>? deletedAtUtcMicros,
    Value<bool>? hasLocalChanges,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPath: photoPath ?? this.photoPath,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
      updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
      revision: revision ?? this.revision,
      deletedAtUtcMicros: deletedAtUtcMicros ?? this.deletedAtUtcMicros,
      hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (createdAtUtcMicros.present) {
      map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros.value);
    }
    if (updatedAtUtcMicros.present) {
      map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAtUtcMicros.present) {
      map['deleted_at_utc_micros'] = Variable<int>(deletedAtUtcMicros.value);
    }
    if (hasLocalChanges.present) {
      map['has_local_changes'] = Variable<bool>(hasLocalChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPath: $photoPath, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros, ')
          ..write('revision: $revision, ')
          ..write('deletedAtUtcMicros: $deletedAtUtcMicros, ')
          ..write('hasLocalChanges: $hasLocalChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptUrlMeta = const VerificationMeta(
    'receiptUrl',
  );
  @override
  late final GeneratedColumn<String> receiptUrl = GeneratedColumn<String>(
    'receipt_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptPathMeta = const VerificationMeta(
    'receiptPath',
  );
  @override
  late final GeneratedColumn<String> receiptPath = GeneratedColumn<String>(
    'receipt_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMicrosMeta =
      const VerificationMeta('createdAtUtcMicros');
  @override
  late final GeneratedColumn<int> createdAtUtcMicros = GeneratedColumn<int>(
    'created_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deletedAtUtcMicrosMeta =
      const VerificationMeta('deletedAtUtcMicros');
  @override
  late final GeneratedColumn<int> deletedAtUtcMicros = GeneratedColumn<int>(
    'deleted_at_utc_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasLocalChangesMeta = const VerificationMeta(
    'hasLocalChanges',
  );
  @override
  late final GeneratedColumn<bool> hasLocalChanges = GeneratedColumn<bool>(
    'has_local_changes',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_local_changes" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shopId,
    customerId,
    type,
    amountMinor,
    note,
    receiptUrl,
    receiptPath,
    createdAtUtcMicros,
    createdBy,
    revision,
    deletedAtUtcMicros,
    hasLocalChanges,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('receipt_url')) {
      context.handle(
        _receiptUrlMeta,
        receiptUrl.isAcceptableOrUnknown(data['receipt_url']!, _receiptUrlMeta),
      );
    }
    if (data.containsKey('receipt_path')) {
      context.handle(
        _receiptPathMeta,
        receiptPath.isAcceptableOrUnknown(
          data['receipt_path']!,
          _receiptPathMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc_micros')) {
      context.handle(
        _createdAtUtcMicrosMeta,
        createdAtUtcMicros.isAcceptableOrUnknown(
          data['created_at_utc_micros']!,
          _createdAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMicrosMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('deleted_at_utc_micros')) {
      context.handle(
        _deletedAtUtcMicrosMeta,
        deletedAtUtcMicros.isAcceptableOrUnknown(
          data['deleted_at_utc_micros']!,
          _deletedAtUtcMicrosMeta,
        ),
      );
    }
    if (data.containsKey('has_local_changes')) {
      context.handle(
        _hasLocalChangesMeta,
        hasLocalChanges.isAcceptableOrUnknown(
          data['has_local_changes']!,
          _hasLocalChangesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      receiptUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_url'],
      ),
      receiptPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_path'],
      ),
      createdAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_micros'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      deletedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc_micros'],
      ),
      hasLocalChanges: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_local_changes'],
      )!,
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class Entry extends DataClass implements Insertable<Entry> {
  final String id;
  final String shopId;
  final String customerId;
  final String type;
  final int amountMinor;
  final String? note;
  final String? receiptUrl;
  final String? receiptPath;
  final int createdAtUtcMicros;
  final String? createdBy;
  final int revision;
  final int? deletedAtUtcMicros;
  final bool hasLocalChanges;
  const Entry({
    required this.id,
    required this.shopId,
    required this.customerId,
    required this.type,
    required this.amountMinor,
    this.note,
    this.receiptUrl,
    this.receiptPath,
    required this.createdAtUtcMicros,
    this.createdBy,
    required this.revision,
    this.deletedAtUtcMicros,
    required this.hasLocalChanges,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['shop_id'] = Variable<String>(shopId);
    map['customer_id'] = Variable<String>(customerId);
    map['type'] = Variable<String>(type);
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || receiptUrl != null) {
      map['receipt_url'] = Variable<String>(receiptUrl);
    }
    if (!nullToAbsent || receiptPath != null) {
      map['receipt_path'] = Variable<String>(receiptPath);
    }
    map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || deletedAtUtcMicros != null) {
      map['deleted_at_utc_micros'] = Variable<int>(deletedAtUtcMicros);
    }
    map['has_local_changes'] = Variable<bool>(hasLocalChanges);
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      shopId: Value(shopId),
      customerId: Value(customerId),
      type: Value(type),
      amountMinor: Value(amountMinor),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      receiptUrl: receiptUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptUrl),
      receiptPath: receiptPath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptPath),
      createdAtUtcMicros: Value(createdAtUtcMicros),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      revision: Value(revision),
      deletedAtUtcMicros: deletedAtUtcMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtcMicros),
      hasLocalChanges: Value(hasLocalChanges),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<String>(json['id']),
      shopId: serializer.fromJson<String>(json['shopId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      type: serializer.fromJson<String>(json['type']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      note: serializer.fromJson<String?>(json['note']),
      receiptUrl: serializer.fromJson<String?>(json['receiptUrl']),
      receiptPath: serializer.fromJson<String?>(json['receiptPath']),
      createdAtUtcMicros: serializer.fromJson<int>(json['createdAtUtcMicros']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      revision: serializer.fromJson<int>(json['revision']),
      deletedAtUtcMicros: serializer.fromJson<int?>(json['deletedAtUtcMicros']),
      hasLocalChanges: serializer.fromJson<bool>(json['hasLocalChanges']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shopId': serializer.toJson<String>(shopId),
      'customerId': serializer.toJson<String>(customerId),
      'type': serializer.toJson<String>(type),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'note': serializer.toJson<String?>(note),
      'receiptUrl': serializer.toJson<String?>(receiptUrl),
      'receiptPath': serializer.toJson<String?>(receiptPath),
      'createdAtUtcMicros': serializer.toJson<int>(createdAtUtcMicros),
      'createdBy': serializer.toJson<String?>(createdBy),
      'revision': serializer.toJson<int>(revision),
      'deletedAtUtcMicros': serializer.toJson<int?>(deletedAtUtcMicros),
      'hasLocalChanges': serializer.toJson<bool>(hasLocalChanges),
    };
  }

  Entry copyWith({
    String? id,
    String? shopId,
    String? customerId,
    String? type,
    int? amountMinor,
    Value<String?> note = const Value.absent(),
    Value<String?> receiptUrl = const Value.absent(),
    Value<String?> receiptPath = const Value.absent(),
    int? createdAtUtcMicros,
    Value<String?> createdBy = const Value.absent(),
    int? revision,
    Value<int?> deletedAtUtcMicros = const Value.absent(),
    bool? hasLocalChanges,
  }) => Entry(
    id: id ?? this.id,
    shopId: shopId ?? this.shopId,
    customerId: customerId ?? this.customerId,
    type: type ?? this.type,
    amountMinor: amountMinor ?? this.amountMinor,
    note: note.present ? note.value : this.note,
    receiptUrl: receiptUrl.present ? receiptUrl.value : this.receiptUrl,
    receiptPath: receiptPath.present ? receiptPath.value : this.receiptPath,
    createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    revision: revision ?? this.revision,
    deletedAtUtcMicros: deletedAtUtcMicros.present
        ? deletedAtUtcMicros.value
        : this.deletedAtUtcMicros,
    hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      type: data.type.present ? data.type.value : this.type,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      note: data.note.present ? data.note.value : this.note,
      receiptUrl: data.receiptUrl.present
          ? data.receiptUrl.value
          : this.receiptUrl,
      receiptPath: data.receiptPath.present
          ? data.receiptPath.value
          : this.receiptPath,
      createdAtUtcMicros: data.createdAtUtcMicros.present
          ? data.createdAtUtcMicros.value
          : this.createdAtUtcMicros,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      revision: data.revision.present ? data.revision.value : this.revision,
      deletedAtUtcMicros: data.deletedAtUtcMicros.present
          ? data.deletedAtUtcMicros.value
          : this.deletedAtUtcMicros,
      hasLocalChanges: data.hasLocalChanges.present
          ? data.hasLocalChanges.value
          : this.hasLocalChanges,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('note: $note, ')
          ..write('receiptUrl: $receiptUrl, ')
          ..write('receiptPath: $receiptPath, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('createdBy: $createdBy, ')
          ..write('revision: $revision, ')
          ..write('deletedAtUtcMicros: $deletedAtUtcMicros, ')
          ..write('hasLocalChanges: $hasLocalChanges')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shopId,
    customerId,
    type,
    amountMinor,
    note,
    receiptUrl,
    receiptPath,
    createdAtUtcMicros,
    createdBy,
    revision,
    deletedAtUtcMicros,
    hasLocalChanges,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.shopId == this.shopId &&
          other.customerId == this.customerId &&
          other.type == this.type &&
          other.amountMinor == this.amountMinor &&
          other.note == this.note &&
          other.receiptUrl == this.receiptUrl &&
          other.receiptPath == this.receiptPath &&
          other.createdAtUtcMicros == this.createdAtUtcMicros &&
          other.createdBy == this.createdBy &&
          other.revision == this.revision &&
          other.deletedAtUtcMicros == this.deletedAtUtcMicros &&
          other.hasLocalChanges == this.hasLocalChanges);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<String> id;
  final Value<String> shopId;
  final Value<String> customerId;
  final Value<String> type;
  final Value<int> amountMinor;
  final Value<String?> note;
  final Value<String?> receiptUrl;
  final Value<String?> receiptPath;
  final Value<int> createdAtUtcMicros;
  final Value<String?> createdBy;
  final Value<int> revision;
  final Value<int?> deletedAtUtcMicros;
  final Value<bool> hasLocalChanges;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.shopId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.type = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.note = const Value.absent(),
    this.receiptUrl = const Value.absent(),
    this.receiptPath = const Value.absent(),
    this.createdAtUtcMicros = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAtUtcMicros = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    required String shopId,
    required String customerId,
    required String type,
    required int amountMinor,
    this.note = const Value.absent(),
    this.receiptUrl = const Value.absent(),
    this.receiptPath = const Value.absent(),
    required int createdAtUtcMicros,
    this.createdBy = const Value.absent(),
    this.revision = const Value.absent(),
    this.deletedAtUtcMicros = const Value.absent(),
    this.hasLocalChanges = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       shopId = Value(shopId),
       customerId = Value(customerId),
       type = Value(type),
       amountMinor = Value(amountMinor),
       createdAtUtcMicros = Value(createdAtUtcMicros);
  static Insertable<Entry> custom({
    Expression<String>? id,
    Expression<String>? shopId,
    Expression<String>? customerId,
    Expression<String>? type,
    Expression<int>? amountMinor,
    Expression<String>? note,
    Expression<String>? receiptUrl,
    Expression<String>? receiptPath,
    Expression<int>? createdAtUtcMicros,
    Expression<String>? createdBy,
    Expression<int>? revision,
    Expression<int>? deletedAtUtcMicros,
    Expression<bool>? hasLocalChanges,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shopId != null) 'shop_id': shopId,
      if (customerId != null) 'customer_id': customerId,
      if (type != null) 'type': type,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (note != null) 'note': note,
      if (receiptUrl != null) 'receipt_url': receiptUrl,
      if (receiptPath != null) 'receipt_path': receiptPath,
      if (createdAtUtcMicros != null)
        'created_at_utc_micros': createdAtUtcMicros,
      if (createdBy != null) 'created_by': createdBy,
      if (revision != null) 'revision': revision,
      if (deletedAtUtcMicros != null)
        'deleted_at_utc_micros': deletedAtUtcMicros,
      if (hasLocalChanges != null) 'has_local_changes': hasLocalChanges,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? shopId,
    Value<String>? customerId,
    Value<String>? type,
    Value<int>? amountMinor,
    Value<String?>? note,
    Value<String?>? receiptUrl,
    Value<String?>? receiptPath,
    Value<int>? createdAtUtcMicros,
    Value<String?>? createdBy,
    Value<int>? revision,
    Value<int?>? deletedAtUtcMicros,
    Value<bool>? hasLocalChanges,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      customerId: customerId ?? this.customerId,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      note: note ?? this.note,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      receiptPath: receiptPath ?? this.receiptPath,
      createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
      createdBy: createdBy ?? this.createdBy,
      revision: revision ?? this.revision,
      deletedAtUtcMicros: deletedAtUtcMicros ?? this.deletedAtUtcMicros,
      hasLocalChanges: hasLocalChanges ?? this.hasLocalChanges,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (receiptUrl.present) {
      map['receipt_url'] = Variable<String>(receiptUrl.value);
    }
    if (receiptPath.present) {
      map['receipt_path'] = Variable<String>(receiptPath.value);
    }
    if (createdAtUtcMicros.present) {
      map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (deletedAtUtcMicros.present) {
      map['deleted_at_utc_micros'] = Variable<int>(deletedAtUtcMicros.value);
    }
    if (hasLocalChanges.present) {
      map['has_local_changes'] = Variable<bool>(hasLocalChanges.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('shopId: $shopId, ')
          ..write('customerId: $customerId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('note: $note, ')
          ..write('receiptUrl: $receiptUrl, ')
          ..write('receiptPath: $receiptPath, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('createdBy: $createdBy, ')
          ..write('revision: $revision, ')
          ..write('deletedAtUtcMicros: $deletedAtUtcMicros, ')
          ..write('hasLocalChanges: $hasLocalChanges, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BootstrapProgressTable extends BootstrapProgress
    with TableInfo<$BootstrapProgressTable, BootstrapProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BootstrapProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorIdMeta = const VerificationMeta(
    'cursorId',
  );
  @override
  late final GeneratedColumn<String> cursorId = GeneratedColumn<String>(
    'cursor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCompleteMeta = const VerificationMeta(
    'isComplete',
  );
  @override
  late final GeneratedColumn<bool> isComplete = GeneratedColumn<bool>(
    'is_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtUtcMicrosMeta =
      const VerificationMeta('updatedAtUtcMicros');
  @override
  late final GeneratedColumn<int> updatedAtUtcMicros = GeneratedColumn<int>(
    'updated_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    entity,
    cursorId,
    isComplete,
    updatedAtUtcMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bootstrap_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<BootstrapProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('cursor_id')) {
      context.handle(
        _cursorIdMeta,
        cursorId.isAcceptableOrUnknown(data['cursor_id']!, _cursorIdMeta),
      );
    }
    if (data.containsKey('is_complete')) {
      context.handle(
        _isCompleteMeta,
        isComplete.isAcceptableOrUnknown(data['is_complete']!, _isCompleteMeta),
      );
    }
    if (data.containsKey('updated_at_utc_micros')) {
      context.handle(
        _updatedAtUtcMicrosMeta,
        updatedAtUtcMicros.isAcceptableOrUnknown(
          data['updated_at_utc_micros']!,
          _updatedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, entity};
  @override
  BootstrapProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BootstrapProgressData(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      cursorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor_id'],
      ),
      isComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_complete'],
      )!,
      updatedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_micros'],
      )!,
    );
  }

  @override
  $BootstrapProgressTable createAlias(String alias) {
    return $BootstrapProgressTable(attachedDatabase, alias);
  }
}

class BootstrapProgressData extends DataClass
    implements Insertable<BootstrapProgressData> {
  final String shopId;
  final String entity;
  final String? cursorId;
  final bool isComplete;
  final int updatedAtUtcMicros;
  const BootstrapProgressData({
    required this.shopId,
    required this.entity,
    this.cursorId,
    required this.isComplete,
    required this.updatedAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['entity'] = Variable<String>(entity);
    if (!nullToAbsent || cursorId != null) {
      map['cursor_id'] = Variable<String>(cursorId);
    }
    map['is_complete'] = Variable<bool>(isComplete);
    map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros);
    return map;
  }

  BootstrapProgressCompanion toCompanion(bool nullToAbsent) {
    return BootstrapProgressCompanion(
      shopId: Value(shopId),
      entity: Value(entity),
      cursorId: cursorId == null && nullToAbsent
          ? const Value.absent()
          : Value(cursorId),
      isComplete: Value(isComplete),
      updatedAtUtcMicros: Value(updatedAtUtcMicros),
    );
  }

  factory BootstrapProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BootstrapProgressData(
      shopId: serializer.fromJson<String>(json['shopId']),
      entity: serializer.fromJson<String>(json['entity']),
      cursorId: serializer.fromJson<String?>(json['cursorId']),
      isComplete: serializer.fromJson<bool>(json['isComplete']),
      updatedAtUtcMicros: serializer.fromJson<int>(json['updatedAtUtcMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'entity': serializer.toJson<String>(entity),
      'cursorId': serializer.toJson<String?>(cursorId),
      'isComplete': serializer.toJson<bool>(isComplete),
      'updatedAtUtcMicros': serializer.toJson<int>(updatedAtUtcMicros),
    };
  }

  BootstrapProgressData copyWith({
    String? shopId,
    String? entity,
    Value<String?> cursorId = const Value.absent(),
    bool? isComplete,
    int? updatedAtUtcMicros,
  }) => BootstrapProgressData(
    shopId: shopId ?? this.shopId,
    entity: entity ?? this.entity,
    cursorId: cursorId.present ? cursorId.value : this.cursorId,
    isComplete: isComplete ?? this.isComplete,
    updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
  );
  BootstrapProgressData copyWithCompanion(BootstrapProgressCompanion data) {
    return BootstrapProgressData(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      entity: data.entity.present ? data.entity.value : this.entity,
      cursorId: data.cursorId.present ? data.cursorId.value : this.cursorId,
      isComplete: data.isComplete.present
          ? data.isComplete.value
          : this.isComplete,
      updatedAtUtcMicros: data.updatedAtUtcMicros.present
          ? data.updatedAtUtcMicros.value
          : this.updatedAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BootstrapProgressData(')
          ..write('shopId: $shopId, ')
          ..write('entity: $entity, ')
          ..write('cursorId: $cursorId, ')
          ..write('isComplete: $isComplete, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(shopId, entity, cursorId, isComplete, updatedAtUtcMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BootstrapProgressData &&
          other.shopId == this.shopId &&
          other.entity == this.entity &&
          other.cursorId == this.cursorId &&
          other.isComplete == this.isComplete &&
          other.updatedAtUtcMicros == this.updatedAtUtcMicros);
}

class BootstrapProgressCompanion
    extends UpdateCompanion<BootstrapProgressData> {
  final Value<String> shopId;
  final Value<String> entity;
  final Value<String?> cursorId;
  final Value<bool> isComplete;
  final Value<int> updatedAtUtcMicros;
  final Value<int> rowid;
  const BootstrapProgressCompanion({
    this.shopId = const Value.absent(),
    this.entity = const Value.absent(),
    this.cursorId = const Value.absent(),
    this.isComplete = const Value.absent(),
    this.updatedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BootstrapProgressCompanion.insert({
    required String shopId,
    required String entity,
    this.cursorId = const Value.absent(),
    this.isComplete = const Value.absent(),
    required int updatedAtUtcMicros,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       entity = Value(entity),
       updatedAtUtcMicros = Value(updatedAtUtcMicros);
  static Insertable<BootstrapProgressData> custom({
    Expression<String>? shopId,
    Expression<String>? entity,
    Expression<String>? cursorId,
    Expression<bool>? isComplete,
    Expression<int>? updatedAtUtcMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (entity != null) 'entity': entity,
      if (cursorId != null) 'cursor_id': cursorId,
      if (isComplete != null) 'is_complete': isComplete,
      if (updatedAtUtcMicros != null)
        'updated_at_utc_micros': updatedAtUtcMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BootstrapProgressCompanion copyWith({
    Value<String>? shopId,
    Value<String>? entity,
    Value<String?>? cursorId,
    Value<bool>? isComplete,
    Value<int>? updatedAtUtcMicros,
    Value<int>? rowid,
  }) {
    return BootstrapProgressCompanion(
      shopId: shopId ?? this.shopId,
      entity: entity ?? this.entity,
      cursorId: cursorId ?? this.cursorId,
      isComplete: isComplete ?? this.isComplete,
      updatedAtUtcMicros: updatedAtUtcMicros ?? this.updatedAtUtcMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (cursorId.present) {
      map['cursor_id'] = Variable<String>(cursorId.value);
    }
    if (isComplete.present) {
      map['is_complete'] = Variable<bool>(isComplete.value);
    }
    if (updatedAtUtcMicros.present) {
      map['updated_at_utc_micros'] = Variable<int>(updatedAtUtcMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BootstrapProgressCompanion(')
          ..write('shopId: $shopId, ')
          ..write('entity: $entity, ')
          ..write('cursorId: $cursorId, ')
          ..write('isComplete: $isComplete, ')
          ..write('updatedAtUtcMicros: $updatedAtUtcMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalDeviceIdentitiesTable extends LocalDeviceIdentities
    with TableInfo<$LocalDeviceIdentitiesTable, LocalDeviceIdentity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalDeviceIdentitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtUtcMicrosMeta =
      const VerificationMeta('createdAtUtcMicros');
  @override
  late final GeneratedColumn<int> createdAtUtcMicros = GeneratedColumn<int>(
    'created_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, deviceId, createdAtUtcMicros];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_device_identities';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDeviceIdentity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('created_at_utc_micros')) {
      context.handle(
        _createdAtUtcMicrosMeta,
        createdAtUtcMicros.isAcceptableOrUnknown(
          data['created_at_utc_micros']!,
          _createdAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDeviceIdentity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDeviceIdentity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      createdAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_micros'],
      )!,
    );
  }

  @override
  $LocalDeviceIdentitiesTable createAlias(String alias) {
    return $LocalDeviceIdentitiesTable(attachedDatabase, alias);
  }
}

class LocalDeviceIdentity extends DataClass
    implements Insertable<LocalDeviceIdentity> {
  final int id;
  final String deviceId;
  final int createdAtUtcMicros;
  const LocalDeviceIdentity({
    required this.id,
    required this.deviceId,
    required this.createdAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros);
    return map;
  }

  LocalDeviceIdentitiesCompanion toCompanion(bool nullToAbsent) {
    return LocalDeviceIdentitiesCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      createdAtUtcMicros: Value(createdAtUtcMicros),
    );
  }

  factory LocalDeviceIdentity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDeviceIdentity(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      createdAtUtcMicros: serializer.fromJson<int>(json['createdAtUtcMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'createdAtUtcMicros': serializer.toJson<int>(createdAtUtcMicros),
    };
  }

  LocalDeviceIdentity copyWith({
    int? id,
    String? deviceId,
    int? createdAtUtcMicros,
  }) => LocalDeviceIdentity(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
  );
  LocalDeviceIdentity copyWithCompanion(LocalDeviceIdentitiesCompanion data) {
    return LocalDeviceIdentity(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      createdAtUtcMicros: data.createdAtUtcMicros.present
          ? data.createdAtUtcMicros.value
          : this.createdAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDeviceIdentity(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deviceId, createdAtUtcMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDeviceIdentity &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.createdAtUtcMicros == this.createdAtUtcMicros);
}

class LocalDeviceIdentitiesCompanion
    extends UpdateCompanion<LocalDeviceIdentity> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<int> createdAtUtcMicros;
  const LocalDeviceIdentitiesCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.createdAtUtcMicros = const Value.absent(),
  });
  LocalDeviceIdentitiesCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    required int createdAtUtcMicros,
  }) : deviceId = Value(deviceId),
       createdAtUtcMicros = Value(createdAtUtcMicros);
  static Insertable<LocalDeviceIdentity> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<int>? createdAtUtcMicros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (createdAtUtcMicros != null)
        'created_at_utc_micros': createdAtUtcMicros,
    });
  }

  LocalDeviceIdentitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<int>? createdAtUtcMicros,
  }) {
    return LocalDeviceIdentitiesCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (createdAtUtcMicros.present) {
      map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalDeviceIdentitiesCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros')
          ..write(')'))
        .toString();
  }
}

class $DeviceSequencesTable extends DeviceSequences
    with TableInfo<$DeviceSequencesTable, DeviceSequence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceSequencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSequenceMeta = const VerificationMeta(
    'lastSequence',
  );
  @override
  late final GeneratedColumn<int> lastSequence = GeneratedColumn<int>(
    'last_sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [shopId, deviceId, lastSequence];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_sequences';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceSequence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('last_sequence')) {
      context.handle(
        _lastSequenceMeta,
        lastSequence.isAcceptableOrUnknown(
          data['last_sequence']!,
          _lastSequenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSequenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, deviceId};
  @override
  DeviceSequence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSequence(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      lastSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sequence'],
      )!,
    );
  }

  @override
  $DeviceSequencesTable createAlias(String alias) {
    return $DeviceSequencesTable(attachedDatabase, alias);
  }
}

class DeviceSequence extends DataClass implements Insertable<DeviceSequence> {
  final String shopId;
  final String deviceId;
  final int lastSequence;
  const DeviceSequence({
    required this.shopId,
    required this.deviceId,
    required this.lastSequence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['device_id'] = Variable<String>(deviceId);
    map['last_sequence'] = Variable<int>(lastSequence);
    return map;
  }

  DeviceSequencesCompanion toCompanion(bool nullToAbsent) {
    return DeviceSequencesCompanion(
      shopId: Value(shopId),
      deviceId: Value(deviceId),
      lastSequence: Value(lastSequence),
    );
  }

  factory DeviceSequence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSequence(
      shopId: serializer.fromJson<String>(json['shopId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      lastSequence: serializer.fromJson<int>(json['lastSequence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'deviceId': serializer.toJson<String>(deviceId),
      'lastSequence': serializer.toJson<int>(lastSequence),
    };
  }

  DeviceSequence copyWith({
    String? shopId,
    String? deviceId,
    int? lastSequence,
  }) => DeviceSequence(
    shopId: shopId ?? this.shopId,
    deviceId: deviceId ?? this.deviceId,
    lastSequence: lastSequence ?? this.lastSequence,
  );
  DeviceSequence copyWithCompanion(DeviceSequencesCompanion data) {
    return DeviceSequence(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      lastSequence: data.lastSequence.present
          ? data.lastSequence.value
          : this.lastSequence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSequence(')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSequence: $lastSequence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shopId, deviceId, lastSequence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceSequence &&
          other.shopId == this.shopId &&
          other.deviceId == this.deviceId &&
          other.lastSequence == this.lastSequence);
}

class DeviceSequencesCompanion extends UpdateCompanion<DeviceSequence> {
  final Value<String> shopId;
  final Value<String> deviceId;
  final Value<int> lastSequence;
  final Value<int> rowid;
  const DeviceSequencesCompanion({
    this.shopId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.lastSequence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceSequencesCompanion.insert({
    required String shopId,
    required String deviceId,
    required int lastSequence,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       deviceId = Value(deviceId),
       lastSequence = Value(lastSequence);
  static Insertable<DeviceSequence> custom({
    Expression<String>? shopId,
    Expression<String>? deviceId,
    Expression<int>? lastSequence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (deviceId != null) 'device_id': deviceId,
      if (lastSequence != null) 'last_sequence': lastSequence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceSequencesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? deviceId,
    Value<int>? lastSequence,
    Value<int>? rowid,
  }) {
    return DeviceSequencesCompanion(
      shopId: shopId ?? this.shopId,
      deviceId: deviceId ?? this.deviceId,
      lastSequence: lastSequence ?? this.lastSequence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (lastSequence.present) {
      map['last_sequence'] = Variable<int>(lastSequence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSequencesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSequence: $lastSequence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEventsTable extends SyncEvents
    with TableInfo<$SyncEventsTable, SyncEventData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorIdMeta = const VerificationMeta(
    'actorId',
  );
  @override
  late final GeneratedColumn<String> actorId = GeneratedColumn<String>(
    'actor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMicrosMeta =
      const VerificationMeta('createdAtUtcMicros');
  @override
  late final GeneratedColumn<int> createdAtUtcMicros = GeneratedColumn<int>(
    'created_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _integritySha256Meta = const VerificationMeta(
    'integritySha256',
  );
  @override
  late final GeneratedColumn<String> integritySha256 = GeneratedColumn<String>(
    'integrity_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _causationIdMeta = const VerificationMeta(
    'causationId',
  );
  @override
  late final GeneratedColumn<String> causationId = GeneratedColumn<String>(
    'causation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correlationIdMeta = const VerificationMeta(
    'correlationId',
  );
  @override
  late final GeneratedColumn<String> correlationId = GeneratedColumn<String>(
    'correlation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    shopId,
    entityType,
    entityId,
    eventType,
    schemaVersion,
    deviceId,
    actorId,
    createdAtUtcMicros,
    sequence,
    payloadJson,
    integritySha256,
    causationId,
    correlationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEventData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('actor_id')) {
      context.handle(
        _actorIdMeta,
        actorId.isAcceptableOrUnknown(data['actor_id']!, _actorIdMeta),
      );
    }
    if (data.containsKey('created_at_utc_micros')) {
      context.handle(
        _createdAtUtcMicrosMeta,
        createdAtUtcMicros.isAcceptableOrUnknown(
          data['created_at_utc_micros']!,
          _createdAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMicrosMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('integrity_sha256')) {
      context.handle(
        _integritySha256Meta,
        integritySha256.isAcceptableOrUnknown(
          data['integrity_sha256']!,
          _integritySha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_integritySha256Meta);
    }
    if (data.containsKey('causation_id')) {
      context.handle(
        _causationIdMeta,
        causationId.isAcceptableOrUnknown(
          data['causation_id']!,
          _causationIdMeta,
        ),
      );
    }
    if (data.containsKey('correlation_id')) {
      context.handle(
        _correlationIdMeta,
        correlationId.isAcceptableOrUnknown(
          data['correlation_id']!,
          _correlationIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  SyncEventData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEventData(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      actorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_id'],
      ),
      createdAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_micros'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      integritySha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}integrity_sha256'],
      )!,
      causationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}causation_id'],
      ),
      correlationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correlation_id'],
      ),
    );
  }

  @override
  $SyncEventsTable createAlias(String alias) {
    return $SyncEventsTable(attachedDatabase, alias);
  }
}

class SyncEventData extends DataClass implements Insertable<SyncEventData> {
  final String eventId;
  final String shopId;
  final String entityType;
  final String entityId;
  final String eventType;
  final int schemaVersion;
  final String deviceId;
  final String? actorId;
  final int createdAtUtcMicros;
  final int sequence;
  final String payloadJson;
  final String integritySha256;
  final String? causationId;
  final String? correlationId;
  const SyncEventData({
    required this.eventId,
    required this.shopId,
    required this.entityType,
    required this.entityId,
    required this.eventType,
    required this.schemaVersion,
    required this.deviceId,
    this.actorId,
    required this.createdAtUtcMicros,
    required this.sequence,
    required this.payloadJson,
    required this.integritySha256,
    this.causationId,
    this.correlationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['shop_id'] = Variable<String>(shopId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['event_type'] = Variable<String>(eventType);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || actorId != null) {
      map['actor_id'] = Variable<String>(actorId);
    }
    map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros);
    map['sequence'] = Variable<int>(sequence);
    map['payload_json'] = Variable<String>(payloadJson);
    map['integrity_sha256'] = Variable<String>(integritySha256);
    if (!nullToAbsent || causationId != null) {
      map['causation_id'] = Variable<String>(causationId);
    }
    if (!nullToAbsent || correlationId != null) {
      map['correlation_id'] = Variable<String>(correlationId);
    }
    return map;
  }

  SyncEventsCompanion toCompanion(bool nullToAbsent) {
    return SyncEventsCompanion(
      eventId: Value(eventId),
      shopId: Value(shopId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      eventType: Value(eventType),
      schemaVersion: Value(schemaVersion),
      deviceId: Value(deviceId),
      actorId: actorId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorId),
      createdAtUtcMicros: Value(createdAtUtcMicros),
      sequence: Value(sequence),
      payloadJson: Value(payloadJson),
      integritySha256: Value(integritySha256),
      causationId: causationId == null && nullToAbsent
          ? const Value.absent()
          : Value(causationId),
      correlationId: correlationId == null && nullToAbsent
          ? const Value.absent()
          : Value(correlationId),
    );
  }

  factory SyncEventData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEventData(
      eventId: serializer.fromJson<String>(json['eventId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      actorId: serializer.fromJson<String?>(json['actorId']),
      createdAtUtcMicros: serializer.fromJson<int>(json['createdAtUtcMicros']),
      sequence: serializer.fromJson<int>(json['sequence']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      integritySha256: serializer.fromJson<String>(json['integritySha256']),
      causationId: serializer.fromJson<String?>(json['causationId']),
      correlationId: serializer.fromJson<String?>(json['correlationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'shopId': serializer.toJson<String>(shopId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'eventType': serializer.toJson<String>(eventType),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'deviceId': serializer.toJson<String>(deviceId),
      'actorId': serializer.toJson<String?>(actorId),
      'createdAtUtcMicros': serializer.toJson<int>(createdAtUtcMicros),
      'sequence': serializer.toJson<int>(sequence),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'integritySha256': serializer.toJson<String>(integritySha256),
      'causationId': serializer.toJson<String?>(causationId),
      'correlationId': serializer.toJson<String?>(correlationId),
    };
  }

  SyncEventData copyWith({
    String? eventId,
    String? shopId,
    String? entityType,
    String? entityId,
    String? eventType,
    int? schemaVersion,
    String? deviceId,
    Value<String?> actorId = const Value.absent(),
    int? createdAtUtcMicros,
    int? sequence,
    String? payloadJson,
    String? integritySha256,
    Value<String?> causationId = const Value.absent(),
    Value<String?> correlationId = const Value.absent(),
  }) => SyncEventData(
    eventId: eventId ?? this.eventId,
    shopId: shopId ?? this.shopId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    eventType: eventType ?? this.eventType,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    deviceId: deviceId ?? this.deviceId,
    actorId: actorId.present ? actorId.value : this.actorId,
    createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
    sequence: sequence ?? this.sequence,
    payloadJson: payloadJson ?? this.payloadJson,
    integritySha256: integritySha256 ?? this.integritySha256,
    causationId: causationId.present ? causationId.value : this.causationId,
    correlationId: correlationId.present
        ? correlationId.value
        : this.correlationId,
  );
  SyncEventData copyWithCompanion(SyncEventsCompanion data) {
    return SyncEventData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      actorId: data.actorId.present ? data.actorId.value : this.actorId,
      createdAtUtcMicros: data.createdAtUtcMicros.present
          ? data.createdAtUtcMicros.value
          : this.createdAtUtcMicros,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      integritySha256: data.integritySha256.present
          ? data.integritySha256.value
          : this.integritySha256,
      causationId: data.causationId.present
          ? data.causationId.value
          : this.causationId,
      correlationId: data.correlationId.present
          ? data.correlationId.value
          : this.correlationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventData(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('eventType: $eventType, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('deviceId: $deviceId, ')
          ..write('actorId: $actorId, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('sequence: $sequence, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('integritySha256: $integritySha256, ')
          ..write('causationId: $causationId, ')
          ..write('correlationId: $correlationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    shopId,
    entityType,
    entityId,
    eventType,
    schemaVersion,
    deviceId,
    actorId,
    createdAtUtcMicros,
    sequence,
    payloadJson,
    integritySha256,
    causationId,
    correlationId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEventData &&
          other.eventId == this.eventId &&
          other.shopId == this.shopId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.eventType == this.eventType &&
          other.schemaVersion == this.schemaVersion &&
          other.deviceId == this.deviceId &&
          other.actorId == this.actorId &&
          other.createdAtUtcMicros == this.createdAtUtcMicros &&
          other.sequence == this.sequence &&
          other.payloadJson == this.payloadJson &&
          other.integritySha256 == this.integritySha256 &&
          other.causationId == this.causationId &&
          other.correlationId == this.correlationId);
}

class SyncEventsCompanion extends UpdateCompanion<SyncEventData> {
  final Value<String> eventId;
  final Value<String> shopId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> eventType;
  final Value<int> schemaVersion;
  final Value<String> deviceId;
  final Value<String?> actorId;
  final Value<int> createdAtUtcMicros;
  final Value<int> sequence;
  final Value<String> payloadJson;
  final Value<String> integritySha256;
  final Value<String?> causationId;
  final Value<String?> correlationId;
  final Value<int> rowid;
  const SyncEventsCompanion({
    this.eventId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.actorId = const Value.absent(),
    this.createdAtUtcMicros = const Value.absent(),
    this.sequence = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.integritySha256 = const Value.absent(),
    this.causationId = const Value.absent(),
    this.correlationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEventsCompanion.insert({
    required String eventId,
    required String shopId,
    required String entityType,
    required String entityId,
    required String eventType,
    required int schemaVersion,
    required String deviceId,
    this.actorId = const Value.absent(),
    required int createdAtUtcMicros,
    required int sequence,
    required String payloadJson,
    required String integritySha256,
    this.causationId = const Value.absent(),
    this.correlationId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       shopId = Value(shopId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       eventType = Value(eventType),
       schemaVersion = Value(schemaVersion),
       deviceId = Value(deviceId),
       createdAtUtcMicros = Value(createdAtUtcMicros),
       sequence = Value(sequence),
       payloadJson = Value(payloadJson),
       integritySha256 = Value(integritySha256);
  static Insertable<SyncEventData> custom({
    Expression<String>? eventId,
    Expression<String>? shopId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? eventType,
    Expression<int>? schemaVersion,
    Expression<String>? deviceId,
    Expression<String>? actorId,
    Expression<int>? createdAtUtcMicros,
    Expression<int>? sequence,
    Expression<String>? payloadJson,
    Expression<String>? integritySha256,
    Expression<String>? causationId,
    Expression<String>? correlationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (shopId != null) 'shop_id': shopId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (eventType != null) 'event_type': eventType,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (deviceId != null) 'device_id': deviceId,
      if (actorId != null) 'actor_id': actorId,
      if (createdAtUtcMicros != null)
        'created_at_utc_micros': createdAtUtcMicros,
      if (sequence != null) 'sequence': sequence,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (integritySha256 != null) 'integrity_sha256': integritySha256,
      if (causationId != null) 'causation_id': causationId,
      if (correlationId != null) 'correlation_id': correlationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEventsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? shopId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? eventType,
    Value<int>? schemaVersion,
    Value<String>? deviceId,
    Value<String?>? actorId,
    Value<int>? createdAtUtcMicros,
    Value<int>? sequence,
    Value<String>? payloadJson,
    Value<String>? integritySha256,
    Value<String?>? causationId,
    Value<String?>? correlationId,
    Value<int>? rowid,
  }) {
    return SyncEventsCompanion(
      eventId: eventId ?? this.eventId,
      shopId: shopId ?? this.shopId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      eventType: eventType ?? this.eventType,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      deviceId: deviceId ?? this.deviceId,
      actorId: actorId ?? this.actorId,
      createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
      sequence: sequence ?? this.sequence,
      payloadJson: payloadJson ?? this.payloadJson,
      integritySha256: integritySha256 ?? this.integritySha256,
      causationId: causationId ?? this.causationId,
      correlationId: correlationId ?? this.correlationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (actorId.present) {
      map['actor_id'] = Variable<String>(actorId.value);
    }
    if (createdAtUtcMicros.present) {
      map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (integritySha256.present) {
      map['integrity_sha256'] = Variable<String>(integritySha256.value);
    }
    if (causationId.present) {
      map['causation_id'] = Variable<String>(causationId.value);
    }
    if (correlationId.present) {
      map['correlation_id'] = Variable<String>(correlationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('eventType: $eventType, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('deviceId: $deviceId, ')
          ..write('actorId: $actorId, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('sequence: $sequence, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('integritySha256: $integritySha256, ')
          ..write('causationId: $causationId, ')
          ..write('correlationId: $correlationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEventOutboxTable extends SyncEventOutbox
    with TableInfo<$SyncEventOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEventOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sync_events (event_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptAtUtcMicrosMeta =
      const VerificationMeta('lastAttemptAtUtcMicros');
  @override
  late final GeneratedColumn<int> lastAttemptAtUtcMicros = GeneratedColumn<int>(
    'last_attempt_at_utc_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acknowledgedAtUtcMicrosMeta =
      const VerificationMeta('acknowledgedAtUtcMicros');
  @override
  late final GeneratedColumn<int> acknowledgedAtUtcMicros =
      GeneratedColumn<int>(
        'acknowledged_at_utc_micros',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    status,
    attemptCount,
    lastAttemptAtUtcMicros,
    lastErrorCode,
    acknowledgedAtUtcMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_event_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at_utc_micros')) {
      context.handle(
        _lastAttemptAtUtcMicrosMeta,
        lastAttemptAtUtcMicros.isAcceptableOrUnknown(
          data['last_attempt_at_utc_micros']!,
          _lastAttemptAtUtcMicrosMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('acknowledged_at_utc_micros')) {
      context.handle(
        _acknowledgedAtUtcMicrosMeta,
        acknowledgedAtUtcMicros.isAcceptableOrUnknown(
          data['acknowledged_at_utc_micros']!,
          _acknowledgedAtUtcMicrosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      lastAttemptAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_attempt_at_utc_micros'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      acknowledgedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}acknowledged_at_utc_micros'],
      ),
    );
  }

  @override
  $SyncEventOutboxTable createAlias(String alias) {
    return $SyncEventOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final String eventId;
  final String status;
  final int attemptCount;
  final int? lastAttemptAtUtcMicros;
  final String? lastErrorCode;
  final int? acknowledgedAtUtcMicros;
  const SyncOutboxData({
    required this.eventId,
    required this.status,
    required this.attemptCount,
    this.lastAttemptAtUtcMicros,
    this.lastErrorCode,
    this.acknowledgedAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['status'] = Variable<String>(status);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || lastAttemptAtUtcMicros != null) {
      map['last_attempt_at_utc_micros'] = Variable<int>(lastAttemptAtUtcMicros);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || acknowledgedAtUtcMicros != null) {
      map['acknowledged_at_utc_micros'] = Variable<int>(
        acknowledgedAtUtcMicros,
      );
    }
    return map;
  }

  SyncEventOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncEventOutboxCompanion(
      eventId: Value(eventId),
      status: Value(status),
      attemptCount: Value(attemptCount),
      lastAttemptAtUtcMicros: lastAttemptAtUtcMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAtUtcMicros),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      acknowledgedAtUtcMicros: acknowledgedAtUtcMicros == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedAtUtcMicros),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      eventId: serializer.fromJson<String>(json['eventId']),
      status: serializer.fromJson<String>(json['status']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      lastAttemptAtUtcMicros: serializer.fromJson<int?>(
        json['lastAttemptAtUtcMicros'],
      ),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      acknowledgedAtUtcMicros: serializer.fromJson<int?>(
        json['acknowledgedAtUtcMicros'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'status': serializer.toJson<String>(status),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'lastAttemptAtUtcMicros': serializer.toJson<int?>(lastAttemptAtUtcMicros),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'acknowledgedAtUtcMicros': serializer.toJson<int?>(
        acknowledgedAtUtcMicros,
      ),
    };
  }

  SyncOutboxData copyWith({
    String? eventId,
    String? status,
    int? attemptCount,
    Value<int?> lastAttemptAtUtcMicros = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    Value<int?> acknowledgedAtUtcMicros = const Value.absent(),
  }) => SyncOutboxData(
    eventId: eventId ?? this.eventId,
    status: status ?? this.status,
    attemptCount: attemptCount ?? this.attemptCount,
    lastAttemptAtUtcMicros: lastAttemptAtUtcMicros.present
        ? lastAttemptAtUtcMicros.value
        : this.lastAttemptAtUtcMicros,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    acknowledgedAtUtcMicros: acknowledgedAtUtcMicros.present
        ? acknowledgedAtUtcMicros.value
        : this.acknowledgedAtUtcMicros,
  );
  SyncOutboxData copyWithCompanion(SyncEventOutboxCompanion data) {
    return SyncOutboxData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      status: data.status.present ? data.status.value : this.status,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      lastAttemptAtUtcMicros: data.lastAttemptAtUtcMicros.present
          ? data.lastAttemptAtUtcMicros.value
          : this.lastAttemptAtUtcMicros,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      acknowledgedAtUtcMicros: data.acknowledgedAtUtcMicros.present
          ? data.acknowledgedAtUtcMicros.value
          : this.acknowledgedAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('eventId: $eventId, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAtUtcMicros: $lastAttemptAtUtcMicros, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('acknowledgedAtUtcMicros: $acknowledgedAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    status,
    attemptCount,
    lastAttemptAtUtcMicros,
    lastErrorCode,
    acknowledgedAtUtcMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.eventId == this.eventId &&
          other.status == this.status &&
          other.attemptCount == this.attemptCount &&
          other.lastAttemptAtUtcMicros == this.lastAttemptAtUtcMicros &&
          other.lastErrorCode == this.lastErrorCode &&
          other.acknowledgedAtUtcMicros == this.acknowledgedAtUtcMicros);
}

class SyncEventOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> eventId;
  final Value<String> status;
  final Value<int> attemptCount;
  final Value<int?> lastAttemptAtUtcMicros;
  final Value<String?> lastErrorCode;
  final Value<int?> acknowledgedAtUtcMicros;
  final Value<int> rowid;
  const SyncEventOutboxCompanion({
    this.eventId = const Value.absent(),
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.lastAttemptAtUtcMicros = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.acknowledgedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEventOutboxCompanion.insert({
    required String eventId,
    this.status = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.lastAttemptAtUtcMicros = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.acknowledgedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? eventId,
    Expression<String>? status,
    Expression<int>? attemptCount,
    Expression<int>? lastAttemptAtUtcMicros,
    Expression<String>? lastErrorCode,
    Expression<int>? acknowledgedAtUtcMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (status != null) 'status': status,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (lastAttemptAtUtcMicros != null)
        'last_attempt_at_utc_micros': lastAttemptAtUtcMicros,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (acknowledgedAtUtcMicros != null)
        'acknowledged_at_utc_micros': acknowledgedAtUtcMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEventOutboxCompanion copyWith({
    Value<String>? eventId,
    Value<String>? status,
    Value<int>? attemptCount,
    Value<int?>? lastAttemptAtUtcMicros,
    Value<String?>? lastErrorCode,
    Value<int?>? acknowledgedAtUtcMicros,
    Value<int>? rowid,
  }) {
    return SyncEventOutboxCompanion(
      eventId: eventId ?? this.eventId,
      status: status ?? this.status,
      attemptCount: attemptCount ?? this.attemptCount,
      lastAttemptAtUtcMicros:
          lastAttemptAtUtcMicros ?? this.lastAttemptAtUtcMicros,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      acknowledgedAtUtcMicros:
          acknowledgedAtUtcMicros ?? this.acknowledgedAtUtcMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (lastAttemptAtUtcMicros.present) {
      map['last_attempt_at_utc_micros'] = Variable<int>(
        lastAttemptAtUtcMicros.value,
      );
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (acknowledgedAtUtcMicros.present) {
      map['acknowledged_at_utc_micros'] = Variable<int>(
        acknowledgedAtUtcMicros.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEventOutboxCompanion(')
          ..write('eventId: $eventId, ')
          ..write('status: $status, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAtUtcMicros: $lastAttemptAtUtcMicros, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('acknowledgedAtUtcMicros: $acknowledgedAtUtcMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProcessedEventsTable extends ProcessedEvents
    with TableInfo<$ProcessedEventsTable, ProcessedEventData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProcessedEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sync_events (event_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('applied'),
  );
  static const VerificationMeta _processedAtUtcMicrosMeta =
      const VerificationMeta('processedAtUtcMicros');
  @override
  late final GeneratedColumn<int> processedAtUtcMicros = GeneratedColumn<int>(
    'processed_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    shopId,
    outcome,
    processedAtUtcMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'processed_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProcessedEventData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('processed_at_utc_micros')) {
      context.handle(
        _processedAtUtcMicrosMeta,
        processedAtUtcMicros.isAcceptableOrUnknown(
          data['processed_at_utc_micros']!,
          _processedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_processedAtUtcMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  ProcessedEventData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProcessedEventData(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      processedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}processed_at_utc_micros'],
      )!,
    );
  }

  @override
  $ProcessedEventsTable createAlias(String alias) {
    return $ProcessedEventsTable(attachedDatabase, alias);
  }
}

class ProcessedEventData extends DataClass
    implements Insertable<ProcessedEventData> {
  final String eventId;
  final String shopId;
  final String outcome;
  final int processedAtUtcMicros;
  const ProcessedEventData({
    required this.eventId,
    required this.shopId,
    required this.outcome,
    required this.processedAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['shop_id'] = Variable<String>(shopId);
    map['outcome'] = Variable<String>(outcome);
    map['processed_at_utc_micros'] = Variable<int>(processedAtUtcMicros);
    return map;
  }

  ProcessedEventsCompanion toCompanion(bool nullToAbsent) {
    return ProcessedEventsCompanion(
      eventId: Value(eventId),
      shopId: Value(shopId),
      outcome: Value(outcome),
      processedAtUtcMicros: Value(processedAtUtcMicros),
    );
  }

  factory ProcessedEventData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProcessedEventData(
      eventId: serializer.fromJson<String>(json['eventId']),
      shopId: serializer.fromJson<String>(json['shopId']),
      outcome: serializer.fromJson<String>(json['outcome']),
      processedAtUtcMicros: serializer.fromJson<int>(
        json['processedAtUtcMicros'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'shopId': serializer.toJson<String>(shopId),
      'outcome': serializer.toJson<String>(outcome),
      'processedAtUtcMicros': serializer.toJson<int>(processedAtUtcMicros),
    };
  }

  ProcessedEventData copyWith({
    String? eventId,
    String? shopId,
    String? outcome,
    int? processedAtUtcMicros,
  }) => ProcessedEventData(
    eventId: eventId ?? this.eventId,
    shopId: shopId ?? this.shopId,
    outcome: outcome ?? this.outcome,
    processedAtUtcMicros: processedAtUtcMicros ?? this.processedAtUtcMicros,
  );
  ProcessedEventData copyWithCompanion(ProcessedEventsCompanion data) {
    return ProcessedEventData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      processedAtUtcMicros: data.processedAtUtcMicros.present
          ? data.processedAtUtcMicros.value
          : this.processedAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedEventData(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('outcome: $outcome, ')
          ..write('processedAtUtcMicros: $processedAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(eventId, shopId, outcome, processedAtUtcMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProcessedEventData &&
          other.eventId == this.eventId &&
          other.shopId == this.shopId &&
          other.outcome == this.outcome &&
          other.processedAtUtcMicros == this.processedAtUtcMicros);
}

class ProcessedEventsCompanion extends UpdateCompanion<ProcessedEventData> {
  final Value<String> eventId;
  final Value<String> shopId;
  final Value<String> outcome;
  final Value<int> processedAtUtcMicros;
  final Value<int> rowid;
  const ProcessedEventsCompanion({
    this.eventId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.processedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProcessedEventsCompanion.insert({
    required String eventId,
    required String shopId,
    this.outcome = const Value.absent(),
    required int processedAtUtcMicros,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       shopId = Value(shopId),
       processedAtUtcMicros = Value(processedAtUtcMicros);
  static Insertable<ProcessedEventData> custom({
    Expression<String>? eventId,
    Expression<String>? shopId,
    Expression<String>? outcome,
    Expression<int>? processedAtUtcMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (shopId != null) 'shop_id': shopId,
      if (outcome != null) 'outcome': outcome,
      if (processedAtUtcMicros != null)
        'processed_at_utc_micros': processedAtUtcMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProcessedEventsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? shopId,
    Value<String>? outcome,
    Value<int>? processedAtUtcMicros,
    Value<int>? rowid,
  }) {
    return ProcessedEventsCompanion(
      eventId: eventId ?? this.eventId,
      shopId: shopId ?? this.shopId,
      outcome: outcome ?? this.outcome,
      processedAtUtcMicros: processedAtUtcMicros ?? this.processedAtUtcMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (processedAtUtcMicros.present) {
      map['processed_at_utc_micros'] = Variable<int>(
        processedAtUtcMicros.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProcessedEventsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('shopId: $shopId, ')
          ..write('outcome: $outcome, ')
          ..write('processedAtUtcMicros: $processedAtUtcMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventAttachmentsTable extends EventAttachments
    with TableInfo<$EventAttachmentsTable, EventAttachmentData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventAttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sync_events (event_id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _attachmentIdMeta = const VerificationMeta(
    'attachmentId',
  );
  @override
  late final GeneratedColumn<String> attachmentId = GeneratedColumn<String>(
    'attachment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteLengthMeta = const VerificationMeta(
    'byteLength',
  );
  @override
  late final GeneratedColumn<int> byteLength = GeneratedColumn<int>(
    'byte_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    attachmentId,
    contentType,
    sha256,
    byteLength,
    localPath,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventAttachmentData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('attachment_id')) {
      context.handle(
        _attachmentIdMeta,
        attachmentId.isAcceptableOrUnknown(
          data['attachment_id']!,
          _attachmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentIdMeta);
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentTypeMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('byte_length')) {
      context.handle(
        _byteLengthMeta,
        byteLength.isAcceptableOrUnknown(data['byte_length']!, _byteLengthMeta),
      );
    } else if (isInserting) {
      context.missing(_byteLengthMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, attachmentId};
  @override
  EventAttachmentData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventAttachmentData(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      attachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_id'],
      )!,
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      byteLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_length'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
    );
  }

  @override
  $EventAttachmentsTable createAlias(String alias) {
    return $EventAttachmentsTable(attachedDatabase, alias);
  }
}

class EventAttachmentData extends DataClass
    implements Insertable<EventAttachmentData> {
  final String eventId;
  final String attachmentId;
  final String contentType;
  final String sha256;
  final int byteLength;
  final String localPath;
  const EventAttachmentData({
    required this.eventId,
    required this.attachmentId,
    required this.contentType,
    required this.sha256,
    required this.byteLength,
    required this.localPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['attachment_id'] = Variable<String>(attachmentId);
    map['content_type'] = Variable<String>(contentType);
    map['sha256'] = Variable<String>(sha256);
    map['byte_length'] = Variable<int>(byteLength);
    map['local_path'] = Variable<String>(localPath);
    return map;
  }

  EventAttachmentsCompanion toCompanion(bool nullToAbsent) {
    return EventAttachmentsCompanion(
      eventId: Value(eventId),
      attachmentId: Value(attachmentId),
      contentType: Value(contentType),
      sha256: Value(sha256),
      byteLength: Value(byteLength),
      localPath: Value(localPath),
    );
  }

  factory EventAttachmentData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventAttachmentData(
      eventId: serializer.fromJson<String>(json['eventId']),
      attachmentId: serializer.fromJson<String>(json['attachmentId']),
      contentType: serializer.fromJson<String>(json['contentType']),
      sha256: serializer.fromJson<String>(json['sha256']),
      byteLength: serializer.fromJson<int>(json['byteLength']),
      localPath: serializer.fromJson<String>(json['localPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'attachmentId': serializer.toJson<String>(attachmentId),
      'contentType': serializer.toJson<String>(contentType),
      'sha256': serializer.toJson<String>(sha256),
      'byteLength': serializer.toJson<int>(byteLength),
      'localPath': serializer.toJson<String>(localPath),
    };
  }

  EventAttachmentData copyWith({
    String? eventId,
    String? attachmentId,
    String? contentType,
    String? sha256,
    int? byteLength,
    String? localPath,
  }) => EventAttachmentData(
    eventId: eventId ?? this.eventId,
    attachmentId: attachmentId ?? this.attachmentId,
    contentType: contentType ?? this.contentType,
    sha256: sha256 ?? this.sha256,
    byteLength: byteLength ?? this.byteLength,
    localPath: localPath ?? this.localPath,
  );
  EventAttachmentData copyWithCompanion(EventAttachmentsCompanion data) {
    return EventAttachmentData(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      attachmentId: data.attachmentId.present
          ? data.attachmentId.value
          : this.attachmentId,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      byteLength: data.byteLength.present
          ? data.byteLength.value
          : this.byteLength,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventAttachmentData(')
          ..write('eventId: $eventId, ')
          ..write('attachmentId: $attachmentId, ')
          ..write('contentType: $contentType, ')
          ..write('sha256: $sha256, ')
          ..write('byteLength: $byteLength, ')
          ..write('localPath: $localPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    attachmentId,
    contentType,
    sha256,
    byteLength,
    localPath,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventAttachmentData &&
          other.eventId == this.eventId &&
          other.attachmentId == this.attachmentId &&
          other.contentType == this.contentType &&
          other.sha256 == this.sha256 &&
          other.byteLength == this.byteLength &&
          other.localPath == this.localPath);
}

class EventAttachmentsCompanion extends UpdateCompanion<EventAttachmentData> {
  final Value<String> eventId;
  final Value<String> attachmentId;
  final Value<String> contentType;
  final Value<String> sha256;
  final Value<int> byteLength;
  final Value<String> localPath;
  final Value<int> rowid;
  const EventAttachmentsCompanion({
    this.eventId = const Value.absent(),
    this.attachmentId = const Value.absent(),
    this.contentType = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.byteLength = const Value.absent(),
    this.localPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventAttachmentsCompanion.insert({
    required String eventId,
    required String attachmentId,
    required String contentType,
    required String sha256,
    required int byteLength,
    required String localPath,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       attachmentId = Value(attachmentId),
       contentType = Value(contentType),
       sha256 = Value(sha256),
       byteLength = Value(byteLength),
       localPath = Value(localPath);
  static Insertable<EventAttachmentData> custom({
    Expression<String>? eventId,
    Expression<String>? attachmentId,
    Expression<String>? contentType,
    Expression<String>? sha256,
    Expression<int>? byteLength,
    Expression<String>? localPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (contentType != null) 'content_type': contentType,
      if (sha256 != null) 'sha256': sha256,
      if (byteLength != null) 'byte_length': byteLength,
      if (localPath != null) 'local_path': localPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventAttachmentsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? attachmentId,
    Value<String>? contentType,
    Value<String>? sha256,
    Value<int>? byteLength,
    Value<String>? localPath,
    Value<int>? rowid,
  }) {
    return EventAttachmentsCompanion(
      eventId: eventId ?? this.eventId,
      attachmentId: attachmentId ?? this.attachmentId,
      contentType: contentType ?? this.contentType,
      sha256: sha256 ?? this.sha256,
      byteLength: byteLength ?? this.byteLength,
      localPath: localPath ?? this.localPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (attachmentId.present) {
      map['attachment_id'] = Variable<String>(attachmentId.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (byteLength.present) {
      map['byte_length'] = Variable<int>(byteLength.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventAttachmentsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('attachmentId: $attachmentId, ')
          ..write('contentType: $contentType, ')
          ..write('sha256: $sha256, ')
          ..write('byteLength: $byteLength, ')
          ..write('localPath: $localPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopEventBaselinesTable extends ShopEventBaselines
    with TableInfo<$ShopEventBaselinesTable, ShopEventBaselineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopEventBaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _baselineIdMeta = const VerificationMeta(
    'baselineId',
  );
  @override
  late final GeneratedColumn<String> baselineId = GeneratedColumn<String>(
    'baseline_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMicrosMeta =
      const VerificationMeta('createdAtUtcMicros');
  @override
  late final GeneratedColumn<int> createdAtUtcMicros = GeneratedColumn<int>(
    'created_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotSha256Meta = const VerificationMeta(
    'snapshotSha256',
  );
  @override
  late final GeneratedColumn<String> snapshotSha256 = GeneratedColumn<String>(
    'snapshot_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerCountMeta = const VerificationMeta(
    'customerCount',
  );
  @override
  late final GeneratedColumn<int> customerCount = GeneratedColumn<int>(
    'customer_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryCountMeta = const VerificationMeta(
    'entryCount',
  );
  @override
  late final GeneratedColumn<int> entryCount = GeneratedColumn<int>(
    'entry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceSequenceVectorJsonMeta =
      const VerificationMeta('deviceSequenceVectorJson');
  @override
  late final GeneratedColumn<String> deviceSequenceVectorJson =
      GeneratedColumn<String>(
        'device_sequence_vector_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    baselineId,
    source,
    schemaVersion,
    createdAtUtcMicros,
    snapshotSha256,
    customerCount,
    entryCount,
    deviceSequenceVectorJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_event_baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShopEventBaselineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('baseline_id')) {
      context.handle(
        _baselineIdMeta,
        baselineId.isAcceptableOrUnknown(data['baseline_id']!, _baselineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_baselineIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('created_at_utc_micros')) {
      context.handle(
        _createdAtUtcMicrosMeta,
        createdAtUtcMicros.isAcceptableOrUnknown(
          data['created_at_utc_micros']!,
          _createdAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMicrosMeta);
    }
    if (data.containsKey('snapshot_sha256')) {
      context.handle(
        _snapshotSha256Meta,
        snapshotSha256.isAcceptableOrUnknown(
          data['snapshot_sha256']!,
          _snapshotSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotSha256Meta);
    }
    if (data.containsKey('customer_count')) {
      context.handle(
        _customerCountMeta,
        customerCount.isAcceptableOrUnknown(
          data['customer_count']!,
          _customerCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerCountMeta);
    }
    if (data.containsKey('entry_count')) {
      context.handle(
        _entryCountMeta,
        entryCount.isAcceptableOrUnknown(data['entry_count']!, _entryCountMeta),
      );
    } else if (isInserting) {
      context.missing(_entryCountMeta);
    }
    if (data.containsKey('device_sequence_vector_json')) {
      context.handle(
        _deviceSequenceVectorJsonMeta,
        deviceSequenceVectorJson.isAcceptableOrUnknown(
          data['device_sequence_vector_json']!,
          _deviceSequenceVectorJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deviceSequenceVectorJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId};
  @override
  ShopEventBaselineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopEventBaselineData(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      baselineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      createdAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_micros'],
      )!,
      snapshotSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_sha256'],
      )!,
      customerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_count'],
      )!,
      entryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_count'],
      )!,
      deviceSequenceVectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_sequence_vector_json'],
      )!,
    );
  }

  @override
  $ShopEventBaselinesTable createAlias(String alias) {
    return $ShopEventBaselinesTable(attachedDatabase, alias);
  }
}

class ShopEventBaselineData extends DataClass
    implements Insertable<ShopEventBaselineData> {
  final String shopId;
  final String baselineId;
  final String source;
  final int schemaVersion;
  final int createdAtUtcMicros;
  final String snapshotSha256;
  final int customerCount;
  final int entryCount;
  final String deviceSequenceVectorJson;
  const ShopEventBaselineData({
    required this.shopId,
    required this.baselineId,
    required this.source,
    required this.schemaVersion,
    required this.createdAtUtcMicros,
    required this.snapshotSha256,
    required this.customerCount,
    required this.entryCount,
    required this.deviceSequenceVectorJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['baseline_id'] = Variable<String>(baselineId);
    map['source'] = Variable<String>(source);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros);
    map['snapshot_sha256'] = Variable<String>(snapshotSha256);
    map['customer_count'] = Variable<int>(customerCount);
    map['entry_count'] = Variable<int>(entryCount);
    map['device_sequence_vector_json'] = Variable<String>(
      deviceSequenceVectorJson,
    );
    return map;
  }

  ShopEventBaselinesCompanion toCompanion(bool nullToAbsent) {
    return ShopEventBaselinesCompanion(
      shopId: Value(shopId),
      baselineId: Value(baselineId),
      source: Value(source),
      schemaVersion: Value(schemaVersion),
      createdAtUtcMicros: Value(createdAtUtcMicros),
      snapshotSha256: Value(snapshotSha256),
      customerCount: Value(customerCount),
      entryCount: Value(entryCount),
      deviceSequenceVectorJson: Value(deviceSequenceVectorJson),
    );
  }

  factory ShopEventBaselineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopEventBaselineData(
      shopId: serializer.fromJson<String>(json['shopId']),
      baselineId: serializer.fromJson<String>(json['baselineId']),
      source: serializer.fromJson<String>(json['source']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      createdAtUtcMicros: serializer.fromJson<int>(json['createdAtUtcMicros']),
      snapshotSha256: serializer.fromJson<String>(json['snapshotSha256']),
      customerCount: serializer.fromJson<int>(json['customerCount']),
      entryCount: serializer.fromJson<int>(json['entryCount']),
      deviceSequenceVectorJson: serializer.fromJson<String>(
        json['deviceSequenceVectorJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'baselineId': serializer.toJson<String>(baselineId),
      'source': serializer.toJson<String>(source),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'createdAtUtcMicros': serializer.toJson<int>(createdAtUtcMicros),
      'snapshotSha256': serializer.toJson<String>(snapshotSha256),
      'customerCount': serializer.toJson<int>(customerCount),
      'entryCount': serializer.toJson<int>(entryCount),
      'deviceSequenceVectorJson': serializer.toJson<String>(
        deviceSequenceVectorJson,
      ),
    };
  }

  ShopEventBaselineData copyWith({
    String? shopId,
    String? baselineId,
    String? source,
    int? schemaVersion,
    int? createdAtUtcMicros,
    String? snapshotSha256,
    int? customerCount,
    int? entryCount,
    String? deviceSequenceVectorJson,
  }) => ShopEventBaselineData(
    shopId: shopId ?? this.shopId,
    baselineId: baselineId ?? this.baselineId,
    source: source ?? this.source,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
    snapshotSha256: snapshotSha256 ?? this.snapshotSha256,
    customerCount: customerCount ?? this.customerCount,
    entryCount: entryCount ?? this.entryCount,
    deviceSequenceVectorJson:
        deviceSequenceVectorJson ?? this.deviceSequenceVectorJson,
  );
  ShopEventBaselineData copyWithCompanion(ShopEventBaselinesCompanion data) {
    return ShopEventBaselineData(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      baselineId: data.baselineId.present
          ? data.baselineId.value
          : this.baselineId,
      source: data.source.present ? data.source.value : this.source,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      createdAtUtcMicros: data.createdAtUtcMicros.present
          ? data.createdAtUtcMicros.value
          : this.createdAtUtcMicros,
      snapshotSha256: data.snapshotSha256.present
          ? data.snapshotSha256.value
          : this.snapshotSha256,
      customerCount: data.customerCount.present
          ? data.customerCount.value
          : this.customerCount,
      entryCount: data.entryCount.present
          ? data.entryCount.value
          : this.entryCount,
      deviceSequenceVectorJson: data.deviceSequenceVectorJson.present
          ? data.deviceSequenceVectorJson.value
          : this.deviceSequenceVectorJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopEventBaselineData(')
          ..write('shopId: $shopId, ')
          ..write('baselineId: $baselineId, ')
          ..write('source: $source, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('snapshotSha256: $snapshotSha256, ')
          ..write('customerCount: $customerCount, ')
          ..write('entryCount: $entryCount, ')
          ..write('deviceSequenceVectorJson: $deviceSequenceVectorJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shopId,
    baselineId,
    source,
    schemaVersion,
    createdAtUtcMicros,
    snapshotSha256,
    customerCount,
    entryCount,
    deviceSequenceVectorJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopEventBaselineData &&
          other.shopId == this.shopId &&
          other.baselineId == this.baselineId &&
          other.source == this.source &&
          other.schemaVersion == this.schemaVersion &&
          other.createdAtUtcMicros == this.createdAtUtcMicros &&
          other.snapshotSha256 == this.snapshotSha256 &&
          other.customerCount == this.customerCount &&
          other.entryCount == this.entryCount &&
          other.deviceSequenceVectorJson == this.deviceSequenceVectorJson);
}

class ShopEventBaselinesCompanion
    extends UpdateCompanion<ShopEventBaselineData> {
  final Value<String> shopId;
  final Value<String> baselineId;
  final Value<String> source;
  final Value<int> schemaVersion;
  final Value<int> createdAtUtcMicros;
  final Value<String> snapshotSha256;
  final Value<int> customerCount;
  final Value<int> entryCount;
  final Value<String> deviceSequenceVectorJson;
  final Value<int> rowid;
  const ShopEventBaselinesCompanion({
    this.shopId = const Value.absent(),
    this.baselineId = const Value.absent(),
    this.source = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.createdAtUtcMicros = const Value.absent(),
    this.snapshotSha256 = const Value.absent(),
    this.customerCount = const Value.absent(),
    this.entryCount = const Value.absent(),
    this.deviceSequenceVectorJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopEventBaselinesCompanion.insert({
    required String shopId,
    required String baselineId,
    required String source,
    required int schemaVersion,
    required int createdAtUtcMicros,
    required String snapshotSha256,
    required int customerCount,
    required int entryCount,
    required String deviceSequenceVectorJson,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       baselineId = Value(baselineId),
       source = Value(source),
       schemaVersion = Value(schemaVersion),
       createdAtUtcMicros = Value(createdAtUtcMicros),
       snapshotSha256 = Value(snapshotSha256),
       customerCount = Value(customerCount),
       entryCount = Value(entryCount),
       deviceSequenceVectorJson = Value(deviceSequenceVectorJson);
  static Insertable<ShopEventBaselineData> custom({
    Expression<String>? shopId,
    Expression<String>? baselineId,
    Expression<String>? source,
    Expression<int>? schemaVersion,
    Expression<int>? createdAtUtcMicros,
    Expression<String>? snapshotSha256,
    Expression<int>? customerCount,
    Expression<int>? entryCount,
    Expression<String>? deviceSequenceVectorJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (baselineId != null) 'baseline_id': baselineId,
      if (source != null) 'source': source,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (createdAtUtcMicros != null)
        'created_at_utc_micros': createdAtUtcMicros,
      if (snapshotSha256 != null) 'snapshot_sha256': snapshotSha256,
      if (customerCount != null) 'customer_count': customerCount,
      if (entryCount != null) 'entry_count': entryCount,
      if (deviceSequenceVectorJson != null)
        'device_sequence_vector_json': deviceSequenceVectorJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopEventBaselinesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? baselineId,
    Value<String>? source,
    Value<int>? schemaVersion,
    Value<int>? createdAtUtcMicros,
    Value<String>? snapshotSha256,
    Value<int>? customerCount,
    Value<int>? entryCount,
    Value<String>? deviceSequenceVectorJson,
    Value<int>? rowid,
  }) {
    return ShopEventBaselinesCompanion(
      shopId: shopId ?? this.shopId,
      baselineId: baselineId ?? this.baselineId,
      source: source ?? this.source,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      createdAtUtcMicros: createdAtUtcMicros ?? this.createdAtUtcMicros,
      snapshotSha256: snapshotSha256 ?? this.snapshotSha256,
      customerCount: customerCount ?? this.customerCount,
      entryCount: entryCount ?? this.entryCount,
      deviceSequenceVectorJson:
          deviceSequenceVectorJson ?? this.deviceSequenceVectorJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (baselineId.present) {
      map['baseline_id'] = Variable<String>(baselineId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (createdAtUtcMicros.present) {
      map['created_at_utc_micros'] = Variable<int>(createdAtUtcMicros.value);
    }
    if (snapshotSha256.present) {
      map['snapshot_sha256'] = Variable<String>(snapshotSha256.value);
    }
    if (customerCount.present) {
      map['customer_count'] = Variable<int>(customerCount.value);
    }
    if (entryCount.present) {
      map['entry_count'] = Variable<int>(entryCount.value);
    }
    if (deviceSequenceVectorJson.present) {
      map['device_sequence_vector_json'] = Variable<String>(
        deviceSequenceVectorJson.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopEventBaselinesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('baselineId: $baselineId, ')
          ..write('source: $source, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAtUtcMicros: $createdAtUtcMicros, ')
          ..write('snapshotSha256: $snapshotSha256, ')
          ..write('customerCount: $customerCount, ')
          ..write('entryCount: $entryCount, ')
          ..write('deviceSequenceVectorJson: $deviceSequenceVectorJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopSyncSnapshotStatesTable extends ShopSyncSnapshotStates
    with TableInfo<$ShopSyncSnapshotStatesTable, ShopSyncSnapshotState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopSyncSnapshotStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _snapshotIdMeta = const VerificationMeta(
    'snapshotId',
  );
  @override
  late final GeneratedColumn<String> snapshotId = GeneratedColumn<String>(
    'snapshot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedAtUtcMicrosMeta =
      const VerificationMeta('appliedAtUtcMicros');
  @override
  late final GeneratedColumn<int> appliedAtUtcMicros = GeneratedColumn<int>(
    'applied_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    snapshotId,
    generation,
    appliedAtUtcMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_sync_snapshot_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShopSyncSnapshotState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('snapshot_id')) {
      context.handle(
        _snapshotIdMeta,
        snapshotId.isAcceptableOrUnknown(data['snapshot_id']!, _snapshotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotIdMeta);
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    } else if (isInserting) {
      context.missing(_generationMeta);
    }
    if (data.containsKey('applied_at_utc_micros')) {
      context.handle(
        _appliedAtUtcMicrosMeta,
        appliedAtUtcMicros.isAcceptableOrUnknown(
          data['applied_at_utc_micros']!,
          _appliedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_appliedAtUtcMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId};
  @override
  ShopSyncSnapshotState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopSyncSnapshotState(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      snapshotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_id'],
      )!,
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      appliedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}applied_at_utc_micros'],
      )!,
    );
  }

  @override
  $ShopSyncSnapshotStatesTable createAlias(String alias) {
    return $ShopSyncSnapshotStatesTable(attachedDatabase, alias);
  }
}

class ShopSyncSnapshotState extends DataClass
    implements Insertable<ShopSyncSnapshotState> {
  final String shopId;
  final String snapshotId;
  final int generation;
  final int appliedAtUtcMicros;
  const ShopSyncSnapshotState({
    required this.shopId,
    required this.snapshotId,
    required this.generation,
    required this.appliedAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['snapshot_id'] = Variable<String>(snapshotId);
    map['generation'] = Variable<int>(generation);
    map['applied_at_utc_micros'] = Variable<int>(appliedAtUtcMicros);
    return map;
  }

  ShopSyncSnapshotStatesCompanion toCompanion(bool nullToAbsent) {
    return ShopSyncSnapshotStatesCompanion(
      shopId: Value(shopId),
      snapshotId: Value(snapshotId),
      generation: Value(generation),
      appliedAtUtcMicros: Value(appliedAtUtcMicros),
    );
  }

  factory ShopSyncSnapshotState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopSyncSnapshotState(
      shopId: serializer.fromJson<String>(json['shopId']),
      snapshotId: serializer.fromJson<String>(json['snapshotId']),
      generation: serializer.fromJson<int>(json['generation']),
      appliedAtUtcMicros: serializer.fromJson<int>(json['appliedAtUtcMicros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'snapshotId': serializer.toJson<String>(snapshotId),
      'generation': serializer.toJson<int>(generation),
      'appliedAtUtcMicros': serializer.toJson<int>(appliedAtUtcMicros),
    };
  }

  ShopSyncSnapshotState copyWith({
    String? shopId,
    String? snapshotId,
    int? generation,
    int? appliedAtUtcMicros,
  }) => ShopSyncSnapshotState(
    shopId: shopId ?? this.shopId,
    snapshotId: snapshotId ?? this.snapshotId,
    generation: generation ?? this.generation,
    appliedAtUtcMicros: appliedAtUtcMicros ?? this.appliedAtUtcMicros,
  );
  ShopSyncSnapshotState copyWithCompanion(
    ShopSyncSnapshotStatesCompanion data,
  ) {
    return ShopSyncSnapshotState(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      snapshotId: data.snapshotId.present
          ? data.snapshotId.value
          : this.snapshotId,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      appliedAtUtcMicros: data.appliedAtUtcMicros.present
          ? data.appliedAtUtcMicros.value
          : this.appliedAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopSyncSnapshotState(')
          ..write('shopId: $shopId, ')
          ..write('snapshotId: $snapshotId, ')
          ..write('generation: $generation, ')
          ..write('appliedAtUtcMicros: $appliedAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(shopId, snapshotId, generation, appliedAtUtcMicros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopSyncSnapshotState &&
          other.shopId == this.shopId &&
          other.snapshotId == this.snapshotId &&
          other.generation == this.generation &&
          other.appliedAtUtcMicros == this.appliedAtUtcMicros);
}

class ShopSyncSnapshotStatesCompanion
    extends UpdateCompanion<ShopSyncSnapshotState> {
  final Value<String> shopId;
  final Value<String> snapshotId;
  final Value<int> generation;
  final Value<int> appliedAtUtcMicros;
  final Value<int> rowid;
  const ShopSyncSnapshotStatesCompanion({
    this.shopId = const Value.absent(),
    this.snapshotId = const Value.absent(),
    this.generation = const Value.absent(),
    this.appliedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShopSyncSnapshotStatesCompanion.insert({
    required String shopId,
    required String snapshotId,
    required int generation,
    required int appliedAtUtcMicros,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       snapshotId = Value(snapshotId),
       generation = Value(generation),
       appliedAtUtcMicros = Value(appliedAtUtcMicros);
  static Insertable<ShopSyncSnapshotState> custom({
    Expression<String>? shopId,
    Expression<String>? snapshotId,
    Expression<int>? generation,
    Expression<int>? appliedAtUtcMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (snapshotId != null) 'snapshot_id': snapshotId,
      if (generation != null) 'generation': generation,
      if (appliedAtUtcMicros != null)
        'applied_at_utc_micros': appliedAtUtcMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShopSyncSnapshotStatesCompanion copyWith({
    Value<String>? shopId,
    Value<String>? snapshotId,
    Value<int>? generation,
    Value<int>? appliedAtUtcMicros,
    Value<int>? rowid,
  }) {
    return ShopSyncSnapshotStatesCompanion(
      shopId: shopId ?? this.shopId,
      snapshotId: snapshotId ?? this.snapshotId,
      generation: generation ?? this.generation,
      appliedAtUtcMicros: appliedAtUtcMicros ?? this.appliedAtUtcMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (snapshotId.present) {
      map['snapshot_id'] = Variable<String>(snapshotId.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (appliedAtUtcMicros.present) {
      map['applied_at_utc_micros'] = Variable<int>(appliedAtUtcMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopSyncSnapshotStatesCompanion(')
          ..write('shopId: $shopId, ')
          ..write('snapshotId: $snapshotId, ')
          ..write('generation: $generation, ')
          ..write('appliedAtUtcMicros: $appliedAtUtcMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventEntityHeadsTable extends EventEntityHeads
    with TableInfo<$EventEntityHeadsTable, EventEntityHeadData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventEntityHeadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shops (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sync_events (event_id) ON DELETE RESTRICT',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    shopId,
    entityType,
    entityId,
    deviceId,
    sequence,
    eventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_entity_heads';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventEntityHeadData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shopIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shopId, entityType, entityId};
  @override
  EventEntityHeadData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventEntityHeadData(
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
    );
  }

  @override
  $EventEntityHeadsTable createAlias(String alias) {
    return $EventEntityHeadsTable(attachedDatabase, alias);
  }
}

class EventEntityHeadData extends DataClass
    implements Insertable<EventEntityHeadData> {
  final String shopId;
  final String entityType;
  final String entityId;
  final String deviceId;
  final int sequence;
  final String eventId;
  const EventEntityHeadData({
    required this.shopId,
    required this.entityType,
    required this.entityId,
    required this.deviceId,
    required this.sequence,
    required this.eventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shop_id'] = Variable<String>(shopId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['device_id'] = Variable<String>(deviceId);
    map['sequence'] = Variable<int>(sequence);
    map['event_id'] = Variable<String>(eventId);
    return map;
  }

  EventEntityHeadsCompanion toCompanion(bool nullToAbsent) {
    return EventEntityHeadsCompanion(
      shopId: Value(shopId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      deviceId: Value(deviceId),
      sequence: Value(sequence),
      eventId: Value(eventId),
    );
  }

  factory EventEntityHeadData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventEntityHeadData(
      shopId: serializer.fromJson<String>(json['shopId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      eventId: serializer.fromJson<String>(json['eventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shopId': serializer.toJson<String>(shopId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'deviceId': serializer.toJson<String>(deviceId),
      'sequence': serializer.toJson<int>(sequence),
      'eventId': serializer.toJson<String>(eventId),
    };
  }

  EventEntityHeadData copyWith({
    String? shopId,
    String? entityType,
    String? entityId,
    String? deviceId,
    int? sequence,
    String? eventId,
  }) => EventEntityHeadData(
    shopId: shopId ?? this.shopId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    deviceId: deviceId ?? this.deviceId,
    sequence: sequence ?? this.sequence,
    eventId: eventId ?? this.eventId,
  );
  EventEntityHeadData copyWithCompanion(EventEntityHeadsCompanion data) {
    return EventEntityHeadData(
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventEntityHeadData(')
          ..write('shopId: $shopId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('deviceId: $deviceId, ')
          ..write('sequence: $sequence, ')
          ..write('eventId: $eventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(shopId, entityType, entityId, deviceId, sequence, eventId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventEntityHeadData &&
          other.shopId == this.shopId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.deviceId == this.deviceId &&
          other.sequence == this.sequence &&
          other.eventId == this.eventId);
}

class EventEntityHeadsCompanion extends UpdateCompanion<EventEntityHeadData> {
  final Value<String> shopId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> deviceId;
  final Value<int> sequence;
  final Value<String> eventId;
  final Value<int> rowid;
  const EventEntityHeadsCompanion({
    this.shopId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.eventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventEntityHeadsCompanion.insert({
    required String shopId,
    required String entityType,
    required String entityId,
    required String deviceId,
    required int sequence,
    required String eventId,
    this.rowid = const Value.absent(),
  }) : shopId = Value(shopId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       deviceId = Value(deviceId),
       sequence = Value(sequence),
       eventId = Value(eventId);
  static Insertable<EventEntityHeadData> custom({
    Expression<String>? shopId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? deviceId,
    Expression<int>? sequence,
    Expression<String>? eventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shopId != null) 'shop_id': shopId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (deviceId != null) 'device_id': deviceId,
      if (sequence != null) 'sequence': sequence,
      if (eventId != null) 'event_id': eventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventEntityHeadsCompanion copyWith({
    Value<String>? shopId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? deviceId,
    Value<int>? sequence,
    Value<String>? eventId,
    Value<int>? rowid,
  }) {
    return EventEntityHeadsCompanion(
      shopId: shopId ?? this.shopId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      deviceId: deviceId ?? this.deviceId,
      sequence: sequence ?? this.sequence,
      eventId: eventId ?? this.eventId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventEntityHeadsCompanion(')
          ..write('shopId: $shopId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('deviceId: $deviceId, ')
          ..write('sequence: $sequence, ')
          ..write('eventId: $eventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuarantinedEventsTable extends QuarantinedEvents
    with TableInfo<$QuarantinedEventsTable, QuarantinedEventData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuarantinedEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _quarantineIdMeta = const VerificationMeta(
    'quarantineId',
  );
  @override
  late final GeneratedColumn<String> quarantineId = GeneratedColumn<String>(
    'quarantine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shopIdMeta = const VerificationMeta('shopId');
  @override
  late final GeneratedColumn<String> shopId = GeneratedColumn<String>(
    'shop_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceEventIdMeta = const VerificationMeta(
    'sourceEventId',
  );
  @override
  late final GeneratedColumn<String> sourceEventId = GeneratedColumn<String>(
    'source_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonCodeMeta = const VerificationMeta(
    'reasonCode',
  );
  @override
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
    'reason_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawJsonMeta = const VerificationMeta(
    'rawJson',
  );
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
    'raw_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtUtcMicrosMeta =
      const VerificationMeta('receivedAtUtcMicros');
  @override
  late final GeneratedColumn<int> receivedAtUtcMicros = GeneratedColumn<int>(
    'received_at_utc_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    quarantineId,
    shopId,
    sourceEventId,
    reasonCode,
    rawJson,
    receivedAtUtcMicros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quarantined_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuarantinedEventData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('quarantine_id')) {
      context.handle(
        _quarantineIdMeta,
        quarantineId.isAcceptableOrUnknown(
          data['quarantine_id']!,
          _quarantineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quarantineIdMeta);
    }
    if (data.containsKey('shop_id')) {
      context.handle(
        _shopIdMeta,
        shopId.isAcceptableOrUnknown(data['shop_id']!, _shopIdMeta),
      );
    }
    if (data.containsKey('source_event_id')) {
      context.handle(
        _sourceEventIdMeta,
        sourceEventId.isAcceptableOrUnknown(
          data['source_event_id']!,
          _sourceEventIdMeta,
        ),
      );
    }
    if (data.containsKey('reason_code')) {
      context.handle(
        _reasonCodeMeta,
        reasonCode.isAcceptableOrUnknown(data['reason_code']!, _reasonCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonCodeMeta);
    }
    if (data.containsKey('raw_json')) {
      context.handle(
        _rawJsonMeta,
        rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rawJsonMeta);
    }
    if (data.containsKey('received_at_utc_micros')) {
      context.handle(
        _receivedAtUtcMicrosMeta,
        receivedAtUtcMicros.isAcceptableOrUnknown(
          data['received_at_utc_micros']!,
          _receivedAtUtcMicrosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_receivedAtUtcMicrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {quarantineId};
  @override
  QuarantinedEventData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuarantinedEventData(
      quarantineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quarantine_id'],
      )!,
      shopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_id'],
      ),
      sourceEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_event_id'],
      ),
      reasonCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason_code'],
      )!,
      rawJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_json'],
      )!,
      receivedAtUtcMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at_utc_micros'],
      )!,
    );
  }

  @override
  $QuarantinedEventsTable createAlias(String alias) {
    return $QuarantinedEventsTable(attachedDatabase, alias);
  }
}

class QuarantinedEventData extends DataClass
    implements Insertable<QuarantinedEventData> {
  final String quarantineId;
  final String? shopId;
  final String? sourceEventId;
  final String reasonCode;
  final String rawJson;
  final int receivedAtUtcMicros;
  const QuarantinedEventData({
    required this.quarantineId,
    this.shopId,
    this.sourceEventId,
    required this.reasonCode,
    required this.rawJson,
    required this.receivedAtUtcMicros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['quarantine_id'] = Variable<String>(quarantineId);
    if (!nullToAbsent || shopId != null) {
      map['shop_id'] = Variable<String>(shopId);
    }
    if (!nullToAbsent || sourceEventId != null) {
      map['source_event_id'] = Variable<String>(sourceEventId);
    }
    map['reason_code'] = Variable<String>(reasonCode);
    map['raw_json'] = Variable<String>(rawJson);
    map['received_at_utc_micros'] = Variable<int>(receivedAtUtcMicros);
    return map;
  }

  QuarantinedEventsCompanion toCompanion(bool nullToAbsent) {
    return QuarantinedEventsCompanion(
      quarantineId: Value(quarantineId),
      shopId: shopId == null && nullToAbsent
          ? const Value.absent()
          : Value(shopId),
      sourceEventId: sourceEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEventId),
      reasonCode: Value(reasonCode),
      rawJson: Value(rawJson),
      receivedAtUtcMicros: Value(receivedAtUtcMicros),
    );
  }

  factory QuarantinedEventData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuarantinedEventData(
      quarantineId: serializer.fromJson<String>(json['quarantineId']),
      shopId: serializer.fromJson<String?>(json['shopId']),
      sourceEventId: serializer.fromJson<String?>(json['sourceEventId']),
      reasonCode: serializer.fromJson<String>(json['reasonCode']),
      rawJson: serializer.fromJson<String>(json['rawJson']),
      receivedAtUtcMicros: serializer.fromJson<int>(
        json['receivedAtUtcMicros'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'quarantineId': serializer.toJson<String>(quarantineId),
      'shopId': serializer.toJson<String?>(shopId),
      'sourceEventId': serializer.toJson<String?>(sourceEventId),
      'reasonCode': serializer.toJson<String>(reasonCode),
      'rawJson': serializer.toJson<String>(rawJson),
      'receivedAtUtcMicros': serializer.toJson<int>(receivedAtUtcMicros),
    };
  }

  QuarantinedEventData copyWith({
    String? quarantineId,
    Value<String?> shopId = const Value.absent(),
    Value<String?> sourceEventId = const Value.absent(),
    String? reasonCode,
    String? rawJson,
    int? receivedAtUtcMicros,
  }) => QuarantinedEventData(
    quarantineId: quarantineId ?? this.quarantineId,
    shopId: shopId.present ? shopId.value : this.shopId,
    sourceEventId: sourceEventId.present
        ? sourceEventId.value
        : this.sourceEventId,
    reasonCode: reasonCode ?? this.reasonCode,
    rawJson: rawJson ?? this.rawJson,
    receivedAtUtcMicros: receivedAtUtcMicros ?? this.receivedAtUtcMicros,
  );
  QuarantinedEventData copyWithCompanion(QuarantinedEventsCompanion data) {
    return QuarantinedEventData(
      quarantineId: data.quarantineId.present
          ? data.quarantineId.value
          : this.quarantineId,
      shopId: data.shopId.present ? data.shopId.value : this.shopId,
      sourceEventId: data.sourceEventId.present
          ? data.sourceEventId.value
          : this.sourceEventId,
      reasonCode: data.reasonCode.present
          ? data.reasonCode.value
          : this.reasonCode,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
      receivedAtUtcMicros: data.receivedAtUtcMicros.present
          ? data.receivedAtUtcMicros.value
          : this.receivedAtUtcMicros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuarantinedEventData(')
          ..write('quarantineId: $quarantineId, ')
          ..write('shopId: $shopId, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('rawJson: $rawJson, ')
          ..write('receivedAtUtcMicros: $receivedAtUtcMicros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    quarantineId,
    shopId,
    sourceEventId,
    reasonCode,
    rawJson,
    receivedAtUtcMicros,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuarantinedEventData &&
          other.quarantineId == this.quarantineId &&
          other.shopId == this.shopId &&
          other.sourceEventId == this.sourceEventId &&
          other.reasonCode == this.reasonCode &&
          other.rawJson == this.rawJson &&
          other.receivedAtUtcMicros == this.receivedAtUtcMicros);
}

class QuarantinedEventsCompanion extends UpdateCompanion<QuarantinedEventData> {
  final Value<String> quarantineId;
  final Value<String?> shopId;
  final Value<String?> sourceEventId;
  final Value<String> reasonCode;
  final Value<String> rawJson;
  final Value<int> receivedAtUtcMicros;
  final Value<int> rowid;
  const QuarantinedEventsCompanion({
    this.quarantineId = const Value.absent(),
    this.shopId = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.rawJson = const Value.absent(),
    this.receivedAtUtcMicros = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuarantinedEventsCompanion.insert({
    required String quarantineId,
    this.shopId = const Value.absent(),
    this.sourceEventId = const Value.absent(),
    required String reasonCode,
    required String rawJson,
    required int receivedAtUtcMicros,
    this.rowid = const Value.absent(),
  }) : quarantineId = Value(quarantineId),
       reasonCode = Value(reasonCode),
       rawJson = Value(rawJson),
       receivedAtUtcMicros = Value(receivedAtUtcMicros);
  static Insertable<QuarantinedEventData> custom({
    Expression<String>? quarantineId,
    Expression<String>? shopId,
    Expression<String>? sourceEventId,
    Expression<String>? reasonCode,
    Expression<String>? rawJson,
    Expression<int>? receivedAtUtcMicros,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (quarantineId != null) 'quarantine_id': quarantineId,
      if (shopId != null) 'shop_id': shopId,
      if (sourceEventId != null) 'source_event_id': sourceEventId,
      if (reasonCode != null) 'reason_code': reasonCode,
      if (rawJson != null) 'raw_json': rawJson,
      if (receivedAtUtcMicros != null)
        'received_at_utc_micros': receivedAtUtcMicros,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuarantinedEventsCompanion copyWith({
    Value<String>? quarantineId,
    Value<String?>? shopId,
    Value<String?>? sourceEventId,
    Value<String>? reasonCode,
    Value<String>? rawJson,
    Value<int>? receivedAtUtcMicros,
    Value<int>? rowid,
  }) {
    return QuarantinedEventsCompanion(
      quarantineId: quarantineId ?? this.quarantineId,
      shopId: shopId ?? this.shopId,
      sourceEventId: sourceEventId ?? this.sourceEventId,
      reasonCode: reasonCode ?? this.reasonCode,
      rawJson: rawJson ?? this.rawJson,
      receivedAtUtcMicros: receivedAtUtcMicros ?? this.receivedAtUtcMicros,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (quarantineId.present) {
      map['quarantine_id'] = Variable<String>(quarantineId.value);
    }
    if (shopId.present) {
      map['shop_id'] = Variable<String>(shopId.value);
    }
    if (sourceEventId.present) {
      map['source_event_id'] = Variable<String>(sourceEventId.value);
    }
    if (reasonCode.present) {
      map['reason_code'] = Variable<String>(reasonCode.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    if (receivedAtUtcMicros.present) {
      map['received_at_utc_micros'] = Variable<int>(receivedAtUtcMicros.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuarantinedEventsCompanion(')
          ..write('quarantineId: $quarantineId, ')
          ..write('shopId: $shopId, ')
          ..write('sourceEventId: $sourceEventId, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('rawJson: $rawJson, ')
          ..write('receivedAtUtcMicros: $receivedAtUtcMicros, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$KhataDatabase extends GeneratedDatabase {
  _$KhataDatabase(QueryExecutor e) : super(e);
  $KhataDatabaseManager get managers => $KhataDatabaseManager(this);
  late final $ShopsTable shops = $ShopsTable(this);
  late final $CachedShopMembershipsTable cachedShopMemberships =
      $CachedShopMembershipsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $BootstrapProgressTable bootstrapProgress =
      $BootstrapProgressTable(this);
  late final $LocalDeviceIdentitiesTable localDeviceIdentities =
      $LocalDeviceIdentitiesTable(this);
  late final $DeviceSequencesTable deviceSequences = $DeviceSequencesTable(
    this,
  );
  late final $SyncEventsTable syncEvents = $SyncEventsTable(this);
  late final $SyncEventOutboxTable syncEventOutbox = $SyncEventOutboxTable(
    this,
  );
  late final $ProcessedEventsTable processedEvents = $ProcessedEventsTable(
    this,
  );
  late final $EventAttachmentsTable eventAttachments = $EventAttachmentsTable(
    this,
  );
  late final $ShopEventBaselinesTable shopEventBaselines =
      $ShopEventBaselinesTable(this);
  late final $ShopSyncSnapshotStatesTable shopSyncSnapshotStates =
      $ShopSyncSnapshotStatesTable(this);
  late final $EventEntityHeadsTable eventEntityHeads = $EventEntityHeadsTable(
    this,
  );
  late final $QuarantinedEventsTable quarantinedEvents =
      $QuarantinedEventsTable(this);
  late final Index customersShopUpdatedIdx = Index(
    'customers_shop_updated_idx',
    'CREATE INDEX customers_shop_updated_idx ON customers (shop_id, updated_at_utc_micros)',
  );
  late final Index customersIdShopUniqueIdx = Index(
    'customers_id_shop_unique_idx',
    'CREATE UNIQUE INDEX customers_id_shop_unique_idx ON customers (id, shop_id)',
  );
  late final Index entriesShopCustomerCreatedIdx = Index(
    'entries_shop_customer_created_idx',
    'CREATE INDEX entries_shop_customer_created_idx ON entries (shop_id, customer_id, created_at_utc_micros)',
  );
  late final Index syncEventsShopEntityIdx = Index(
    'sync_events_shop_entity_idx',
    'CREATE INDEX sync_events_shop_entity_idx ON sync_events (shop_id, entity_type, entity_id)',
  );
  late final Index syncEventsDeviceSequenceIdx = Index(
    'sync_events_device_sequence_idx',
    'CREATE UNIQUE INDEX sync_events_device_sequence_idx ON sync_events (shop_id, device_id, sequence)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    shops,
    cachedShopMemberships,
    customers,
    entries,
    bootstrapProgress,
    localDeviceIdentities,
    deviceSequences,
    syncEvents,
    syncEventOutbox,
    processedEvents,
    eventAttachments,
    shopEventBaselines,
    shopSyncSnapshotStates,
    eventEntityHeads,
    quarantinedEvents,
    customersShopUpdatedIdx,
    customersIdShopUniqueIdx,
    entriesShopCustomerCreatedIdx,
    syncEventsShopEntityIdx,
    syncEventsDeviceSequenceIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('customers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bootstrap_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('device_sequences', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('shop_sync_snapshot_states', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$ShopsTableCreateCompanionBuilder =
    ShopsCompanion Function({
      required String id,
      Value<String> shopName,
      Value<String> countryCode,
      Value<String> currencySymbol,
      Value<String> whatsappTemplate,
      required int updatedAtUtcMicros,
      Value<int> revision,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });
typedef $$ShopsTableUpdateCompanionBuilder =
    ShopsCompanion Function({
      Value<String> id,
      Value<String> shopName,
      Value<String> countryCode,
      Value<String> currencySymbol,
      Value<String> whatsappTemplate,
      Value<int> updatedAtUtcMicros,
      Value<int> revision,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });

final class $$ShopsTableReferences
    extends BaseReferences<_$KhataDatabase, $ShopsTable, Shop> {
  $$ShopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CustomersTable, List<LocalCustomer>>
  _customersRefsTable(_$KhataDatabase db) => MultiTypedResultKey.fromTable(
    db.customers,
    aliasName: $_aliasNameGenerator(db.shops.id, db.customers.shopId),
  );

  $$CustomersTableProcessedTableManager get customersRefs {
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_customersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$KhataDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: $_aliasNameGenerator(db.shops.id, db.entries.shopId),
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BootstrapProgressTable,
    List<BootstrapProgressData>
  >
  _bootstrapProgressRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bootstrapProgress,
        aliasName: $_aliasNameGenerator(
          db.shops.id,
          db.bootstrapProgress.shopId,
        ),
      );

  $$BootstrapProgressTableProcessedTableManager get bootstrapProgressRefs {
    final manager = $$BootstrapProgressTableTableManager(
      $_db,
      $_db.bootstrapProgress,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bootstrapProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeviceSequencesTable, List<DeviceSequence>>
  _deviceSequencesRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deviceSequences,
        aliasName: $_aliasNameGenerator(db.shops.id, db.deviceSequences.shopId),
      );

  $$DeviceSequencesTableProcessedTableManager get deviceSequencesRefs {
    final manager = $$DeviceSequencesTableTableManager(
      $_db,
      $_db.deviceSequences,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deviceSequencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyncEventsTable, List<SyncEventData>>
  _syncEventsRefsTable(_$KhataDatabase db) => MultiTypedResultKey.fromTable(
    db.syncEvents,
    aliasName: $_aliasNameGenerator(db.shops.id, db.syncEvents.shopId),
  );

  $$SyncEventsTableProcessedTableManager get syncEventsRefs {
    final manager = $$SyncEventsTableTableManager(
      $_db,
      $_db.syncEvents,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProcessedEventsTable, List<ProcessedEventData>>
  _processedEventsRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.processedEvents,
        aliasName: $_aliasNameGenerator(db.shops.id, db.processedEvents.shopId),
      );

  $$ProcessedEventsTableProcessedTableManager get processedEventsRefs {
    final manager = $$ProcessedEventsTableTableManager(
      $_db,
      $_db.processedEvents,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _processedEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ShopEventBaselinesTable,
    List<ShopEventBaselineData>
  >
  _shopEventBaselinesRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shopEventBaselines,
        aliasName: $_aliasNameGenerator(
          db.shops.id,
          db.shopEventBaselines.shopId,
        ),
      );

  $$ShopEventBaselinesTableProcessedTableManager get shopEventBaselinesRefs {
    final manager = $$ShopEventBaselinesTableTableManager(
      $_db,
      $_db.shopEventBaselines,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shopEventBaselinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ShopSyncSnapshotStatesTable,
    List<ShopSyncSnapshotState>
  >
  _shopSyncSnapshotStatesRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.shopSyncSnapshotStates,
        aliasName: $_aliasNameGenerator(
          db.shops.id,
          db.shopSyncSnapshotStates.shopId,
        ),
      );

  $$ShopSyncSnapshotStatesTableProcessedTableManager
  get shopSyncSnapshotStatesRefs {
    final manager = $$ShopSyncSnapshotStatesTableTableManager(
      $_db,
      $_db.shopSyncSnapshotStates,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _shopSyncSnapshotStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventEntityHeadsTable, List<EventEntityHeadData>>
  _eventEntityHeadsRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventEntityHeads,
        aliasName: $_aliasNameGenerator(
          db.shops.id,
          db.eventEntityHeads.shopId,
        ),
      );

  $$EventEntityHeadsTableProcessedTableManager get eventEntityHeadsRefs {
    final manager = $$EventEntityHeadsTableTableManager(
      $_db,
      $_db.eventEntityHeads,
    ).filter((f) => f.shopId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventEntityHeadsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShopsTableFilterComposer
    extends Composer<_$KhataDatabase, $ShopsTable> {
  $$ShopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatsappTemplate => $composableBuilder(
    column: $table.whatsappTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> customersRefs(
    Expression<bool> Function($$CustomersTableFilterComposer f) f,
  ) {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bootstrapProgressRefs(
    Expression<bool> Function($$BootstrapProgressTableFilterComposer f) f,
  ) {
    final $$BootstrapProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bootstrapProgress,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BootstrapProgressTableFilterComposer(
            $db: $db,
            $table: $db.bootstrapProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deviceSequencesRefs(
    Expression<bool> Function($$DeviceSequencesTableFilterComposer f) f,
  ) {
    final $$DeviceSequencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deviceSequences,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeviceSequencesTableFilterComposer(
            $db: $db,
            $table: $db.deviceSequences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syncEventsRefs(
    Expression<bool> Function($$SyncEventsTableFilterComposer f) f,
  ) {
    final $$SyncEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableFilterComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> processedEventsRefs(
    Expression<bool> Function($$ProcessedEventsTableFilterComposer f) f,
  ) {
    final $$ProcessedEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.processedEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedEventsTableFilterComposer(
            $db: $db,
            $table: $db.processedEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shopEventBaselinesRefs(
    Expression<bool> Function($$ShopEventBaselinesTableFilterComposer f) f,
  ) {
    final $$ShopEventBaselinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shopEventBaselines,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopEventBaselinesTableFilterComposer(
            $db: $db,
            $table: $db.shopEventBaselines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shopSyncSnapshotStatesRefs(
    Expression<bool> Function($$ShopSyncSnapshotStatesTableFilterComposer f) f,
  ) {
    final $$ShopSyncSnapshotStatesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shopSyncSnapshotStates,
          getReferencedColumn: (t) => t.shopId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShopSyncSnapshotStatesTableFilterComposer(
                $db: $db,
                $table: $db.shopSyncSnapshotStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> eventEntityHeadsRefs(
    Expression<bool> Function($$EventEntityHeadsTableFilterComposer f) f,
  ) {
    final $$EventEntityHeadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventEntityHeads,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventEntityHeadsTableFilterComposer(
            $db: $db,
            $table: $db.eventEntityHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopsTableOrderingComposer
    extends Composer<_$KhataDatabase, $ShopsTable> {
  $$ShopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatsappTemplate => $composableBuilder(
    column: $table.whatsappTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShopsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $ShopsTable> {
  $$ShopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencySymbol => $composableBuilder(
    column: $table.currencySymbol,
    builder: (column) => column,
  );

  GeneratedColumn<String> get whatsappTemplate => $composableBuilder(
    column: $table.whatsappTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => column,
  );

  Expression<T> customersRefs<T extends Object>(
    Expression<T> Function($$CustomersTableAnnotationComposer a) f,
  ) {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bootstrapProgressRefs<T extends Object>(
    Expression<T> Function($$BootstrapProgressTableAnnotationComposer a) f,
  ) {
    final $$BootstrapProgressTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bootstrapProgress,
          getReferencedColumn: (t) => t.shopId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BootstrapProgressTableAnnotationComposer(
                $db: $db,
                $table: $db.bootstrapProgress,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> deviceSequencesRefs<T extends Object>(
    Expression<T> Function($$DeviceSequencesTableAnnotationComposer a) f,
  ) {
    final $$DeviceSequencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deviceSequences,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeviceSequencesTableAnnotationComposer(
            $db: $db,
            $table: $db.deviceSequences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syncEventsRefs<T extends Object>(
    Expression<T> Function($$SyncEventsTableAnnotationComposer a) f,
  ) {
    final $$SyncEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> processedEventsRefs<T extends Object>(
    Expression<T> Function($$ProcessedEventsTableAnnotationComposer a) f,
  ) {
    final $$ProcessedEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.processedEvents,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.processedEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> shopEventBaselinesRefs<T extends Object>(
    Expression<T> Function($$ShopEventBaselinesTableAnnotationComposer a) f,
  ) {
    final $$ShopEventBaselinesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shopEventBaselines,
          getReferencedColumn: (t) => t.shopId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShopEventBaselinesTableAnnotationComposer(
                $db: $db,
                $table: $db.shopEventBaselines,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> shopSyncSnapshotStatesRefs<T extends Object>(
    Expression<T> Function($$ShopSyncSnapshotStatesTableAnnotationComposer a) f,
  ) {
    final $$ShopSyncSnapshotStatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.shopSyncSnapshotStates,
          getReferencedColumn: (t) => t.shopId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ShopSyncSnapshotStatesTableAnnotationComposer(
                $db: $db,
                $table: $db.shopSyncSnapshotStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> eventEntityHeadsRefs<T extends Object>(
    Expression<T> Function($$EventEntityHeadsTableAnnotationComposer a) f,
  ) {
    final $$EventEntityHeadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventEntityHeads,
      getReferencedColumn: (t) => t.shopId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventEntityHeadsTableAnnotationComposer(
            $db: $db,
            $table: $db.eventEntityHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShopsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $ShopsTable,
          Shop,
          $$ShopsTableFilterComposer,
          $$ShopsTableOrderingComposer,
          $$ShopsTableAnnotationComposer,
          $$ShopsTableCreateCompanionBuilder,
          $$ShopsTableUpdateCompanionBuilder,
          (Shop, $$ShopsTableReferences),
          Shop,
          PrefetchHooks Function({
            bool customersRefs,
            bool entriesRefs,
            bool bootstrapProgressRefs,
            bool deviceSequencesRefs,
            bool syncEventsRefs,
            bool processedEventsRefs,
            bool shopEventBaselinesRefs,
            bool shopSyncSnapshotStatesRefs,
            bool eventEntityHeadsRefs,
          })
        > {
  $$ShopsTableTableManager(_$KhataDatabase db, $ShopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shopName = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> currencySymbol = const Value.absent(),
                Value<String> whatsappTemplate = const Value.absent(),
                Value<int> updatedAtUtcMicros = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion(
                id: id,
                shopName: shopName,
                countryCode: countryCode,
                currencySymbol: currencySymbol,
                whatsappTemplate: whatsappTemplate,
                updatedAtUtcMicros: updatedAtUtcMicros,
                revision: revision,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> shopName = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> currencySymbol = const Value.absent(),
                Value<String> whatsappTemplate = const Value.absent(),
                required int updatedAtUtcMicros,
                Value<int> revision = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopsCompanion.insert(
                id: id,
                shopName: shopName,
                countryCode: countryCode,
                currencySymbol: currencySymbol,
                whatsappTemplate: whatsappTemplate,
                updatedAtUtcMicros: updatedAtUtcMicros,
                revision: revision,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$ShopsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                customersRefs = false,
                entriesRefs = false,
                bootstrapProgressRefs = false,
                deviceSequencesRefs = false,
                syncEventsRefs = false,
                processedEventsRefs = false,
                shopEventBaselinesRefs = false,
                shopSyncSnapshotStatesRefs = false,
                eventEntityHeadsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (customersRefs) db.customers,
                    if (entriesRefs) db.entries,
                    if (bootstrapProgressRefs) db.bootstrapProgress,
                    if (deviceSequencesRefs) db.deviceSequences,
                    if (syncEventsRefs) db.syncEvents,
                    if (processedEventsRefs) db.processedEvents,
                    if (shopEventBaselinesRefs) db.shopEventBaselines,
                    if (shopSyncSnapshotStatesRefs) db.shopSyncSnapshotStates,
                    if (eventEntityHeadsRefs) db.eventEntityHeads,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (customersRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          LocalCustomer
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._customersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).customersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedData<Shop, $ShopsTable, Entry>(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(db, table, p0).entriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bootstrapProgressRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          BootstrapProgressData
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._bootstrapProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).bootstrapProgressRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (deviceSequencesRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          DeviceSequence
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._deviceSequencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).deviceSequencesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (syncEventsRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          SyncEventData
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._syncEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).syncEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (processedEventsRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          ProcessedEventData
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._processedEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).processedEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (shopEventBaselinesRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          ShopEventBaselineData
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._shopEventBaselinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).shopEventBaselinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (shopSyncSnapshotStatesRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          ShopSyncSnapshotState
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._shopSyncSnapshotStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).shopSyncSnapshotStatesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventEntityHeadsRefs)
                        await $_getPrefetchedData<
                          Shop,
                          $ShopsTable,
                          EventEntityHeadData
                        >(
                          currentTable: table,
                          referencedTable: $$ShopsTableReferences
                              ._eventEntityHeadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ShopsTableReferences(
                                db,
                                table,
                                p0,
                              ).eventEntityHeadsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.shopId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ShopsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $ShopsTable,
      Shop,
      $$ShopsTableFilterComposer,
      $$ShopsTableOrderingComposer,
      $$ShopsTableAnnotationComposer,
      $$ShopsTableCreateCompanionBuilder,
      $$ShopsTableUpdateCompanionBuilder,
      (Shop, $$ShopsTableReferences),
      Shop,
      PrefetchHooks Function({
        bool customersRefs,
        bool entriesRefs,
        bool bootstrapProgressRefs,
        bool deviceSequencesRefs,
        bool syncEventsRefs,
        bool processedEventsRefs,
        bool shopEventBaselinesRefs,
        bool shopSyncSnapshotStatesRefs,
        bool eventEntityHeadsRefs,
      })
    >;
typedef $$CachedShopMembershipsTableCreateCompanionBuilder =
    CachedShopMembershipsCompanion Function({
      required String userId,
      required String shopId,
      required String shopName,
      required String role,
      Value<int> rowid,
    });
typedef $$CachedShopMembershipsTableUpdateCompanionBuilder =
    CachedShopMembershipsCompanion Function({
      Value<String> userId,
      Value<String> shopId,
      Value<String> shopName,
      Value<String> role,
      Value<int> rowid,
    });

class $$CachedShopMembershipsTableFilterComposer
    extends Composer<_$KhataDatabase, $CachedShopMembershipsTable> {
  $$CachedShopMembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedShopMembershipsTableOrderingComposer
    extends Composer<_$KhataDatabase, $CachedShopMembershipsTable> {
  $$CachedShopMembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedShopMembershipsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $CachedShopMembershipsTable> {
  $$CachedShopMembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$CachedShopMembershipsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $CachedShopMembershipsTable,
          CachedShopMembership,
          $$CachedShopMembershipsTableFilterComposer,
          $$CachedShopMembershipsTableOrderingComposer,
          $$CachedShopMembershipsTableAnnotationComposer,
          $$CachedShopMembershipsTableCreateCompanionBuilder,
          $$CachedShopMembershipsTableUpdateCompanionBuilder,
          (
            CachedShopMembership,
            BaseReferences<
              _$KhataDatabase,
              $CachedShopMembershipsTable,
              CachedShopMembership
            >,
          ),
          CachedShopMembership,
          PrefetchHooks Function()
        > {
  $$CachedShopMembershipsTableTableManager(
    _$KhataDatabase db,
    $CachedShopMembershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedShopMembershipsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedShopMembershipsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedShopMembershipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> shopId = const Value.absent(),
                Value<String> shopName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedShopMembershipsCompanion(
                userId: userId,
                shopId: shopId,
                shopName: shopName,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String shopId,
                required String shopName,
                required String role,
                Value<int> rowid = const Value.absent(),
              }) => CachedShopMembershipsCompanion.insert(
                userId: userId,
                shopId: shopId,
                shopName: shopName,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedShopMembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $CachedShopMembershipsTable,
      CachedShopMembership,
      $$CachedShopMembershipsTableFilterComposer,
      $$CachedShopMembershipsTableOrderingComposer,
      $$CachedShopMembershipsTableAnnotationComposer,
      $$CachedShopMembershipsTableCreateCompanionBuilder,
      $$CachedShopMembershipsTableUpdateCompanionBuilder,
      (
        CachedShopMembership,
        BaseReferences<
          _$KhataDatabase,
          $CachedShopMembershipsTable,
          CachedShopMembership
        >,
      ),
      CachedShopMembership,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String shopId,
      required String name,
      Value<String> phone,
      Value<String?> photoUrl,
      Value<String?> photoPath,
      Value<int> balanceMinor,
      required int createdAtUtcMicros,
      required int updatedAtUtcMicros,
      Value<int> revision,
      Value<int?> deletedAtUtcMicros,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> shopId,
      Value<String> name,
      Value<String> phone,
      Value<String?> photoUrl,
      Value<String?> photoPath,
      Value<int> balanceMinor,
      Value<int> createdAtUtcMicros,
      Value<int> updatedAtUtcMicros,
      Value<int> revision,
      Value<int?> deletedAtUtcMicros,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });

final class $$CustomersTableReferences
    extends BaseReferences<_$KhataDatabase, $CustomersTable, LocalCustomer> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.customers.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$KhataDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: $_aliasNameGenerator(db.customers.id, db.entries.customerId),
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$KhataDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$KhataDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$KhataDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $CustomersTable,
          LocalCustomer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (LocalCustomer, $$CustomersTableReferences),
          LocalCustomer,
          PrefetchHooks Function({bool shopId, bool entriesRefs})
        > {
  $$CustomersTableTableManager(_$KhataDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shopId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<int> createdAtUtcMicros = const Value.absent(),
                Value<int> updatedAtUtcMicros = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAtUtcMicros = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                shopId: shopId,
                name: name,
                phone: phone,
                photoUrl: photoUrl,
                photoPath: photoPath,
                balanceMinor: balanceMinor,
                createdAtUtcMicros: createdAtUtcMicros,
                updatedAtUtcMicros: updatedAtUtcMicros,
                revision: revision,
                deletedAtUtcMicros: deletedAtUtcMicros,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shopId,
                required String name,
                Value<String> phone = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                required int createdAtUtcMicros,
                required int updatedAtUtcMicros,
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAtUtcMicros = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                shopId: shopId,
                name: name,
                phone: phone,
                photoUrl: photoUrl,
                photoPath: photoPath,
                balanceMinor: balanceMinor,
                createdAtUtcMicros: createdAtUtcMicros,
                updatedAtUtcMicros: updatedAtUtcMicros,
                revision: revision,
                deletedAtUtcMicros: deletedAtUtcMicros,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false, entriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesRefs) db.entries],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable: $$CustomersTableReferences
                                    ._shopIdTable(db),
                                referencedColumn: $$CustomersTableReferences
                                    ._shopIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedData<
                      LocalCustomer,
                      $CustomersTable,
                      Entry
                    >(
                      currentTable: table,
                      referencedTable: $$CustomersTableReferences
                          ._entriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomersTableReferences(db, table, p0).entriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.customerId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $CustomersTable,
      LocalCustomer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (LocalCustomer, $$CustomersTableReferences),
      LocalCustomer,
      PrefetchHooks Function({bool shopId, bool entriesRefs})
    >;
typedef $$EntriesTableCreateCompanionBuilder =
    EntriesCompanion Function({
      required String id,
      required String shopId,
      required String customerId,
      required String type,
      required int amountMinor,
      Value<String?> note,
      Value<String?> receiptUrl,
      Value<String?> receiptPath,
      required int createdAtUtcMicros,
      Value<String?> createdBy,
      Value<int> revision,
      Value<int?> deletedAtUtcMicros,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });
typedef $$EntriesTableUpdateCompanionBuilder =
    EntriesCompanion Function({
      Value<String> id,
      Value<String> shopId,
      Value<String> customerId,
      Value<String> type,
      Value<int> amountMinor,
      Value<String?> note,
      Value<String?> receiptUrl,
      Value<String?> receiptPath,
      Value<int> createdAtUtcMicros,
      Value<String?> createdBy,
      Value<int> revision,
      Value<int?> deletedAtUtcMicros,
      Value<bool> hasLocalChanges,
      Value<int> rowid,
    });

final class $$EntriesTableReferences
    extends BaseReferences<_$KhataDatabase, $EntriesTable, Entry> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.entries.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CustomersTable _customerIdTable(_$KhataDatabase db) =>
      db.customers.createAlias(
        $_aliasNameGenerator(db.entries.customerId, db.customers.id),
      );

  $$CustomersTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$KhataDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptUrl => $composableBuilder(
    column: $table.receiptUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptPath => $composableBuilder(
    column: $table.receiptPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$KhataDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptUrl => $composableBuilder(
    column: $table.receiptUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptPath => $composableBuilder(
    column: $table.receiptPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$KhataDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get receiptUrl => $composableBuilder(
    column: $table.receiptUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptPath => $composableBuilder(
    column: $table.receiptPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtcMicros => $composableBuilder(
    column: $table.deletedAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasLocalChanges => $composableBuilder(
    column: $table.hasLocalChanges,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, $$EntriesTableReferences),
          Entry,
          PrefetchHooks Function({bool shopId, bool customerId})
        > {
  $$EntriesTableTableManager(_$KhataDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> shopId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> receiptUrl = const Value.absent(),
                Value<String?> receiptPath = const Value.absent(),
                Value<int> createdAtUtcMicros = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAtUtcMicros = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                shopId: shopId,
                customerId: customerId,
                type: type,
                amountMinor: amountMinor,
                note: note,
                receiptUrl: receiptUrl,
                receiptPath: receiptPath,
                createdAtUtcMicros: createdAtUtcMicros,
                createdBy: createdBy,
                revision: revision,
                deletedAtUtcMicros: deletedAtUtcMicros,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String shopId,
                required String customerId,
                required String type,
                required int amountMinor,
                Value<String?> note = const Value.absent(),
                Value<String?> receiptUrl = const Value.absent(),
                Value<String?> receiptPath = const Value.absent(),
                required int createdAtUtcMicros,
                Value<String?> createdBy = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int?> deletedAtUtcMicros = const Value.absent(),
                Value<bool> hasLocalChanges = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                shopId: shopId,
                customerId: customerId,
                type: type,
                amountMinor: amountMinor,
                note: note,
                receiptUrl: receiptUrl,
                receiptPath: receiptPath,
                createdAtUtcMicros: createdAtUtcMicros,
                createdBy: createdBy,
                revision: revision,
                deletedAtUtcMicros: deletedAtUtcMicros,
                hasLocalChanges: hasLocalChanges,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false, customerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable: $$EntriesTableReferences
                                    ._shopIdTable(db),
                                referencedColumn: $$EntriesTableReferences
                                    ._shopIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (customerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.customerId,
                                referencedTable: $$EntriesTableReferences
                                    ._customerIdTable(db),
                                referencedColumn: $$EntriesTableReferences
                                    ._customerIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, $$EntriesTableReferences),
      Entry,
      PrefetchHooks Function({bool shopId, bool customerId})
    >;
typedef $$BootstrapProgressTableCreateCompanionBuilder =
    BootstrapProgressCompanion Function({
      required String shopId,
      required String entity,
      Value<String?> cursorId,
      Value<bool> isComplete,
      required int updatedAtUtcMicros,
      Value<int> rowid,
    });
typedef $$BootstrapProgressTableUpdateCompanionBuilder =
    BootstrapProgressCompanion Function({
      Value<String> shopId,
      Value<String> entity,
      Value<String?> cursorId,
      Value<bool> isComplete,
      Value<int> updatedAtUtcMicros,
      Value<int> rowid,
    });

final class $$BootstrapProgressTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $BootstrapProgressTable,
          BootstrapProgressData
        > {
  $$BootstrapProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.bootstrapProgress.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BootstrapProgressTableFilterComposer
    extends Composer<_$KhataDatabase, $BootstrapProgressTable> {
  $$BootstrapProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursorId => $composableBuilder(
    column: $table.cursorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isComplete => $composableBuilder(
    column: $table.isComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BootstrapProgressTableOrderingComposer
    extends Composer<_$KhataDatabase, $BootstrapProgressTable> {
  $$BootstrapProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursorId => $composableBuilder(
    column: $table.cursorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isComplete => $composableBuilder(
    column: $table.isComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BootstrapProgressTableAnnotationComposer
    extends Composer<_$KhataDatabase, $BootstrapProgressTable> {
  $$BootstrapProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get cursorId =>
      $composableBuilder(column: $table.cursorId, builder: (column) => column);

  GeneratedColumn<bool> get isComplete => $composableBuilder(
    column: $table.isComplete,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtcMicros => $composableBuilder(
    column: $table.updatedAtUtcMicros,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BootstrapProgressTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $BootstrapProgressTable,
          BootstrapProgressData,
          $$BootstrapProgressTableFilterComposer,
          $$BootstrapProgressTableOrderingComposer,
          $$BootstrapProgressTableAnnotationComposer,
          $$BootstrapProgressTableCreateCompanionBuilder,
          $$BootstrapProgressTableUpdateCompanionBuilder,
          (BootstrapProgressData, $$BootstrapProgressTableReferences),
          BootstrapProgressData,
          PrefetchHooks Function({bool shopId})
        > {
  $$BootstrapProgressTableTableManager(
    _$KhataDatabase db,
    $BootstrapProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BootstrapProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BootstrapProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BootstrapProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String?> cursorId = const Value.absent(),
                Value<bool> isComplete = const Value.absent(),
                Value<int> updatedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BootstrapProgressCompanion(
                shopId: shopId,
                entity: entity,
                cursorId: cursorId,
                isComplete: isComplete,
                updatedAtUtcMicros: updatedAtUtcMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String entity,
                Value<String?> cursorId = const Value.absent(),
                Value<bool> isComplete = const Value.absent(),
                required int updatedAtUtcMicros,
                Value<int> rowid = const Value.absent(),
              }) => BootstrapProgressCompanion.insert(
                shopId: shopId,
                entity: entity,
                cursorId: cursorId,
                isComplete: isComplete,
                updatedAtUtcMicros: updatedAtUtcMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BootstrapProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$BootstrapProgressTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$BootstrapProgressTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BootstrapProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $BootstrapProgressTable,
      BootstrapProgressData,
      $$BootstrapProgressTableFilterComposer,
      $$BootstrapProgressTableOrderingComposer,
      $$BootstrapProgressTableAnnotationComposer,
      $$BootstrapProgressTableCreateCompanionBuilder,
      $$BootstrapProgressTableUpdateCompanionBuilder,
      (BootstrapProgressData, $$BootstrapProgressTableReferences),
      BootstrapProgressData,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$LocalDeviceIdentitiesTableCreateCompanionBuilder =
    LocalDeviceIdentitiesCompanion Function({
      Value<int> id,
      required String deviceId,
      required int createdAtUtcMicros,
    });
typedef $$LocalDeviceIdentitiesTableUpdateCompanionBuilder =
    LocalDeviceIdentitiesCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<int> createdAtUtcMicros,
    });

class $$LocalDeviceIdentitiesTableFilterComposer
    extends Composer<_$KhataDatabase, $LocalDeviceIdentitiesTable> {
  $$LocalDeviceIdentitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalDeviceIdentitiesTableOrderingComposer
    extends Composer<_$KhataDatabase, $LocalDeviceIdentitiesTable> {
  $$LocalDeviceIdentitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalDeviceIdentitiesTableAnnotationComposer
    extends Composer<_$KhataDatabase, $LocalDeviceIdentitiesTable> {
  $$LocalDeviceIdentitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => column,
  );
}

class $$LocalDeviceIdentitiesTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $LocalDeviceIdentitiesTable,
          LocalDeviceIdentity,
          $$LocalDeviceIdentitiesTableFilterComposer,
          $$LocalDeviceIdentitiesTableOrderingComposer,
          $$LocalDeviceIdentitiesTableAnnotationComposer,
          $$LocalDeviceIdentitiesTableCreateCompanionBuilder,
          $$LocalDeviceIdentitiesTableUpdateCompanionBuilder,
          (
            LocalDeviceIdentity,
            BaseReferences<
              _$KhataDatabase,
              $LocalDeviceIdentitiesTable,
              LocalDeviceIdentity
            >,
          ),
          LocalDeviceIdentity,
          PrefetchHooks Function()
        > {
  $$LocalDeviceIdentitiesTableTableManager(
    _$KhataDatabase db,
    $LocalDeviceIdentitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalDeviceIdentitiesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalDeviceIdentitiesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalDeviceIdentitiesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> createdAtUtcMicros = const Value.absent(),
              }) => LocalDeviceIdentitiesCompanion(
                id: id,
                deviceId: deviceId,
                createdAtUtcMicros: createdAtUtcMicros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                required int createdAtUtcMicros,
              }) => LocalDeviceIdentitiesCompanion.insert(
                id: id,
                deviceId: deviceId,
                createdAtUtcMicros: createdAtUtcMicros,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalDeviceIdentitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $LocalDeviceIdentitiesTable,
      LocalDeviceIdentity,
      $$LocalDeviceIdentitiesTableFilterComposer,
      $$LocalDeviceIdentitiesTableOrderingComposer,
      $$LocalDeviceIdentitiesTableAnnotationComposer,
      $$LocalDeviceIdentitiesTableCreateCompanionBuilder,
      $$LocalDeviceIdentitiesTableUpdateCompanionBuilder,
      (
        LocalDeviceIdentity,
        BaseReferences<
          _$KhataDatabase,
          $LocalDeviceIdentitiesTable,
          LocalDeviceIdentity
        >,
      ),
      LocalDeviceIdentity,
      PrefetchHooks Function()
    >;
typedef $$DeviceSequencesTableCreateCompanionBuilder =
    DeviceSequencesCompanion Function({
      required String shopId,
      required String deviceId,
      required int lastSequence,
      Value<int> rowid,
    });
typedef $$DeviceSequencesTableUpdateCompanionBuilder =
    DeviceSequencesCompanion Function({
      Value<String> shopId,
      Value<String> deviceId,
      Value<int> lastSequence,
      Value<int> rowid,
    });

final class $$DeviceSequencesTableReferences
    extends
        BaseReferences<_$KhataDatabase, $DeviceSequencesTable, DeviceSequence> {
  $$DeviceSequencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.deviceSequences.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeviceSequencesTableFilterComposer
    extends Composer<_$KhataDatabase, $DeviceSequencesTable> {
  $$DeviceSequencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeviceSequencesTableOrderingComposer
    extends Composer<_$KhataDatabase, $DeviceSequencesTable> {
  $$DeviceSequencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeviceSequencesTableAnnotationComposer
    extends Composer<_$KhataDatabase, $DeviceSequencesTable> {
  $$DeviceSequencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeviceSequencesTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $DeviceSequencesTable,
          DeviceSequence,
          $$DeviceSequencesTableFilterComposer,
          $$DeviceSequencesTableOrderingComposer,
          $$DeviceSequencesTableAnnotationComposer,
          $$DeviceSequencesTableCreateCompanionBuilder,
          $$DeviceSequencesTableUpdateCompanionBuilder,
          (DeviceSequence, $$DeviceSequencesTableReferences),
          DeviceSequence,
          PrefetchHooks Function({bool shopId})
        > {
  $$DeviceSequencesTableTableManager(
    _$KhataDatabase db,
    $DeviceSequencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceSequencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceSequencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceSequencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> lastSequence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceSequencesCompanion(
                shopId: shopId,
                deviceId: deviceId,
                lastSequence: lastSequence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String deviceId,
                required int lastSequence,
                Value<int> rowid = const Value.absent(),
              }) => DeviceSequencesCompanion.insert(
                shopId: shopId,
                deviceId: deviceId,
                lastSequence: lastSequence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DeviceSequencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$DeviceSequencesTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$DeviceSequencesTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeviceSequencesTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $DeviceSequencesTable,
      DeviceSequence,
      $$DeviceSequencesTableFilterComposer,
      $$DeviceSequencesTableOrderingComposer,
      $$DeviceSequencesTableAnnotationComposer,
      $$DeviceSequencesTableCreateCompanionBuilder,
      $$DeviceSequencesTableUpdateCompanionBuilder,
      (DeviceSequence, $$DeviceSequencesTableReferences),
      DeviceSequence,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$SyncEventsTableCreateCompanionBuilder =
    SyncEventsCompanion Function({
      required String eventId,
      required String shopId,
      required String entityType,
      required String entityId,
      required String eventType,
      required int schemaVersion,
      required String deviceId,
      Value<String?> actorId,
      required int createdAtUtcMicros,
      required int sequence,
      required String payloadJson,
      required String integritySha256,
      Value<String?> causationId,
      Value<String?> correlationId,
      Value<int> rowid,
    });
typedef $$SyncEventsTableUpdateCompanionBuilder =
    SyncEventsCompanion Function({
      Value<String> eventId,
      Value<String> shopId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> eventType,
      Value<int> schemaVersion,
      Value<String> deviceId,
      Value<String?> actorId,
      Value<int> createdAtUtcMicros,
      Value<int> sequence,
      Value<String> payloadJson,
      Value<String> integritySha256,
      Value<String?> causationId,
      Value<String?> correlationId,
      Value<int> rowid,
    });

final class $$SyncEventsTableReferences
    extends BaseReferences<_$KhataDatabase, $SyncEventsTable, SyncEventData> {
  $$SyncEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.syncEvents.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SyncEventOutboxTable, List<SyncOutboxData>>
  _syncEventOutboxRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.syncEventOutbox,
        aliasName: $_aliasNameGenerator(
          db.syncEvents.eventId,
          db.syncEventOutbox.eventId,
        ),
      );

  $$SyncEventOutboxTableProcessedTableManager get syncEventOutboxRefs {
    final manager =
        $$SyncEventOutboxTableTableManager($_db, $_db.syncEventOutbox).filter(
          (f) => f.eventId.eventId.sqlEquals($_itemColumn<String>('event_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _syncEventOutboxRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProcessedEventsTable, List<ProcessedEventData>>
  _processedEventsRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.processedEvents,
        aliasName: $_aliasNameGenerator(
          db.syncEvents.eventId,
          db.processedEvents.eventId,
        ),
      );

  $$ProcessedEventsTableProcessedTableManager get processedEventsRefs {
    final manager =
        $$ProcessedEventsTableTableManager($_db, $_db.processedEvents).filter(
          (f) => f.eventId.eventId.sqlEquals($_itemColumn<String>('event_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _processedEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventAttachmentsTable, List<EventAttachmentData>>
  _eventAttachmentsRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventAttachments,
        aliasName: $_aliasNameGenerator(
          db.syncEvents.eventId,
          db.eventAttachments.eventId,
        ),
      );

  $$EventAttachmentsTableProcessedTableManager get eventAttachmentsRefs {
    final manager =
        $$EventAttachmentsTableTableManager($_db, $_db.eventAttachments).filter(
          (f) => f.eventId.eventId.sqlEquals($_itemColumn<String>('event_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _eventAttachmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventEntityHeadsTable, List<EventEntityHeadData>>
  _eventEntityHeadsRefsTable(_$KhataDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventEntityHeads,
        aliasName: $_aliasNameGenerator(
          db.syncEvents.eventId,
          db.eventEntityHeads.eventId,
        ),
      );

  $$EventEntityHeadsTableProcessedTableManager get eventEntityHeadsRefs {
    final manager =
        $$EventEntityHeadsTableTableManager($_db, $_db.eventEntityHeads).filter(
          (f) => f.eventId.eventId.sqlEquals($_itemColumn<String>('event_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _eventEntityHeadsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SyncEventsTableFilterComposer
    extends Composer<_$KhataDatabase, $SyncEventsTable> {
  $$SyncEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get integritySha256 => $composableBuilder(
    column: $table.integritySha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get causationId => $composableBuilder(
    column: $table.causationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correlationId => $composableBuilder(
    column: $table.correlationId,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> syncEventOutboxRefs(
    Expression<bool> Function($$SyncEventOutboxTableFilterComposer f) f,
  ) {
    final $$SyncEventOutboxTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEventOutbox,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventOutboxTableFilterComposer(
            $db: $db,
            $table: $db.syncEventOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> processedEventsRefs(
    Expression<bool> Function($$ProcessedEventsTableFilterComposer f) f,
  ) {
    final $$ProcessedEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.processedEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedEventsTableFilterComposer(
            $db: $db,
            $table: $db.processedEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventAttachmentsRefs(
    Expression<bool> Function($$EventAttachmentsTableFilterComposer f) f,
  ) {
    final $$EventAttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.eventAttachments,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventAttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.eventAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventEntityHeadsRefs(
    Expression<bool> Function($$EventEntityHeadsTableFilterComposer f) f,
  ) {
    final $$EventEntityHeadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.eventEntityHeads,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventEntityHeadsTableFilterComposer(
            $db: $db,
            $table: $db.eventEntityHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SyncEventsTableOrderingComposer
    extends Composer<_$KhataDatabase, $SyncEventsTable> {
  $$SyncEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorId => $composableBuilder(
    column: $table.actorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get integritySha256 => $composableBuilder(
    column: $table.integritySha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get causationId => $composableBuilder(
    column: $table.causationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correlationId => $composableBuilder(
    column: $table.correlationId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncEventsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $SyncEventsTable> {
  $$SyncEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get actorId =>
      $composableBuilder(column: $table.actorId, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get integritySha256 => $composableBuilder(
    column: $table.integritySha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get causationId => $composableBuilder(
    column: $table.causationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correlationId => $composableBuilder(
    column: $table.correlationId,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> syncEventOutboxRefs<T extends Object>(
    Expression<T> Function($$SyncEventOutboxTableAnnotationComposer a) f,
  ) {
    final $$SyncEventOutboxTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEventOutbox,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventOutboxTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEventOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> processedEventsRefs<T extends Object>(
    Expression<T> Function($$ProcessedEventsTableAnnotationComposer a) f,
  ) {
    final $$ProcessedEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.processedEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProcessedEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.processedEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventAttachmentsRefs<T extends Object>(
    Expression<T> Function($$EventAttachmentsTableAnnotationComposer a) f,
  ) {
    final $$EventAttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.eventAttachments,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventAttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.eventAttachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventEntityHeadsRefs<T extends Object>(
    Expression<T> Function($$EventEntityHeadsTableAnnotationComposer a) f,
  ) {
    final $$EventEntityHeadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.eventEntityHeads,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventEntityHeadsTableAnnotationComposer(
            $db: $db,
            $table: $db.eventEntityHeads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SyncEventsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $SyncEventsTable,
          SyncEventData,
          $$SyncEventsTableFilterComposer,
          $$SyncEventsTableOrderingComposer,
          $$SyncEventsTableAnnotationComposer,
          $$SyncEventsTableCreateCompanionBuilder,
          $$SyncEventsTableUpdateCompanionBuilder,
          (SyncEventData, $$SyncEventsTableReferences),
          SyncEventData,
          PrefetchHooks Function({
            bool shopId,
            bool syncEventOutboxRefs,
            bool processedEventsRefs,
            bool eventAttachmentsRefs,
            bool eventEntityHeadsRefs,
          })
        > {
  $$SyncEventsTableTableManager(_$KhataDatabase db, $SyncEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> shopId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> actorId = const Value.absent(),
                Value<int> createdAtUtcMicros = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> integritySha256 = const Value.absent(),
                Value<String?> causationId = const Value.absent(),
                Value<String?> correlationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEventsCompanion(
                eventId: eventId,
                shopId: shopId,
                entityType: entityType,
                entityId: entityId,
                eventType: eventType,
                schemaVersion: schemaVersion,
                deviceId: deviceId,
                actorId: actorId,
                createdAtUtcMicros: createdAtUtcMicros,
                sequence: sequence,
                payloadJson: payloadJson,
                integritySha256: integritySha256,
                causationId: causationId,
                correlationId: correlationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String shopId,
                required String entityType,
                required String entityId,
                required String eventType,
                required int schemaVersion,
                required String deviceId,
                Value<String?> actorId = const Value.absent(),
                required int createdAtUtcMicros,
                required int sequence,
                required String payloadJson,
                required String integritySha256,
                Value<String?> causationId = const Value.absent(),
                Value<String?> correlationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEventsCompanion.insert(
                eventId: eventId,
                shopId: shopId,
                entityType: entityType,
                entityId: entityId,
                eventType: eventType,
                schemaVersion: schemaVersion,
                deviceId: deviceId,
                actorId: actorId,
                createdAtUtcMicros: createdAtUtcMicros,
                sequence: sequence,
                payloadJson: payloadJson,
                integritySha256: integritySha256,
                causationId: causationId,
                correlationId: correlationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SyncEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                shopId = false,
                syncEventOutboxRefs = false,
                processedEventsRefs = false,
                eventAttachmentsRefs = false,
                eventEntityHeadsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (syncEventOutboxRefs) db.syncEventOutbox,
                    if (processedEventsRefs) db.processedEvents,
                    if (eventAttachmentsRefs) db.eventAttachments,
                    if (eventEntityHeadsRefs) db.eventEntityHeads,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (shopId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.shopId,
                                    referencedTable: $$SyncEventsTableReferences
                                        ._shopIdTable(db),
                                    referencedColumn:
                                        $$SyncEventsTableReferences
                                            ._shopIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (syncEventOutboxRefs)
                        await $_getPrefetchedData<
                          SyncEventData,
                          $SyncEventsTable,
                          SyncOutboxData
                        >(
                          currentTable: table,
                          referencedTable: $$SyncEventsTableReferences
                              ._syncEventOutboxRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SyncEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).syncEventOutboxRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eventId == item.eventId,
                              ),
                          typedResults: items,
                        ),
                      if (processedEventsRefs)
                        await $_getPrefetchedData<
                          SyncEventData,
                          $SyncEventsTable,
                          ProcessedEventData
                        >(
                          currentTable: table,
                          referencedTable: $$SyncEventsTableReferences
                              ._processedEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SyncEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).processedEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eventId == item.eventId,
                              ),
                          typedResults: items,
                        ),
                      if (eventAttachmentsRefs)
                        await $_getPrefetchedData<
                          SyncEventData,
                          $SyncEventsTable,
                          EventAttachmentData
                        >(
                          currentTable: table,
                          referencedTable: $$SyncEventsTableReferences
                              ._eventAttachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SyncEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).eventAttachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eventId == item.eventId,
                              ),
                          typedResults: items,
                        ),
                      if (eventEntityHeadsRefs)
                        await $_getPrefetchedData<
                          SyncEventData,
                          $SyncEventsTable,
                          EventEntityHeadData
                        >(
                          currentTable: table,
                          referencedTable: $$SyncEventsTableReferences
                              ._eventEntityHeadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SyncEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).eventEntityHeadsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.eventId == item.eventId,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SyncEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $SyncEventsTable,
      SyncEventData,
      $$SyncEventsTableFilterComposer,
      $$SyncEventsTableOrderingComposer,
      $$SyncEventsTableAnnotationComposer,
      $$SyncEventsTableCreateCompanionBuilder,
      $$SyncEventsTableUpdateCompanionBuilder,
      (SyncEventData, $$SyncEventsTableReferences),
      SyncEventData,
      PrefetchHooks Function({
        bool shopId,
        bool syncEventOutboxRefs,
        bool processedEventsRefs,
        bool eventAttachmentsRefs,
        bool eventEntityHeadsRefs,
      })
    >;
typedef $$SyncEventOutboxTableCreateCompanionBuilder =
    SyncEventOutboxCompanion Function({
      required String eventId,
      Value<String> status,
      Value<int> attemptCount,
      Value<int?> lastAttemptAtUtcMicros,
      Value<String?> lastErrorCode,
      Value<int?> acknowledgedAtUtcMicros,
      Value<int> rowid,
    });
typedef $$SyncEventOutboxTableUpdateCompanionBuilder =
    SyncEventOutboxCompanion Function({
      Value<String> eventId,
      Value<String> status,
      Value<int> attemptCount,
      Value<int?> lastAttemptAtUtcMicros,
      Value<String?> lastErrorCode,
      Value<int?> acknowledgedAtUtcMicros,
      Value<int> rowid,
    });

final class $$SyncEventOutboxTableReferences
    extends
        BaseReferences<_$KhataDatabase, $SyncEventOutboxTable, SyncOutboxData> {
  $$SyncEventOutboxTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SyncEventsTable _eventIdTable(_$KhataDatabase db) =>
      db.syncEvents.createAlias(
        $_aliasNameGenerator(db.syncEventOutbox.eventId, db.syncEvents.eventId),
      );

  $$SyncEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$SyncEventsTableTableManager(
      $_db,
      $_db.syncEvents,
    ).filter((f) => f.eventId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SyncEventOutboxTableFilterComposer
    extends Composer<_$KhataDatabase, $SyncEventOutboxTable> {
  $$SyncEventOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAttemptAtUtcMicros => $composableBuilder(
    column: $table.lastAttemptAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acknowledgedAtUtcMicros => $composableBuilder(
    column: $table.acknowledgedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$SyncEventsTableFilterComposer get eventId {
    final $$SyncEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableFilterComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncEventOutboxTableOrderingComposer
    extends Composer<_$KhataDatabase, $SyncEventOutboxTable> {
  $$SyncEventOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAttemptAtUtcMicros => $composableBuilder(
    column: $table.lastAttemptAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acknowledgedAtUtcMicros => $composableBuilder(
    column: $table.acknowledgedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$SyncEventsTableOrderingComposer get eventId {
    final $$SyncEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableOrderingComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncEventOutboxTableAnnotationComposer
    extends Composer<_$KhataDatabase, $SyncEventOutboxTable> {
  $$SyncEventOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastAttemptAtUtcMicros => $composableBuilder(
    column: $table.lastAttemptAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get acknowledgedAtUtcMicros => $composableBuilder(
    column: $table.acknowledgedAtUtcMicros,
    builder: (column) => column,
  );

  $$SyncEventsTableAnnotationComposer get eventId {
    final $$SyncEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncEventOutboxTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $SyncEventOutboxTable,
          SyncOutboxData,
          $$SyncEventOutboxTableFilterComposer,
          $$SyncEventOutboxTableOrderingComposer,
          $$SyncEventOutboxTableAnnotationComposer,
          $$SyncEventOutboxTableCreateCompanionBuilder,
          $$SyncEventOutboxTableUpdateCompanionBuilder,
          (SyncOutboxData, $$SyncEventOutboxTableReferences),
          SyncOutboxData,
          PrefetchHooks Function({bool eventId})
        > {
  $$SyncEventOutboxTableTableManager(
    _$KhataDatabase db,
    $SyncEventOutboxTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEventOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEventOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEventOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> lastAttemptAtUtcMicros = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int?> acknowledgedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEventOutboxCompanion(
                eventId: eventId,
                status: status,
                attemptCount: attemptCount,
                lastAttemptAtUtcMicros: lastAttemptAtUtcMicros,
                lastErrorCode: lastErrorCode,
                acknowledgedAtUtcMicros: acknowledgedAtUtcMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                Value<String> status = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> lastAttemptAtUtcMicros = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int?> acknowledgedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEventOutboxCompanion.insert(
                eventId: eventId,
                status: status,
                attemptCount: attemptCount,
                lastAttemptAtUtcMicros: lastAttemptAtUtcMicros,
                lastErrorCode: lastErrorCode,
                acknowledgedAtUtcMicros: acknowledgedAtUtcMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SyncEventOutboxTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable:
                                    $$SyncEventOutboxTableReferences
                                        ._eventIdTable(db),
                                referencedColumn:
                                    $$SyncEventOutboxTableReferences
                                        ._eventIdTable(db)
                                        .eventId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SyncEventOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $SyncEventOutboxTable,
      SyncOutboxData,
      $$SyncEventOutboxTableFilterComposer,
      $$SyncEventOutboxTableOrderingComposer,
      $$SyncEventOutboxTableAnnotationComposer,
      $$SyncEventOutboxTableCreateCompanionBuilder,
      $$SyncEventOutboxTableUpdateCompanionBuilder,
      (SyncOutboxData, $$SyncEventOutboxTableReferences),
      SyncOutboxData,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$ProcessedEventsTableCreateCompanionBuilder =
    ProcessedEventsCompanion Function({
      required String eventId,
      required String shopId,
      Value<String> outcome,
      required int processedAtUtcMicros,
      Value<int> rowid,
    });
typedef $$ProcessedEventsTableUpdateCompanionBuilder =
    ProcessedEventsCompanion Function({
      Value<String> eventId,
      Value<String> shopId,
      Value<String> outcome,
      Value<int> processedAtUtcMicros,
      Value<int> rowid,
    });

final class $$ProcessedEventsTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $ProcessedEventsTable,
          ProcessedEventData
        > {
  $$ProcessedEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SyncEventsTable _eventIdTable(_$KhataDatabase db) =>
      db.syncEvents.createAlias(
        $_aliasNameGenerator(db.processedEvents.eventId, db.syncEvents.eventId),
      );

  $$SyncEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$SyncEventsTableTableManager(
      $_db,
      $_db.syncEvents,
    ).filter((f) => f.eventId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.processedEvents.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProcessedEventsTableFilterComposer
    extends Composer<_$KhataDatabase, $ProcessedEventsTable> {
  $$ProcessedEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get processedAtUtcMicros => $composableBuilder(
    column: $table.processedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$SyncEventsTableFilterComposer get eventId {
    final $$SyncEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableFilterComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedEventsTableOrderingComposer
    extends Composer<_$KhataDatabase, $ProcessedEventsTable> {
  $$ProcessedEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get processedAtUtcMicros => $composableBuilder(
    column: $table.processedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$SyncEventsTableOrderingComposer get eventId {
    final $$SyncEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableOrderingComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedEventsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $ProcessedEventsTable> {
  $$ProcessedEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get processedAtUtcMicros => $composableBuilder(
    column: $table.processedAtUtcMicros,
    builder: (column) => column,
  );

  $$SyncEventsTableAnnotationComposer get eventId {
    final $$SyncEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProcessedEventsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $ProcessedEventsTable,
          ProcessedEventData,
          $$ProcessedEventsTableFilterComposer,
          $$ProcessedEventsTableOrderingComposer,
          $$ProcessedEventsTableAnnotationComposer,
          $$ProcessedEventsTableCreateCompanionBuilder,
          $$ProcessedEventsTableUpdateCompanionBuilder,
          (ProcessedEventData, $$ProcessedEventsTableReferences),
          ProcessedEventData,
          PrefetchHooks Function({bool eventId, bool shopId})
        > {
  $$ProcessedEventsTableTableManager(
    _$KhataDatabase db,
    $ProcessedEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProcessedEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProcessedEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProcessedEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> shopId = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int> processedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProcessedEventsCompanion(
                eventId: eventId,
                shopId: shopId,
                outcome: outcome,
                processedAtUtcMicros: processedAtUtcMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String shopId,
                Value<String> outcome = const Value.absent(),
                required int processedAtUtcMicros,
                Value<int> rowid = const Value.absent(),
              }) => ProcessedEventsCompanion.insert(
                eventId: eventId,
                shopId: shopId,
                outcome: outcome,
                processedAtUtcMicros: processedAtUtcMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProcessedEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable:
                                    $$ProcessedEventsTableReferences
                                        ._eventIdTable(db),
                                referencedColumn:
                                    $$ProcessedEventsTableReferences
                                        ._eventIdTable(db)
                                        .eventId,
                              )
                              as T;
                    }
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$ProcessedEventsTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$ProcessedEventsTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProcessedEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $ProcessedEventsTable,
      ProcessedEventData,
      $$ProcessedEventsTableFilterComposer,
      $$ProcessedEventsTableOrderingComposer,
      $$ProcessedEventsTableAnnotationComposer,
      $$ProcessedEventsTableCreateCompanionBuilder,
      $$ProcessedEventsTableUpdateCompanionBuilder,
      (ProcessedEventData, $$ProcessedEventsTableReferences),
      ProcessedEventData,
      PrefetchHooks Function({bool eventId, bool shopId})
    >;
typedef $$EventAttachmentsTableCreateCompanionBuilder =
    EventAttachmentsCompanion Function({
      required String eventId,
      required String attachmentId,
      required String contentType,
      required String sha256,
      required int byteLength,
      required String localPath,
      Value<int> rowid,
    });
typedef $$EventAttachmentsTableUpdateCompanionBuilder =
    EventAttachmentsCompanion Function({
      Value<String> eventId,
      Value<String> attachmentId,
      Value<String> contentType,
      Value<String> sha256,
      Value<int> byteLength,
      Value<String> localPath,
      Value<int> rowid,
    });

final class $$EventAttachmentsTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $EventAttachmentsTable,
          EventAttachmentData
        > {
  $$EventAttachmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SyncEventsTable _eventIdTable(_$KhataDatabase db) =>
      db.syncEvents.createAlias(
        $_aliasNameGenerator(
          db.eventAttachments.eventId,
          db.syncEvents.eventId,
        ),
      );

  $$SyncEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$SyncEventsTableTableManager(
      $_db,
      $_db.syncEvents,
    ).filter((f) => f.eventId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventAttachmentsTableFilterComposer
    extends Composer<_$KhataDatabase, $EventAttachmentsTable> {
  $$EventAttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  $$SyncEventsTableFilterComposer get eventId {
    final $$SyncEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableFilterComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventAttachmentsTableOrderingComposer
    extends Composer<_$KhataDatabase, $EventAttachmentsTable> {
  $$EventAttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  $$SyncEventsTableOrderingComposer get eventId {
    final $$SyncEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableOrderingComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventAttachmentsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $EventAttachmentsTable> {
  $$EventAttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get byteLength => $composableBuilder(
    column: $table.byteLength,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  $$SyncEventsTableAnnotationComposer get eventId {
    final $$SyncEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventAttachmentsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $EventAttachmentsTable,
          EventAttachmentData,
          $$EventAttachmentsTableFilterComposer,
          $$EventAttachmentsTableOrderingComposer,
          $$EventAttachmentsTableAnnotationComposer,
          $$EventAttachmentsTableCreateCompanionBuilder,
          $$EventAttachmentsTableUpdateCompanionBuilder,
          (EventAttachmentData, $$EventAttachmentsTableReferences),
          EventAttachmentData,
          PrefetchHooks Function({bool eventId})
        > {
  $$EventAttachmentsTableTableManager(
    _$KhataDatabase db,
    $EventAttachmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventAttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventAttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventAttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> attachmentId = const Value.absent(),
                Value<String> contentType = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> byteLength = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventAttachmentsCompanion(
                eventId: eventId,
                attachmentId: attachmentId,
                contentType: contentType,
                sha256: sha256,
                byteLength: byteLength,
                localPath: localPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String attachmentId,
                required String contentType,
                required String sha256,
                required int byteLength,
                required String localPath,
                Value<int> rowid = const Value.absent(),
              }) => EventAttachmentsCompanion.insert(
                eventId: eventId,
                attachmentId: attachmentId,
                contentType: contentType,
                sha256: sha256,
                byteLength: byteLength,
                localPath: localPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventAttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable:
                                    $$EventAttachmentsTableReferences
                                        ._eventIdTable(db),
                                referencedColumn:
                                    $$EventAttachmentsTableReferences
                                        ._eventIdTable(db)
                                        .eventId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventAttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $EventAttachmentsTable,
      EventAttachmentData,
      $$EventAttachmentsTableFilterComposer,
      $$EventAttachmentsTableOrderingComposer,
      $$EventAttachmentsTableAnnotationComposer,
      $$EventAttachmentsTableCreateCompanionBuilder,
      $$EventAttachmentsTableUpdateCompanionBuilder,
      (EventAttachmentData, $$EventAttachmentsTableReferences),
      EventAttachmentData,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$ShopEventBaselinesTableCreateCompanionBuilder =
    ShopEventBaselinesCompanion Function({
      required String shopId,
      required String baselineId,
      required String source,
      required int schemaVersion,
      required int createdAtUtcMicros,
      required String snapshotSha256,
      required int customerCount,
      required int entryCount,
      required String deviceSequenceVectorJson,
      Value<int> rowid,
    });
typedef $$ShopEventBaselinesTableUpdateCompanionBuilder =
    ShopEventBaselinesCompanion Function({
      Value<String> shopId,
      Value<String> baselineId,
      Value<String> source,
      Value<int> schemaVersion,
      Value<int> createdAtUtcMicros,
      Value<String> snapshotSha256,
      Value<int> customerCount,
      Value<int> entryCount,
      Value<String> deviceSequenceVectorJson,
      Value<int> rowid,
    });

final class $$ShopEventBaselinesTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $ShopEventBaselinesTable,
          ShopEventBaselineData
        > {
  $$ShopEventBaselinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.shopEventBaselines.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShopEventBaselinesTableFilterComposer
    extends Composer<_$KhataDatabase, $ShopEventBaselinesTable> {
  $$ShopEventBaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get baselineId => $composableBuilder(
    column: $table.baselineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotSha256 => $composableBuilder(
    column: $table.snapshotSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceSequenceVectorJson => $composableBuilder(
    column: $table.deviceSequenceVectorJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopEventBaselinesTableOrderingComposer
    extends Composer<_$KhataDatabase, $ShopEventBaselinesTable> {
  $$ShopEventBaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get baselineId => $composableBuilder(
    column: $table.baselineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotSha256 => $composableBuilder(
    column: $table.snapshotSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceSequenceVectorJson => $composableBuilder(
    column: $table.deviceSequenceVectorJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopEventBaselinesTableAnnotationComposer
    extends Composer<_$KhataDatabase, $ShopEventBaselinesTable> {
  $$ShopEventBaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get baselineId => $composableBuilder(
    column: $table.baselineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMicros => $composableBuilder(
    column: $table.createdAtUtcMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get snapshotSha256 => $composableBuilder(
    column: $table.snapshotSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get entryCount => $composableBuilder(
    column: $table.entryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceSequenceVectorJson => $composableBuilder(
    column: $table.deviceSequenceVectorJson,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopEventBaselinesTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $ShopEventBaselinesTable,
          ShopEventBaselineData,
          $$ShopEventBaselinesTableFilterComposer,
          $$ShopEventBaselinesTableOrderingComposer,
          $$ShopEventBaselinesTableAnnotationComposer,
          $$ShopEventBaselinesTableCreateCompanionBuilder,
          $$ShopEventBaselinesTableUpdateCompanionBuilder,
          (ShopEventBaselineData, $$ShopEventBaselinesTableReferences),
          ShopEventBaselineData,
          PrefetchHooks Function({bool shopId})
        > {
  $$ShopEventBaselinesTableTableManager(
    _$KhataDatabase db,
    $ShopEventBaselinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopEventBaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopEventBaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopEventBaselinesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> baselineId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> createdAtUtcMicros = const Value.absent(),
                Value<String> snapshotSha256 = const Value.absent(),
                Value<int> customerCount = const Value.absent(),
                Value<int> entryCount = const Value.absent(),
                Value<String> deviceSequenceVectorJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopEventBaselinesCompanion(
                shopId: shopId,
                baselineId: baselineId,
                source: source,
                schemaVersion: schemaVersion,
                createdAtUtcMicros: createdAtUtcMicros,
                snapshotSha256: snapshotSha256,
                customerCount: customerCount,
                entryCount: entryCount,
                deviceSequenceVectorJson: deviceSequenceVectorJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String baselineId,
                required String source,
                required int schemaVersion,
                required int createdAtUtcMicros,
                required String snapshotSha256,
                required int customerCount,
                required int entryCount,
                required String deviceSequenceVectorJson,
                Value<int> rowid = const Value.absent(),
              }) => ShopEventBaselinesCompanion.insert(
                shopId: shopId,
                baselineId: baselineId,
                source: source,
                schemaVersion: schemaVersion,
                createdAtUtcMicros: createdAtUtcMicros,
                snapshotSha256: snapshotSha256,
                customerCount: customerCount,
                entryCount: entryCount,
                deviceSequenceVectorJson: deviceSequenceVectorJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ShopEventBaselinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$ShopEventBaselinesTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$ShopEventBaselinesTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShopEventBaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $ShopEventBaselinesTable,
      ShopEventBaselineData,
      $$ShopEventBaselinesTableFilterComposer,
      $$ShopEventBaselinesTableOrderingComposer,
      $$ShopEventBaselinesTableAnnotationComposer,
      $$ShopEventBaselinesTableCreateCompanionBuilder,
      $$ShopEventBaselinesTableUpdateCompanionBuilder,
      (ShopEventBaselineData, $$ShopEventBaselinesTableReferences),
      ShopEventBaselineData,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$ShopSyncSnapshotStatesTableCreateCompanionBuilder =
    ShopSyncSnapshotStatesCompanion Function({
      required String shopId,
      required String snapshotId,
      required int generation,
      required int appliedAtUtcMicros,
      Value<int> rowid,
    });
typedef $$ShopSyncSnapshotStatesTableUpdateCompanionBuilder =
    ShopSyncSnapshotStatesCompanion Function({
      Value<String> shopId,
      Value<String> snapshotId,
      Value<int> generation,
      Value<int> appliedAtUtcMicros,
      Value<int> rowid,
    });

final class $$ShopSyncSnapshotStatesTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $ShopSyncSnapshotStatesTable,
          ShopSyncSnapshotState
        > {
  $$ShopSyncSnapshotStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.shopSyncSnapshotStates.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShopSyncSnapshotStatesTableFilterComposer
    extends Composer<_$KhataDatabase, $ShopSyncSnapshotStatesTable> {
  $$ShopSyncSnapshotStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get snapshotId => $composableBuilder(
    column: $table.snapshotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appliedAtUtcMicros => $composableBuilder(
    column: $table.appliedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopSyncSnapshotStatesTableOrderingComposer
    extends Composer<_$KhataDatabase, $ShopSyncSnapshotStatesTable> {
  $$ShopSyncSnapshotStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get snapshotId => $composableBuilder(
    column: $table.snapshotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appliedAtUtcMicros => $composableBuilder(
    column: $table.appliedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopSyncSnapshotStatesTableAnnotationComposer
    extends Composer<_$KhataDatabase, $ShopSyncSnapshotStatesTable> {
  $$ShopSyncSnapshotStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get snapshotId => $composableBuilder(
    column: $table.snapshotId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appliedAtUtcMicros => $composableBuilder(
    column: $table.appliedAtUtcMicros,
    builder: (column) => column,
  );

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShopSyncSnapshotStatesTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $ShopSyncSnapshotStatesTable,
          ShopSyncSnapshotState,
          $$ShopSyncSnapshotStatesTableFilterComposer,
          $$ShopSyncSnapshotStatesTableOrderingComposer,
          $$ShopSyncSnapshotStatesTableAnnotationComposer,
          $$ShopSyncSnapshotStatesTableCreateCompanionBuilder,
          $$ShopSyncSnapshotStatesTableUpdateCompanionBuilder,
          (ShopSyncSnapshotState, $$ShopSyncSnapshotStatesTableReferences),
          ShopSyncSnapshotState,
          PrefetchHooks Function({bool shopId})
        > {
  $$ShopSyncSnapshotStatesTableTableManager(
    _$KhataDatabase db,
    $ShopSyncSnapshotStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopSyncSnapshotStatesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ShopSyncSnapshotStatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ShopSyncSnapshotStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> snapshotId = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<int> appliedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShopSyncSnapshotStatesCompanion(
                shopId: shopId,
                snapshotId: snapshotId,
                generation: generation,
                appliedAtUtcMicros: appliedAtUtcMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String snapshotId,
                required int generation,
                required int appliedAtUtcMicros,
                Value<int> rowid = const Value.absent(),
              }) => ShopSyncSnapshotStatesCompanion.insert(
                shopId: shopId,
                snapshotId: snapshotId,
                generation: generation,
                appliedAtUtcMicros: appliedAtUtcMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ShopSyncSnapshotStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$ShopSyncSnapshotStatesTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$ShopSyncSnapshotStatesTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShopSyncSnapshotStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $ShopSyncSnapshotStatesTable,
      ShopSyncSnapshotState,
      $$ShopSyncSnapshotStatesTableFilterComposer,
      $$ShopSyncSnapshotStatesTableOrderingComposer,
      $$ShopSyncSnapshotStatesTableAnnotationComposer,
      $$ShopSyncSnapshotStatesTableCreateCompanionBuilder,
      $$ShopSyncSnapshotStatesTableUpdateCompanionBuilder,
      (ShopSyncSnapshotState, $$ShopSyncSnapshotStatesTableReferences),
      ShopSyncSnapshotState,
      PrefetchHooks Function({bool shopId})
    >;
typedef $$EventEntityHeadsTableCreateCompanionBuilder =
    EventEntityHeadsCompanion Function({
      required String shopId,
      required String entityType,
      required String entityId,
      required String deviceId,
      required int sequence,
      required String eventId,
      Value<int> rowid,
    });
typedef $$EventEntityHeadsTableUpdateCompanionBuilder =
    EventEntityHeadsCompanion Function({
      Value<String> shopId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> deviceId,
      Value<int> sequence,
      Value<String> eventId,
      Value<int> rowid,
    });

final class $$EventEntityHeadsTableReferences
    extends
        BaseReferences<
          _$KhataDatabase,
          $EventEntityHeadsTable,
          EventEntityHeadData
        > {
  $$EventEntityHeadsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ShopsTable _shopIdTable(_$KhataDatabase db) => db.shops.createAlias(
    $_aliasNameGenerator(db.eventEntityHeads.shopId, db.shops.id),
  );

  $$ShopsTableProcessedTableManager get shopId {
    final $_column = $_itemColumn<String>('shop_id')!;

    final manager = $$ShopsTableTableManager(
      $_db,
      $_db.shops,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shopIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SyncEventsTable _eventIdTable(_$KhataDatabase db) =>
      db.syncEvents.createAlias(
        $_aliasNameGenerator(
          db.eventEntityHeads.eventId,
          db.syncEvents.eventId,
        ),
      );

  $$SyncEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$SyncEventsTableTableManager(
      $_db,
      $_db.syncEvents,
    ).filter((f) => f.eventId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventEntityHeadsTableFilterComposer
    extends Composer<_$KhataDatabase, $EventEntityHeadsTable> {
  $$EventEntityHeadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  $$ShopsTableFilterComposer get shopId {
    final $$ShopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableFilterComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SyncEventsTableFilterComposer get eventId {
    final $$SyncEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableFilterComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventEntityHeadsTableOrderingComposer
    extends Composer<_$KhataDatabase, $EventEntityHeadsTable> {
  $$EventEntityHeadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  $$ShopsTableOrderingComposer get shopId {
    final $$ShopsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableOrderingComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SyncEventsTableOrderingComposer get eventId {
    final $$SyncEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableOrderingComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventEntityHeadsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $EventEntityHeadsTable> {
  $$EventEntityHeadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  $$ShopsTableAnnotationComposer get shopId {
    final $$ShopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shopId,
      referencedTable: $db.shops,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShopsTableAnnotationComposer(
            $db: $db,
            $table: $db.shops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SyncEventsTableAnnotationComposer get eventId {
    final $$SyncEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.syncEvents,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.syncEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventEntityHeadsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $EventEntityHeadsTable,
          EventEntityHeadData,
          $$EventEntityHeadsTableFilterComposer,
          $$EventEntityHeadsTableOrderingComposer,
          $$EventEntityHeadsTableAnnotationComposer,
          $$EventEntityHeadsTableCreateCompanionBuilder,
          $$EventEntityHeadsTableUpdateCompanionBuilder,
          (EventEntityHeadData, $$EventEntityHeadsTableReferences),
          EventEntityHeadData,
          PrefetchHooks Function({bool shopId, bool eventId})
        > {
  $$EventEntityHeadsTableTableManager(
    _$KhataDatabase db,
    $EventEntityHeadsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventEntityHeadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventEntityHeadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventEntityHeadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shopId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventEntityHeadsCompanion(
                shopId: shopId,
                entityType: entityType,
                entityId: entityId,
                deviceId: deviceId,
                sequence: sequence,
                eventId: eventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shopId,
                required String entityType,
                required String entityId,
                required String deviceId,
                required int sequence,
                required String eventId,
                Value<int> rowid = const Value.absent(),
              }) => EventEntityHeadsCompanion.insert(
                shopId: shopId,
                entityType: entityType,
                entityId: entityId,
                deviceId: deviceId,
                sequence: sequence,
                eventId: eventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventEntityHeadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shopId = false, eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shopId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.shopId,
                                referencedTable:
                                    $$EventEntityHeadsTableReferences
                                        ._shopIdTable(db),
                                referencedColumn:
                                    $$EventEntityHeadsTableReferences
                                        ._shopIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (eventId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.eventId,
                                referencedTable:
                                    $$EventEntityHeadsTableReferences
                                        ._eventIdTable(db),
                                referencedColumn:
                                    $$EventEntityHeadsTableReferences
                                        ._eventIdTable(db)
                                        .eventId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventEntityHeadsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $EventEntityHeadsTable,
      EventEntityHeadData,
      $$EventEntityHeadsTableFilterComposer,
      $$EventEntityHeadsTableOrderingComposer,
      $$EventEntityHeadsTableAnnotationComposer,
      $$EventEntityHeadsTableCreateCompanionBuilder,
      $$EventEntityHeadsTableUpdateCompanionBuilder,
      (EventEntityHeadData, $$EventEntityHeadsTableReferences),
      EventEntityHeadData,
      PrefetchHooks Function({bool shopId, bool eventId})
    >;
typedef $$QuarantinedEventsTableCreateCompanionBuilder =
    QuarantinedEventsCompanion Function({
      required String quarantineId,
      Value<String?> shopId,
      Value<String?> sourceEventId,
      required String reasonCode,
      required String rawJson,
      required int receivedAtUtcMicros,
      Value<int> rowid,
    });
typedef $$QuarantinedEventsTableUpdateCompanionBuilder =
    QuarantinedEventsCompanion Function({
      Value<String> quarantineId,
      Value<String?> shopId,
      Value<String?> sourceEventId,
      Value<String> reasonCode,
      Value<String> rawJson,
      Value<int> receivedAtUtcMicros,
      Value<int> rowid,
    });

class $$QuarantinedEventsTableFilterComposer
    extends Composer<_$KhataDatabase, $QuarantinedEventsTable> {
  $$QuarantinedEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get quarantineId => $composableBuilder(
    column: $table.quarantineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAtUtcMicros => $composableBuilder(
    column: $table.receivedAtUtcMicros,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuarantinedEventsTableOrderingComposer
    extends Composer<_$KhataDatabase, $QuarantinedEventsTable> {
  $$QuarantinedEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get quarantineId => $composableBuilder(
    column: $table.quarantineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopId => $composableBuilder(
    column: $table.shopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAtUtcMicros => $composableBuilder(
    column: $table.receivedAtUtcMicros,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuarantinedEventsTableAnnotationComposer
    extends Composer<_$KhataDatabase, $QuarantinedEventsTable> {
  $$QuarantinedEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get quarantineId => $composableBuilder(
    column: $table.quarantineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shopId =>
      $composableBuilder(column: $table.shopId, builder: (column) => column);

  GeneratedColumn<String> get sourceEventId => $composableBuilder(
    column: $table.sourceEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reasonCode => $composableBuilder(
    column: $table.reasonCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);

  GeneratedColumn<int> get receivedAtUtcMicros => $composableBuilder(
    column: $table.receivedAtUtcMicros,
    builder: (column) => column,
  );
}

class $$QuarantinedEventsTableTableManager
    extends
        RootTableManager<
          _$KhataDatabase,
          $QuarantinedEventsTable,
          QuarantinedEventData,
          $$QuarantinedEventsTableFilterComposer,
          $$QuarantinedEventsTableOrderingComposer,
          $$QuarantinedEventsTableAnnotationComposer,
          $$QuarantinedEventsTableCreateCompanionBuilder,
          $$QuarantinedEventsTableUpdateCompanionBuilder,
          (
            QuarantinedEventData,
            BaseReferences<
              _$KhataDatabase,
              $QuarantinedEventsTable,
              QuarantinedEventData
            >,
          ),
          QuarantinedEventData,
          PrefetchHooks Function()
        > {
  $$QuarantinedEventsTableTableManager(
    _$KhataDatabase db,
    $QuarantinedEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuarantinedEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuarantinedEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuarantinedEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> quarantineId = const Value.absent(),
                Value<String?> shopId = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                Value<String> reasonCode = const Value.absent(),
                Value<String> rawJson = const Value.absent(),
                Value<int> receivedAtUtcMicros = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuarantinedEventsCompanion(
                quarantineId: quarantineId,
                shopId: shopId,
                sourceEventId: sourceEventId,
                reasonCode: reasonCode,
                rawJson: rawJson,
                receivedAtUtcMicros: receivedAtUtcMicros,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String quarantineId,
                Value<String?> shopId = const Value.absent(),
                Value<String?> sourceEventId = const Value.absent(),
                required String reasonCode,
                required String rawJson,
                required int receivedAtUtcMicros,
                Value<int> rowid = const Value.absent(),
              }) => QuarantinedEventsCompanion.insert(
                quarantineId: quarantineId,
                shopId: shopId,
                sourceEventId: sourceEventId,
                reasonCode: reasonCode,
                rawJson: rawJson,
                receivedAtUtcMicros: receivedAtUtcMicros,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuarantinedEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$KhataDatabase,
      $QuarantinedEventsTable,
      QuarantinedEventData,
      $$QuarantinedEventsTableFilterComposer,
      $$QuarantinedEventsTableOrderingComposer,
      $$QuarantinedEventsTableAnnotationComposer,
      $$QuarantinedEventsTableCreateCompanionBuilder,
      $$QuarantinedEventsTableUpdateCompanionBuilder,
      (
        QuarantinedEventData,
        BaseReferences<
          _$KhataDatabase,
          $QuarantinedEventsTable,
          QuarantinedEventData
        >,
      ),
      QuarantinedEventData,
      PrefetchHooks Function()
    >;

class $KhataDatabaseManager {
  final _$KhataDatabase _db;
  $KhataDatabaseManager(this._db);
  $$ShopsTableTableManager get shops =>
      $$ShopsTableTableManager(_db, _db.shops);
  $$CachedShopMembershipsTableTableManager get cachedShopMemberships =>
      $$CachedShopMembershipsTableTableManager(_db, _db.cachedShopMemberships);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$BootstrapProgressTableTableManager get bootstrapProgress =>
      $$BootstrapProgressTableTableManager(_db, _db.bootstrapProgress);
  $$LocalDeviceIdentitiesTableTableManager get localDeviceIdentities =>
      $$LocalDeviceIdentitiesTableTableManager(_db, _db.localDeviceIdentities);
  $$DeviceSequencesTableTableManager get deviceSequences =>
      $$DeviceSequencesTableTableManager(_db, _db.deviceSequences);
  $$SyncEventsTableTableManager get syncEvents =>
      $$SyncEventsTableTableManager(_db, _db.syncEvents);
  $$SyncEventOutboxTableTableManager get syncEventOutbox =>
      $$SyncEventOutboxTableTableManager(_db, _db.syncEventOutbox);
  $$ProcessedEventsTableTableManager get processedEvents =>
      $$ProcessedEventsTableTableManager(_db, _db.processedEvents);
  $$EventAttachmentsTableTableManager get eventAttachments =>
      $$EventAttachmentsTableTableManager(_db, _db.eventAttachments);
  $$ShopEventBaselinesTableTableManager get shopEventBaselines =>
      $$ShopEventBaselinesTableTableManager(_db, _db.shopEventBaselines);
  $$ShopSyncSnapshotStatesTableTableManager get shopSyncSnapshotStates =>
      $$ShopSyncSnapshotStatesTableTableManager(
        _db,
        _db.shopSyncSnapshotStates,
      );
  $$EventEntityHeadsTableTableManager get eventEntityHeads =>
      $$EventEntityHeadsTableTableManager(_db, _db.eventEntityHeads);
  $$QuarantinedEventsTableTableManager get quarantinedEvents =>
      $$QuarantinedEventsTableTableManager(_db, _db.quarantinedEvents);
}
