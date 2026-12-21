// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $StopTypesTable extends StopTypes
    with TableInfo<$StopTypesTable, StopTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('custom'),
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta(
    'builtIn',
  );
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#2E7D32'),
  );
  static const VerificationMeta _defaultOrderPinMeta = const VerificationMeta(
    'defaultOrderPin',
  );
  @override
  late final GeneratedColumn<String> defaultOrderPin = GeneratedColumn<String>(
    'default_order_pin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _defaultDwellSecondsMeta =
      const VerificationMeta('defaultDwellSeconds');
  @override
  late final GeneratedColumn<int> defaultDwellSeconds = GeneratedColumn<int>(
    'default_dwell_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultWindowStartMeta =
      const VerificationMeta('defaultWindowStart');
  @override
  late final GeneratedColumn<String> defaultWindowStart =
      GeneratedColumn<String>(
        'default_window_start',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultWindowEndMeta = const VerificationMeta(
    'defaultWindowEnd',
  );
  @override
  late final GeneratedColumn<String> defaultWindowEnd = GeneratedColumn<String>(
    'default_window_end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    updatedAt,
    name,
    kind,
    builtIn,
    color,
    defaultOrderPin,
    defaultDwellSeconds,
    defaultWindowStart,
    defaultWindowEnd,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stop_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('built_in')) {
      context.handle(
        _builtInMeta,
        builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('default_order_pin')) {
      context.handle(
        _defaultOrderPinMeta,
        defaultOrderPin.isAcceptableOrUnknown(
          data['default_order_pin']!,
          _defaultOrderPinMeta,
        ),
      );
    }
    if (data.containsKey('default_dwell_seconds')) {
      context.handle(
        _defaultDwellSecondsMeta,
        defaultDwellSeconds.isAcceptableOrUnknown(
          data['default_dwell_seconds']!,
          _defaultDwellSecondsMeta,
        ),
      );
    }
    if (data.containsKey('default_window_start')) {
      context.handle(
        _defaultWindowStartMeta,
        defaultWindowStart.isAcceptableOrUnknown(
          data['default_window_start']!,
          _defaultWindowStartMeta,
        ),
      );
    }
    if (data.containsKey('default_window_end')) {
      context.handle(
        _defaultWindowEndMeta,
        defaultWindowEnd.isAcceptableOrUnknown(
          data['default_window_end']!,
          _defaultWindowEndMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StopTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      builtIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}built_in'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      defaultOrderPin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_order_pin'],
      )!,
      defaultDwellSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_dwell_seconds'],
      ),
      defaultWindowStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_window_start'],
      ),
      defaultWindowEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_window_end'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $StopTypesTable createAlias(String alias) {
    return $StopTypesTable(attachedDatabase, alias);
  }
}

class StopTypeRow extends DataClass implements Insertable<StopTypeRow> {
  final String id;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String kind;
  final bool builtIn;
  final String color;
  final String defaultOrderPin;
  final int? defaultDwellSeconds;
  final String? defaultWindowStart;
  final String? defaultWindowEnd;
  final int sortOrder;
  const StopTypeRow({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.kind,
    required this.builtIn,
    required this.color,
    required this.defaultOrderPin,
    this.defaultDwellSeconds,
    this.defaultWindowStart,
    this.defaultWindowEnd,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['built_in'] = Variable<bool>(builtIn);
    map['color'] = Variable<String>(color);
    map['default_order_pin'] = Variable<String>(defaultOrderPin);
    if (!nullToAbsent || defaultDwellSeconds != null) {
      map['default_dwell_seconds'] = Variable<int>(defaultDwellSeconds);
    }
    if (!nullToAbsent || defaultWindowStart != null) {
      map['default_window_start'] = Variable<String>(defaultWindowStart);
    }
    if (!nullToAbsent || defaultWindowEnd != null) {
      map['default_window_end'] = Variable<String>(defaultWindowEnd);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  StopTypesCompanion toCompanion(bool nullToAbsent) {
    return StopTypesCompanion(
      id: Value(id),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      kind: Value(kind),
      builtIn: Value(builtIn),
      color: Value(color),
      defaultOrderPin: Value(defaultOrderPin),
      defaultDwellSeconds: defaultDwellSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultDwellSeconds),
      defaultWindowStart: defaultWindowStart == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultWindowStart),
      defaultWindowEnd: defaultWindowEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultWindowEnd),
      sortOrder: Value(sortOrder),
    );
  }

  factory StopTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopTypeRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      color: serializer.fromJson<String>(json['color']),
      defaultOrderPin: serializer.fromJson<String>(json['defaultOrderPin']),
      defaultDwellSeconds: serializer.fromJson<int?>(
        json['defaultDwellSeconds'],
      ),
      defaultWindowStart: serializer.fromJson<String?>(
        json['defaultWindowStart'],
      ),
      defaultWindowEnd: serializer.fromJson<String?>(json['defaultWindowEnd']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'builtIn': serializer.toJson<bool>(builtIn),
      'color': serializer.toJson<String>(color),
      'defaultOrderPin': serializer.toJson<String>(defaultOrderPin),
      'defaultDwellSeconds': serializer.toJson<int?>(defaultDwellSeconds),
      'defaultWindowStart': serializer.toJson<String?>(defaultWindowStart),
      'defaultWindowEnd': serializer.toJson<String?>(defaultWindowEnd),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  StopTypeRow copyWith({
    String? id,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? kind,
    bool? builtIn,
    String? color,
    String? defaultOrderPin,
    Value<int?> defaultDwellSeconds = const Value.absent(),
    Value<String?> defaultWindowStart = const Value.absent(),
    Value<String?> defaultWindowEnd = const Value.absent(),
    int? sortOrder,
  }) => StopTypeRow(
    id: id ?? this.id,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    builtIn: builtIn ?? this.builtIn,
    color: color ?? this.color,
    defaultOrderPin: defaultOrderPin ?? this.defaultOrderPin,
    defaultDwellSeconds: defaultDwellSeconds.present
        ? defaultDwellSeconds.value
        : this.defaultDwellSeconds,
    defaultWindowStart: defaultWindowStart.present
        ? defaultWindowStart.value
        : this.defaultWindowStart,
    defaultWindowEnd: defaultWindowEnd.present
        ? defaultWindowEnd.value
        : this.defaultWindowEnd,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  StopTypeRow copyWithCompanion(StopTypesCompanion data) {
    return StopTypeRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      color: data.color.present ? data.color.value : this.color,
      defaultOrderPin: data.defaultOrderPin.present
          ? data.defaultOrderPin.value
          : this.defaultOrderPin,
      defaultDwellSeconds: data.defaultDwellSeconds.present
          ? data.defaultDwellSeconds.value
          : this.defaultDwellSeconds,
      defaultWindowStart: data.defaultWindowStart.present
          ? data.defaultWindowStart.value
          : this.defaultWindowStart,
      defaultWindowEnd: data.defaultWindowEnd.present
          ? data.defaultWindowEnd.value
          : this.defaultWindowEnd,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopTypeRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('builtIn: $builtIn, ')
          ..write('color: $color, ')
          ..write('defaultOrderPin: $defaultOrderPin, ')
          ..write('defaultDwellSeconds: $defaultDwellSeconds, ')
          ..write('defaultWindowStart: $defaultWindowStart, ')
          ..write('defaultWindowEnd: $defaultWindowEnd, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    version,
    createdAt,
    updatedAt,
    name,
    kind,
    builtIn,
    color,
    defaultOrderPin,
    defaultDwellSeconds,
    defaultWindowStart,
    defaultWindowEnd,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopTypeRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.builtIn == this.builtIn &&
          other.color == this.color &&
          other.defaultOrderPin == this.defaultOrderPin &&
          other.defaultDwellSeconds == this.defaultDwellSeconds &&
          other.defaultWindowStart == this.defaultWindowStart &&
          other.defaultWindowEnd == this.defaultWindowEnd &&
          other.sortOrder == this.sortOrder);
}

class StopTypesCompanion extends UpdateCompanion<StopTypeRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> kind;
  final Value<bool> builtIn;
  final Value<String> color;
  final Value<String> defaultOrderPin;
  final Value<int?> defaultDwellSeconds;
  final Value<String?> defaultWindowStart;
  final Value<String?> defaultWindowEnd;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const StopTypesCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.color = const Value.absent(),
    this.defaultOrderPin = const Value.absent(),
    this.defaultDwellSeconds = const Value.absent(),
    this.defaultWindowStart = const Value.absent(),
    this.defaultWindowEnd = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StopTypesCompanion.insert({
    required String id,
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    this.kind = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.color = const Value.absent(),
    this.defaultOrderPin = const Value.absent(),
    this.defaultDwellSeconds = const Value.absent(),
    this.defaultWindowStart = const Value.absent(),
    this.defaultWindowEnd = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name);
  static Insertable<StopTypeRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<bool>? builtIn,
    Expression<String>? color,
    Expression<String>? defaultOrderPin,
    Expression<int>? defaultDwellSeconds,
    Expression<String>? defaultWindowStart,
    Expression<String>? defaultWindowEnd,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (builtIn != null) 'built_in': builtIn,
      if (color != null) 'color': color,
      if (defaultOrderPin != null) 'default_order_pin': defaultOrderPin,
      if (defaultDwellSeconds != null)
        'default_dwell_seconds': defaultDwellSeconds,
      if (defaultWindowStart != null)
        'default_window_start': defaultWindowStart,
      if (defaultWindowEnd != null) 'default_window_end': defaultWindowEnd,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StopTypesCompanion copyWith({
    Value<String>? id,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? kind,
    Value<bool>? builtIn,
    Value<String>? color,
    Value<String>? defaultOrderPin,
    Value<int?>? defaultDwellSeconds,
    Value<String?>? defaultWindowStart,
    Value<String?>? defaultWindowEnd,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return StopTypesCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      builtIn: builtIn ?? this.builtIn,
      color: color ?? this.color,
      defaultOrderPin: defaultOrderPin ?? this.defaultOrderPin,
      defaultDwellSeconds: defaultDwellSeconds ?? this.defaultDwellSeconds,
      defaultWindowStart: defaultWindowStart ?? this.defaultWindowStart,
      defaultWindowEnd: defaultWindowEnd ?? this.defaultWindowEnd,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (defaultOrderPin.present) {
      map['default_order_pin'] = Variable<String>(defaultOrderPin.value);
    }
    if (defaultDwellSeconds.present) {
      map['default_dwell_seconds'] = Variable<int>(defaultDwellSeconds.value);
    }
    if (defaultWindowStart.present) {
      map['default_window_start'] = Variable<String>(defaultWindowStart.value);
    }
    if (defaultWindowEnd.present) {
      map['default_window_end'] = Variable<String>(defaultWindowEnd.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopTypesCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('builtIn: $builtIn, ')
          ..write('color: $color, ')
          ..write('defaultOrderPin: $defaultOrderPin, ')
          ..write('defaultDwellSeconds: $defaultDwellSeconds, ')
          ..write('defaultWindowStart: $defaultWindowStart, ')
          ..write('defaultWindowEnd: $defaultWindowEnd, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutesTable extends Routes with TableInfo<$RoutesTable, RouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _routeDateMeta = const VerificationMeta(
    'routeDate',
  );
  @override
  late final GeneratedColumn<String> routeDate = GeneratedColumn<String>(
    'route_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('planning'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startModeMeta = const VerificationMeta(
    'startMode',
  );
  @override
  late final GeneratedColumn<String> startMode = GeneratedColumn<String>(
    'start_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gps'),
  );
  static const VerificationMeta _startLatMeta = const VerificationMeta(
    'startLat',
  );
  @override
  late final GeneratedColumn<double> startLat = GeneratedColumn<double>(
    'start_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startLngMeta = const VerificationMeta(
    'startLng',
  );
  @override
  late final GeneratedColumn<double> startLng = GeneratedColumn<double>(
    'start_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startAddressMeta = const VerificationMeta(
    'startAddress',
  );
  @override
  late final GeneratedColumn<String> startAddress = GeneratedColumn<String>(
    'start_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endModeMeta = const VerificationMeta(
    'endMode',
  );
  @override
  late final GeneratedColumn<String> endMode = GeneratedColumn<String>(
    'end_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _endLatMeta = const VerificationMeta('endLat');
  @override
  late final GeneratedColumn<double> endLat = GeneratedColumn<double>(
    'end_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endLngMeta = const VerificationMeta('endLng');
  @override
  late final GeneratedColumn<double> endLng = GeneratedColumn<double>(
    'end_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endAddressMeta = const VerificationMeta(
    'endAddress',
  );
  @override
  late final GeneratedColumn<String> endAddress = GeneratedColumn<String>(
    'end_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<String> startTime = GeneratedColumn<String>(
    'start_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _breaksMeta = const VerificationMeta('breaks');
  @override
  late final GeneratedColumn<String> breaks = GeneratedColumn<String>(
    'breaks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _zonesMeta = const VerificationMeta('zones');
  @override
  late final GeneratedColumn<String> zones = GeneratedColumn<String>(
    'zones',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _orderModeMeta = const VerificationMeta(
    'orderMode',
  );
  @override
  late final GeneratedColumn<String> orderMode = GeneratedColumn<String>(
    'order_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _optimizedAtMeta = const VerificationMeta(
    'optimizedAt',
  );
  @override
  late final GeneratedColumn<String> optimizedAt = GeneratedColumn<String>(
    'optimized_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultDwellSecondsMeta =
      const VerificationMeta('defaultDwellSeconds');
  @override
  late final GeneratedColumn<int> defaultDwellSeconds = GeneratedColumn<int>(
    'default_dwell_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _planMetersMeta = const VerificationMeta(
    'planMeters',
  );
  @override
  late final GeneratedColumn<int> planMeters = GeneratedColumn<int>(
    'plan_meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planDriveSecondsMeta = const VerificationMeta(
    'planDriveSeconds',
  );
  @override
  late final GeneratedColumn<int> planDriveSeconds = GeneratedColumn<int>(
    'plan_drive_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planEstimatedMeta = const VerificationMeta(
    'planEstimated',
  );
  @override
  late final GeneratedColumn<bool> planEstimated = GeneratedColumn<bool>(
    'plan_estimated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("plan_estimated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceRouteIdMeta = const VerificationMeta(
    'sourceRouteId',
  );
  @override
  late final GeneratedColumn<String> sourceRouteId = GeneratedColumn<String>(
    'source_route_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    updatedAt,
    name,
    routeDate,
    status,
    notes,
    startMode,
    startLat,
    startLng,
    startAddress,
    endMode,
    endLat,
    endLng,
    endAddress,
    startTime,
    breaks,
    zones,
    orderMode,
    optimizedAt,
    defaultDwellSeconds,
    planMeters,
    planDriveSeconds,
    planEstimated,
    sourceRouteId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RouteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('route_date')) {
      context.handle(
        _routeDateMeta,
        routeDate.isAcceptableOrUnknown(data['route_date']!, _routeDateMeta),
      );
    } else if (isInserting) {
      context.missing(_routeDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('start_mode')) {
      context.handle(
        _startModeMeta,
        startMode.isAcceptableOrUnknown(data['start_mode']!, _startModeMeta),
      );
    }
    if (data.containsKey('start_lat')) {
      context.handle(
        _startLatMeta,
        startLat.isAcceptableOrUnknown(data['start_lat']!, _startLatMeta),
      );
    }
    if (data.containsKey('start_lng')) {
      context.handle(
        _startLngMeta,
        startLng.isAcceptableOrUnknown(data['start_lng']!, _startLngMeta),
      );
    }
    if (data.containsKey('start_address')) {
      context.handle(
        _startAddressMeta,
        startAddress.isAcceptableOrUnknown(
          data['start_address']!,
          _startAddressMeta,
        ),
      );
    }
    if (data.containsKey('end_mode')) {
      context.handle(
        _endModeMeta,
        endMode.isAcceptableOrUnknown(data['end_mode']!, _endModeMeta),
      );
    }
    if (data.containsKey('end_lat')) {
      context.handle(
        _endLatMeta,
        endLat.isAcceptableOrUnknown(data['end_lat']!, _endLatMeta),
      );
    }
    if (data.containsKey('end_lng')) {
      context.handle(
        _endLngMeta,
        endLng.isAcceptableOrUnknown(data['end_lng']!, _endLngMeta),
      );
    }
    if (data.containsKey('end_address')) {
      context.handle(
        _endAddressMeta,
        endAddress.isAcceptableOrUnknown(data['end_address']!, _endAddressMeta),
      );
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    }
    if (data.containsKey('breaks')) {
      context.handle(
        _breaksMeta,
        breaks.isAcceptableOrUnknown(data['breaks']!, _breaksMeta),
      );
    }
    if (data.containsKey('zones')) {
      context.handle(
        _zonesMeta,
        zones.isAcceptableOrUnknown(data['zones']!, _zonesMeta),
      );
    }
    if (data.containsKey('order_mode')) {
      context.handle(
        _orderModeMeta,
        orderMode.isAcceptableOrUnknown(data['order_mode']!, _orderModeMeta),
      );
    }
    if (data.containsKey('optimized_at')) {
      context.handle(
        _optimizedAtMeta,
        optimizedAt.isAcceptableOrUnknown(
          data['optimized_at']!,
          _optimizedAtMeta,
        ),
      );
    }
    if (data.containsKey('default_dwell_seconds')) {
      context.handle(
        _defaultDwellSecondsMeta,
        defaultDwellSeconds.isAcceptableOrUnknown(
          data['default_dwell_seconds']!,
          _defaultDwellSecondsMeta,
        ),
      );
    }
    if (data.containsKey('plan_meters')) {
      context.handle(
        _planMetersMeta,
        planMeters.isAcceptableOrUnknown(data['plan_meters']!, _planMetersMeta),
      );
    }
    if (data.containsKey('plan_drive_seconds')) {
      context.handle(
        _planDriveSecondsMeta,
        planDriveSeconds.isAcceptableOrUnknown(
          data['plan_drive_seconds']!,
          _planDriveSecondsMeta,
        ),
      );
    }
    if (data.containsKey('plan_estimated')) {
      context.handle(
        _planEstimatedMeta,
        planEstimated.isAcceptableOrUnknown(
          data['plan_estimated']!,
          _planEstimatedMeta,
        ),
      );
    }
    if (data.containsKey('source_route_id')) {
      context.handle(
        _sourceRouteIdMeta,
        sourceRouteId.isAcceptableOrUnknown(
          data['source_route_id']!,
          _sourceRouteIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      routeDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      startMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_mode'],
      )!,
      startLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lat'],
      ),
      startLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_lng'],
      ),
      startAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_address'],
      ),
      endMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_mode'],
      )!,
      endLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lat'],
      ),
      endLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_lng'],
      ),
      endAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_address'],
      ),
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time'],
      ),
      breaks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breaks'],
      )!,
      zones: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zones'],
      )!,
      orderMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_mode'],
      )!,
      optimizedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}optimized_at'],
      ),
      defaultDwellSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_dwell_seconds'],
      )!,
      planMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_meters'],
      ),
      planDriveSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_drive_seconds'],
      ),
      planEstimated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}plan_estimated'],
      )!,
      sourceRouteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_route_id'],
      ),
    );
  }

  @override
  $RoutesTable createAlias(String alias) {
    return $RoutesTable(attachedDatabase, alias);
  }
}

class RouteRow extends DataClass implements Insertable<RouteRow> {
  final String id;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String routeDate;
  final String status;
  final String notes;
  final String startMode;
  final double? startLat;
  final double? startLng;
  final String? startAddress;
  final String endMode;
  final double? endLat;
  final double? endLng;
  final String? endAddress;
  final String? startTime;

  /// JSON list: [{id, durationMinutes, windowStart, windowEnd, plannedStart?, afterStopId?}]
  final String breaks;

  /// JSON list: [{id, name, color, order, polygon: [[lat, lng], ...]}]
  final String zones;
  final String orderMode;
  final String? optimizedAt;
  final int defaultDwellSeconds;
  final int? planMeters;
  final int? planDriveSeconds;
  final bool planEstimated;
  final String? sourceRouteId;
  const RouteRow({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.routeDate,
    required this.status,
    required this.notes,
    required this.startMode,
    this.startLat,
    this.startLng,
    this.startAddress,
    required this.endMode,
    this.endLat,
    this.endLng,
    this.endAddress,
    this.startTime,
    required this.breaks,
    required this.zones,
    required this.orderMode,
    this.optimizedAt,
    required this.defaultDwellSeconds,
    this.planMeters,
    this.planDriveSeconds,
    required this.planEstimated,
    this.sourceRouteId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['route_date'] = Variable<String>(routeDate);
    map['status'] = Variable<String>(status);
    map['notes'] = Variable<String>(notes);
    map['start_mode'] = Variable<String>(startMode);
    if (!nullToAbsent || startLat != null) {
      map['start_lat'] = Variable<double>(startLat);
    }
    if (!nullToAbsent || startLng != null) {
      map['start_lng'] = Variable<double>(startLng);
    }
    if (!nullToAbsent || startAddress != null) {
      map['start_address'] = Variable<String>(startAddress);
    }
    map['end_mode'] = Variable<String>(endMode);
    if (!nullToAbsent || endLat != null) {
      map['end_lat'] = Variable<double>(endLat);
    }
    if (!nullToAbsent || endLng != null) {
      map['end_lng'] = Variable<double>(endLng);
    }
    if (!nullToAbsent || endAddress != null) {
      map['end_address'] = Variable<String>(endAddress);
    }
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<String>(startTime);
    }
    map['breaks'] = Variable<String>(breaks);
    map['zones'] = Variable<String>(zones);
    map['order_mode'] = Variable<String>(orderMode);
    if (!nullToAbsent || optimizedAt != null) {
      map['optimized_at'] = Variable<String>(optimizedAt);
    }
    map['default_dwell_seconds'] = Variable<int>(defaultDwellSeconds);
    if (!nullToAbsent || planMeters != null) {
      map['plan_meters'] = Variable<int>(planMeters);
    }
    if (!nullToAbsent || planDriveSeconds != null) {
      map['plan_drive_seconds'] = Variable<int>(planDriveSeconds);
    }
    map['plan_estimated'] = Variable<bool>(planEstimated);
    if (!nullToAbsent || sourceRouteId != null) {
      map['source_route_id'] = Variable<String>(sourceRouteId);
    }
    return map;
  }

  RoutesCompanion toCompanion(bool nullToAbsent) {
    return RoutesCompanion(
      id: Value(id),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      routeDate: Value(routeDate),
      status: Value(status),
      notes: Value(notes),
      startMode: Value(startMode),
      startLat: startLat == null && nullToAbsent
          ? const Value.absent()
          : Value(startLat),
      startLng: startLng == null && nullToAbsent
          ? const Value.absent()
          : Value(startLng),
      startAddress: startAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(startAddress),
      endMode: Value(endMode),
      endLat: endLat == null && nullToAbsent
          ? const Value.absent()
          : Value(endLat),
      endLng: endLng == null && nullToAbsent
          ? const Value.absent()
          : Value(endLng),
      endAddress: endAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(endAddress),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      breaks: Value(breaks),
      zones: Value(zones),
      orderMode: Value(orderMode),
      optimizedAt: optimizedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(optimizedAt),
      defaultDwellSeconds: Value(defaultDwellSeconds),
      planMeters: planMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(planMeters),
      planDriveSeconds: planDriveSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(planDriveSeconds),
      planEstimated: Value(planEstimated),
      sourceRouteId: sourceRouteId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRouteId),
    );
  }

  factory RouteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      routeDate: serializer.fromJson<String>(json['routeDate']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String>(json['notes']),
      startMode: serializer.fromJson<String>(json['startMode']),
      startLat: serializer.fromJson<double?>(json['startLat']),
      startLng: serializer.fromJson<double?>(json['startLng']),
      startAddress: serializer.fromJson<String?>(json['startAddress']),
      endMode: serializer.fromJson<String>(json['endMode']),
      endLat: serializer.fromJson<double?>(json['endLat']),
      endLng: serializer.fromJson<double?>(json['endLng']),
      endAddress: serializer.fromJson<String?>(json['endAddress']),
      startTime: serializer.fromJson<String?>(json['startTime']),
      breaks: serializer.fromJson<String>(json['breaks']),
      zones: serializer.fromJson<String>(json['zones']),
      orderMode: serializer.fromJson<String>(json['orderMode']),
      optimizedAt: serializer.fromJson<String?>(json['optimizedAt']),
      defaultDwellSeconds: serializer.fromJson<int>(
        json['defaultDwellSeconds'],
      ),
      planMeters: serializer.fromJson<int?>(json['planMeters']),
      planDriveSeconds: serializer.fromJson<int?>(json['planDriveSeconds']),
      planEstimated: serializer.fromJson<bool>(json['planEstimated']),
      sourceRouteId: serializer.fromJson<String?>(json['sourceRouteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'routeDate': serializer.toJson<String>(routeDate),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String>(notes),
      'startMode': serializer.toJson<String>(startMode),
      'startLat': serializer.toJson<double?>(startLat),
      'startLng': serializer.toJson<double?>(startLng),
      'startAddress': serializer.toJson<String?>(startAddress),
      'endMode': serializer.toJson<String>(endMode),
      'endLat': serializer.toJson<double?>(endLat),
      'endLng': serializer.toJson<double?>(endLng),
      'endAddress': serializer.toJson<String?>(endAddress),
      'startTime': serializer.toJson<String?>(startTime),
      'breaks': serializer.toJson<String>(breaks),
      'zones': serializer.toJson<String>(zones),
      'orderMode': serializer.toJson<String>(orderMode),
      'optimizedAt': serializer.toJson<String?>(optimizedAt),
      'defaultDwellSeconds': serializer.toJson<int>(defaultDwellSeconds),
      'planMeters': serializer.toJson<int?>(planMeters),
      'planDriveSeconds': serializer.toJson<int?>(planDriveSeconds),
      'planEstimated': serializer.toJson<bool>(planEstimated),
      'sourceRouteId': serializer.toJson<String?>(sourceRouteId),
    };
  }

  RouteRow copyWith({
    String? id,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? routeDate,
    String? status,
    String? notes,
    String? startMode,
    Value<double?> startLat = const Value.absent(),
    Value<double?> startLng = const Value.absent(),
    Value<String?> startAddress = const Value.absent(),
    String? endMode,
    Value<double?> endLat = const Value.absent(),
    Value<double?> endLng = const Value.absent(),
    Value<String?> endAddress = const Value.absent(),
    Value<String?> startTime = const Value.absent(),
    String? breaks,
    String? zones,
    String? orderMode,
    Value<String?> optimizedAt = const Value.absent(),
    int? defaultDwellSeconds,
    Value<int?> planMeters = const Value.absent(),
    Value<int?> planDriveSeconds = const Value.absent(),
    bool? planEstimated,
    Value<String?> sourceRouteId = const Value.absent(),
  }) => RouteRow(
    id: id ?? this.id,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    routeDate: routeDate ?? this.routeDate,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    startMode: startMode ?? this.startMode,
    startLat: startLat.present ? startLat.value : this.startLat,
    startLng: startLng.present ? startLng.value : this.startLng,
    startAddress: startAddress.present ? startAddress.value : this.startAddress,
    endMode: endMode ?? this.endMode,
    endLat: endLat.present ? endLat.value : this.endLat,
    endLng: endLng.present ? endLng.value : this.endLng,
    endAddress: endAddress.present ? endAddress.value : this.endAddress,
    startTime: startTime.present ? startTime.value : this.startTime,
    breaks: breaks ?? this.breaks,
    zones: zones ?? this.zones,
    orderMode: orderMode ?? this.orderMode,
    optimizedAt: optimizedAt.present ? optimizedAt.value : this.optimizedAt,
    defaultDwellSeconds: defaultDwellSeconds ?? this.defaultDwellSeconds,
    planMeters: planMeters.present ? planMeters.value : this.planMeters,
    planDriveSeconds: planDriveSeconds.present
        ? planDriveSeconds.value
        : this.planDriveSeconds,
    planEstimated: planEstimated ?? this.planEstimated,
    sourceRouteId: sourceRouteId.present
        ? sourceRouteId.value
        : this.sourceRouteId,
  );
  RouteRow copyWithCompanion(RoutesCompanion data) {
    return RouteRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      routeDate: data.routeDate.present ? data.routeDate.value : this.routeDate,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      startMode: data.startMode.present ? data.startMode.value : this.startMode,
      startLat: data.startLat.present ? data.startLat.value : this.startLat,
      startLng: data.startLng.present ? data.startLng.value : this.startLng,
      startAddress: data.startAddress.present
          ? data.startAddress.value
          : this.startAddress,
      endMode: data.endMode.present ? data.endMode.value : this.endMode,
      endLat: data.endLat.present ? data.endLat.value : this.endLat,
      endLng: data.endLng.present ? data.endLng.value : this.endLng,
      endAddress: data.endAddress.present
          ? data.endAddress.value
          : this.endAddress,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      breaks: data.breaks.present ? data.breaks.value : this.breaks,
      zones: data.zones.present ? data.zones.value : this.zones,
      orderMode: data.orderMode.present ? data.orderMode.value : this.orderMode,
      optimizedAt: data.optimizedAt.present
          ? data.optimizedAt.value
          : this.optimizedAt,
      defaultDwellSeconds: data.defaultDwellSeconds.present
          ? data.defaultDwellSeconds.value
          : this.defaultDwellSeconds,
      planMeters: data.planMeters.present
          ? data.planMeters.value
          : this.planMeters,
      planDriveSeconds: data.planDriveSeconds.present
          ? data.planDriveSeconds.value
          : this.planDriveSeconds,
      planEstimated: data.planEstimated.present
          ? data.planEstimated.value
          : this.planEstimated,
      sourceRouteId: data.sourceRouteId.present
          ? data.sourceRouteId.value
          : this.sourceRouteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('routeDate: $routeDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('startMode: $startMode, ')
          ..write('startLat: $startLat, ')
          ..write('startLng: $startLng, ')
          ..write('startAddress: $startAddress, ')
          ..write('endMode: $endMode, ')
          ..write('endLat: $endLat, ')
          ..write('endLng: $endLng, ')
          ..write('endAddress: $endAddress, ')
          ..write('startTime: $startTime, ')
          ..write('breaks: $breaks, ')
          ..write('zones: $zones, ')
          ..write('orderMode: $orderMode, ')
          ..write('optimizedAt: $optimizedAt, ')
          ..write('defaultDwellSeconds: $defaultDwellSeconds, ')
          ..write('planMeters: $planMeters, ')
          ..write('planDriveSeconds: $planDriveSeconds, ')
          ..write('planEstimated: $planEstimated, ')
          ..write('sourceRouteId: $sourceRouteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    version,
    createdAt,
    updatedAt,
    name,
    routeDate,
    status,
    notes,
    startMode,
    startLat,
    startLng,
    startAddress,
    endMode,
    endLat,
    endLng,
    endAddress,
    startTime,
    breaks,
    zones,
    orderMode,
    optimizedAt,
    defaultDwellSeconds,
    planMeters,
    planDriveSeconds,
    planEstimated,
    sourceRouteId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.routeDate == this.routeDate &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.startMode == this.startMode &&
          other.startLat == this.startLat &&
          other.startLng == this.startLng &&
          other.startAddress == this.startAddress &&
          other.endMode == this.endMode &&
          other.endLat == this.endLat &&
          other.endLng == this.endLng &&
          other.endAddress == this.endAddress &&
          other.startTime == this.startTime &&
          other.breaks == this.breaks &&
          other.zones == this.zones &&
          other.orderMode == this.orderMode &&
          other.optimizedAt == this.optimizedAt &&
          other.defaultDwellSeconds == this.defaultDwellSeconds &&
          other.planMeters == this.planMeters &&
          other.planDriveSeconds == this.planDriveSeconds &&
          other.planEstimated == this.planEstimated &&
          other.sourceRouteId == this.sourceRouteId);
}

class RoutesCompanion extends UpdateCompanion<RouteRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> routeDate;
  final Value<String> status;
  final Value<String> notes;
  final Value<String> startMode;
  final Value<double?> startLat;
  final Value<double?> startLng;
  final Value<String?> startAddress;
  final Value<String> endMode;
  final Value<double?> endLat;
  final Value<double?> endLng;
  final Value<String?> endAddress;
  final Value<String?> startTime;
  final Value<String> breaks;
  final Value<String> zones;
  final Value<String> orderMode;
  final Value<String?> optimizedAt;
  final Value<int> defaultDwellSeconds;
  final Value<int?> planMeters;
  final Value<int?> planDriveSeconds;
  final Value<bool> planEstimated;
  final Value<String?> sourceRouteId;
  final Value<int> rowid;
  const RoutesCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.routeDate = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.startMode = const Value.absent(),
    this.startLat = const Value.absent(),
    this.startLng = const Value.absent(),
    this.startAddress = const Value.absent(),
    this.endMode = const Value.absent(),
    this.endLat = const Value.absent(),
    this.endLng = const Value.absent(),
    this.endAddress = const Value.absent(),
    this.startTime = const Value.absent(),
    this.breaks = const Value.absent(),
    this.zones = const Value.absent(),
    this.orderMode = const Value.absent(),
    this.optimizedAt = const Value.absent(),
    this.defaultDwellSeconds = const Value.absent(),
    this.planMeters = const Value.absent(),
    this.planDriveSeconds = const Value.absent(),
    this.planEstimated = const Value.absent(),
    this.sourceRouteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutesCompanion.insert({
    required String id,
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required String routeDate,
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.startMode = const Value.absent(),
    this.startLat = const Value.absent(),
    this.startLng = const Value.absent(),
    this.startAddress = const Value.absent(),
    this.endMode = const Value.absent(),
    this.endLat = const Value.absent(),
    this.endLng = const Value.absent(),
    this.endAddress = const Value.absent(),
    this.startTime = const Value.absent(),
    this.breaks = const Value.absent(),
    this.zones = const Value.absent(),
    this.orderMode = const Value.absent(),
    this.optimizedAt = const Value.absent(),
    this.defaultDwellSeconds = const Value.absent(),
    this.planMeters = const Value.absent(),
    this.planDriveSeconds = const Value.absent(),
    this.planEstimated = const Value.absent(),
    this.sourceRouteId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       routeDate = Value(routeDate);
  static Insertable<RouteRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? routeDate,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? startMode,
    Expression<double>? startLat,
    Expression<double>? startLng,
    Expression<String>? startAddress,
    Expression<String>? endMode,
    Expression<double>? endLat,
    Expression<double>? endLng,
    Expression<String>? endAddress,
    Expression<String>? startTime,
    Expression<String>? breaks,
    Expression<String>? zones,
    Expression<String>? orderMode,
    Expression<String>? optimizedAt,
    Expression<int>? defaultDwellSeconds,
    Expression<int>? planMeters,
    Expression<int>? planDriveSeconds,
    Expression<bool>? planEstimated,
    Expression<String>? sourceRouteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (routeDate != null) 'route_date': routeDate,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (startMode != null) 'start_mode': startMode,
      if (startLat != null) 'start_lat': startLat,
      if (startLng != null) 'start_lng': startLng,
      if (startAddress != null) 'start_address': startAddress,
      if (endMode != null) 'end_mode': endMode,
      if (endLat != null) 'end_lat': endLat,
      if (endLng != null) 'end_lng': endLng,
      if (endAddress != null) 'end_address': endAddress,
      if (startTime != null) 'start_time': startTime,
      if (breaks != null) 'breaks': breaks,
      if (zones != null) 'zones': zones,
      if (orderMode != null) 'order_mode': orderMode,
      if (optimizedAt != null) 'optimized_at': optimizedAt,
      if (defaultDwellSeconds != null)
        'default_dwell_seconds': defaultDwellSeconds,
      if (planMeters != null) 'plan_meters': planMeters,
      if (planDriveSeconds != null) 'plan_drive_seconds': planDriveSeconds,
      if (planEstimated != null) 'plan_estimated': planEstimated,
      if (sourceRouteId != null) 'source_route_id': sourceRouteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutesCompanion copyWith({
    Value<String>? id,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? routeDate,
    Value<String>? status,
    Value<String>? notes,
    Value<String>? startMode,
    Value<double?>? startLat,
    Value<double?>? startLng,
    Value<String?>? startAddress,
    Value<String>? endMode,
    Value<double?>? endLat,
    Value<double?>? endLng,
    Value<String?>? endAddress,
    Value<String?>? startTime,
    Value<String>? breaks,
    Value<String>? zones,
    Value<String>? orderMode,
    Value<String?>? optimizedAt,
    Value<int>? defaultDwellSeconds,
    Value<int?>? planMeters,
    Value<int?>? planDriveSeconds,
    Value<bool>? planEstimated,
    Value<String?>? sourceRouteId,
    Value<int>? rowid,
  }) {
    return RoutesCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      routeDate: routeDate ?? this.routeDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      startMode: startMode ?? this.startMode,
      startLat: startLat ?? this.startLat,
      startLng: startLng ?? this.startLng,
      startAddress: startAddress ?? this.startAddress,
      endMode: endMode ?? this.endMode,
      endLat: endLat ?? this.endLat,
      endLng: endLng ?? this.endLng,
      endAddress: endAddress ?? this.endAddress,
      startTime: startTime ?? this.startTime,
      breaks: breaks ?? this.breaks,
      zones: zones ?? this.zones,
      orderMode: orderMode ?? this.orderMode,
      optimizedAt: optimizedAt ?? this.optimizedAt,
      defaultDwellSeconds: defaultDwellSeconds ?? this.defaultDwellSeconds,
      planMeters: planMeters ?? this.planMeters,
      planDriveSeconds: planDriveSeconds ?? this.planDriveSeconds,
      planEstimated: planEstimated ?? this.planEstimated,
      sourceRouteId: sourceRouteId ?? this.sourceRouteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (routeDate.present) {
      map['route_date'] = Variable<String>(routeDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (startMode.present) {
      map['start_mode'] = Variable<String>(startMode.value);
    }
    if (startLat.present) {
      map['start_lat'] = Variable<double>(startLat.value);
    }
    if (startLng.present) {
      map['start_lng'] = Variable<double>(startLng.value);
    }
    if (startAddress.present) {
      map['start_address'] = Variable<String>(startAddress.value);
    }
    if (endMode.present) {
      map['end_mode'] = Variable<String>(endMode.value);
    }
    if (endLat.present) {
      map['end_lat'] = Variable<double>(endLat.value);
    }
    if (endLng.present) {
      map['end_lng'] = Variable<double>(endLng.value);
    }
    if (endAddress.present) {
      map['end_address'] = Variable<String>(endAddress.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<String>(startTime.value);
    }
    if (breaks.present) {
      map['breaks'] = Variable<String>(breaks.value);
    }
    if (zones.present) {
      map['zones'] = Variable<String>(zones.value);
    }
    if (orderMode.present) {
      map['order_mode'] = Variable<String>(orderMode.value);
    }
    if (optimizedAt.present) {
      map['optimized_at'] = Variable<String>(optimizedAt.value);
    }
    if (defaultDwellSeconds.present) {
      map['default_dwell_seconds'] = Variable<int>(defaultDwellSeconds.value);
    }
    if (planMeters.present) {
      map['plan_meters'] = Variable<int>(planMeters.value);
    }
    if (planDriveSeconds.present) {
      map['plan_drive_seconds'] = Variable<int>(planDriveSeconds.value);
    }
    if (planEstimated.present) {
      map['plan_estimated'] = Variable<bool>(planEstimated.value);
    }
    if (sourceRouteId.present) {
      map['source_route_id'] = Variable<String>(sourceRouteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutesCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('routeDate: $routeDate, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('startMode: $startMode, ')
          ..write('startLat: $startLat, ')
          ..write('startLng: $startLng, ')
          ..write('startAddress: $startAddress, ')
          ..write('endMode: $endMode, ')
          ..write('endLat: $endLat, ')
          ..write('endLng: $endLng, ')
          ..write('endAddress: $endAddress, ')
          ..write('startTime: $startTime, ')
          ..write('breaks: $breaks, ')
          ..write('zones: $zones, ')
          ..write('orderMode: $orderMode, ')
          ..write('optimizedAt: $optimizedAt, ')
          ..write('defaultDwellSeconds: $defaultDwellSeconds, ')
          ..write('planMeters: $planMeters, ')
          ..write('planDriveSeconds: $planDriveSeconds, ')
          ..write('planEstimated: $planEstimated, ')
          ..write('sourceRouteId: $sourceRouteId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StopsTable extends Stops with TableInfo<$StopsTable, StopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopTypeIdMeta = const VerificationMeta(
    'stopTypeId',
  );
  @override
  late final GeneratedColumn<String> stopTypeId = GeneratedColumn<String>(
    'stop_type_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationStatusMeta = const VerificationMeta(
    'locationStatus',
  );
  @override
  late final GeneratedColumn<String> locationStatus = GeneratedColumn<String>(
    'location_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('missing'),
  );
  static const VerificationMeta _recipientNameMeta = const VerificationMeta(
    'recipientName',
  );
  @override
  late final GeneratedColumn<String> recipientName = GeneratedColumn<String>(
    'recipient_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _accessCodeMeta = const VerificationMeta(
    'accessCode',
  );
  @override
  late final GeneratedColumn<String> accessCode = GeneratedColumn<String>(
    'access_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _referenceNumberMeta = const VerificationMeta(
    'referenceNumber',
  );
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
    'reference_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _orderPinMeta = const VerificationMeta(
    'orderPin',
  );
  @override
  late final GeneratedColumn<String> orderPin = GeneratedColumn<String>(
    'order_pin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _dwellSecondsMeta = const VerificationMeta(
    'dwellSeconds',
  );
  @override
  late final GeneratedColumn<int> dwellSeconds = GeneratedColumn<int>(
    'dwell_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeWindowsMeta = const VerificationMeta(
    'timeWindows',
  );
  @override
  late final GeneratedColumn<String> timeWindows = GeneratedColumn<String>(
    'time_windows',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _packageLongitudinalMeta =
      const VerificationMeta('packageLongitudinal');
  @override
  late final GeneratedColumn<String> packageLongitudinal =
      GeneratedColumn<String>(
        'package_longitudinal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _packageSideMeta = const VerificationMeta(
    'packageSide',
  );
  @override
  late final GeneratedColumn<String> packageSide = GeneratedColumn<String>(
    'package_side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _packageLevelMeta = const VerificationMeta(
    'packageLevel',
  );
  @override
  late final GeneratedColumn<String> packageLevel = GeneratedColumn<String>(
    'package_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _packageSizeMeta = const VerificationMeta(
    'packageSize',
  );
  @override
  late final GeneratedColumn<String> packageSize = GeneratedColumn<String>(
    'package_size',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _packageCountMeta = const VerificationMeta(
    'packageCount',
  );
  @override
  late final GeneratedColumn<int> packageCount = GeneratedColumn<int>(
    'package_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _legSecondsMeta = const VerificationMeta(
    'legSeconds',
  );
  @override
  late final GeneratedColumn<int> legSeconds = GeneratedColumn<int>(
    'leg_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legMetersMeta = const VerificationMeta(
    'legMeters',
  );
  @override
  late final GeneratedColumn<int> legMeters = GeneratedColumn<int>(
    'leg_meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legFromMeta = const VerificationMeta(
    'legFrom',
  );
  @override
  late final GeneratedColumn<String> legFrom = GeneratedColumn<String>(
    'leg_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zoneIdMeta = const VerificationMeta('zoneId');
  @override
  late final GeneratedColumn<String> zoneId = GeneratedColumn<String>(
    'zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voiceClipIdMeta = const VerificationMeta(
    'voiceClipId',
  );
  @override
  late final GeneratedColumn<String> voiceClipId = GeneratedColumn<String>(
    'voice_clip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<String> completedAt = GeneratedColumn<String>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedLatMeta = const VerificationMeta(
    'completedLat',
  );
  @override
  late final GeneratedColumn<double> completedLat = GeneratedColumn<double>(
    'completed_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedLngMeta = const VerificationMeta(
    'completedLng',
  );
  @override
  late final GeneratedColumn<double> completedLng = GeneratedColumn<double>(
    'completed_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _podNotesMeta = const VerificationMeta(
    'podNotes',
  );
  @override
  late final GeneratedColumn<String> podNotes = GeneratedColumn<String>(
    'pod_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _podSignedByMeta = const VerificationMeta(
    'podSignedBy',
  );
  @override
  late final GeneratedColumn<String> podSignedBy = GeneratedColumn<String>(
    'pod_signed_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _podPhotosMeta = const VerificationMeta(
    'podPhotos',
  );
  @override
  late final GeneratedColumn<String> podPhotos = GeneratedColumn<String>(
    'pod_photos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _podSignatureMeta = const VerificationMeta(
    'podSignature',
  );
  @override
  late final GeneratedColumn<String> podSignature = GeneratedColumn<String>(
    'pod_signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    updatedAt,
    routeId,
    stopTypeId,
    sequence,
    address,
    lat,
    lng,
    locationStatus,
    recipientName,
    phone,
    notes,
    accessCode,
    referenceNumber,
    orderPin,
    dwellSeconds,
    timeWindows,
    packageLongitudinal,
    packageSide,
    packageLevel,
    packageSize,
    packageCount,
    status,
    legSeconds,
    legMeters,
    legFrom,
    zoneId,
    voiceClipId,
    completedAt,
    completedLat,
    completedLng,
    failureReason,
    podNotes,
    podSignedBy,
    podPhotos,
    podSignature,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('stop_type_id')) {
      context.handle(
        _stopTypeIdMeta,
        stopTypeId.isAcceptableOrUnknown(
          data['stop_type_id']!,
          _stopTypeIdMeta,
        ),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('location_status')) {
      context.handle(
        _locationStatusMeta,
        locationStatus.isAcceptableOrUnknown(
          data['location_status']!,
          _locationStatusMeta,
        ),
      );
    }
    if (data.containsKey('recipient_name')) {
      context.handle(
        _recipientNameMeta,
        recipientName.isAcceptableOrUnknown(
          data['recipient_name']!,
          _recipientNameMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('access_code')) {
      context.handle(
        _accessCodeMeta,
        accessCode.isAcceptableOrUnknown(data['access_code']!, _accessCodeMeta),
      );
    }
    if (data.containsKey('reference_number')) {
      context.handle(
        _referenceNumberMeta,
        referenceNumber.isAcceptableOrUnknown(
          data['reference_number']!,
          _referenceNumberMeta,
        ),
      );
    }
    if (data.containsKey('order_pin')) {
      context.handle(
        _orderPinMeta,
        orderPin.isAcceptableOrUnknown(data['order_pin']!, _orderPinMeta),
      );
    }
    if (data.containsKey('dwell_seconds')) {
      context.handle(
        _dwellSecondsMeta,
        dwellSeconds.isAcceptableOrUnknown(
          data['dwell_seconds']!,
          _dwellSecondsMeta,
        ),
      );
    }
    if (data.containsKey('time_windows')) {
      context.handle(
        _timeWindowsMeta,
        timeWindows.isAcceptableOrUnknown(
          data['time_windows']!,
          _timeWindowsMeta,
        ),
      );
    }
    if (data.containsKey('package_longitudinal')) {
      context.handle(
        _packageLongitudinalMeta,
        packageLongitudinal.isAcceptableOrUnknown(
          data['package_longitudinal']!,
          _packageLongitudinalMeta,
        ),
      );
    }
    if (data.containsKey('package_side')) {
      context.handle(
        _packageSideMeta,
        packageSide.isAcceptableOrUnknown(
          data['package_side']!,
          _packageSideMeta,
        ),
      );
    }
    if (data.containsKey('package_level')) {
      context.handle(
        _packageLevelMeta,
        packageLevel.isAcceptableOrUnknown(
          data['package_level']!,
          _packageLevelMeta,
        ),
      );
    }
    if (data.containsKey('package_size')) {
      context.handle(
        _packageSizeMeta,
        packageSize.isAcceptableOrUnknown(
          data['package_size']!,
          _packageSizeMeta,
        ),
      );
    }
    if (data.containsKey('package_count')) {
      context.handle(
        _packageCountMeta,
        packageCount.isAcceptableOrUnknown(
          data['package_count']!,
          _packageCountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('leg_seconds')) {
      context.handle(
        _legSecondsMeta,
        legSeconds.isAcceptableOrUnknown(data['leg_seconds']!, _legSecondsMeta),
      );
    }
    if (data.containsKey('leg_meters')) {
      context.handle(
        _legMetersMeta,
        legMeters.isAcceptableOrUnknown(data['leg_meters']!, _legMetersMeta),
      );
    }
    if (data.containsKey('leg_from')) {
      context.handle(
        _legFromMeta,
        legFrom.isAcceptableOrUnknown(data['leg_from']!, _legFromMeta),
      );
    }
    if (data.containsKey('zone_id')) {
      context.handle(
        _zoneIdMeta,
        zoneId.isAcceptableOrUnknown(data['zone_id']!, _zoneIdMeta),
      );
    }
    if (data.containsKey('voice_clip_id')) {
      context.handle(
        _voiceClipIdMeta,
        voiceClipId.isAcceptableOrUnknown(
          data['voice_clip_id']!,
          _voiceClipIdMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('completed_lat')) {
      context.handle(
        _completedLatMeta,
        completedLat.isAcceptableOrUnknown(
          data['completed_lat']!,
          _completedLatMeta,
        ),
      );
    }
    if (data.containsKey('completed_lng')) {
      context.handle(
        _completedLngMeta,
        completedLng.isAcceptableOrUnknown(
          data['completed_lng']!,
          _completedLngMeta,
        ),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    }
    if (data.containsKey('pod_notes')) {
      context.handle(
        _podNotesMeta,
        podNotes.isAcceptableOrUnknown(data['pod_notes']!, _podNotesMeta),
      );
    }
    if (data.containsKey('pod_signed_by')) {
      context.handle(
        _podSignedByMeta,
        podSignedBy.isAcceptableOrUnknown(
          data['pod_signed_by']!,
          _podSignedByMeta,
        ),
      );
    }
    if (data.containsKey('pod_photos')) {
      context.handle(
        _podPhotosMeta,
        podPhotos.isAcceptableOrUnknown(data['pod_photos']!, _podPhotosMeta),
      );
    }
    if (data.containsKey('pod_signature')) {
      context.handle(
        _podSignatureMeta,
        podSignature.isAcceptableOrUnknown(
          data['pod_signature']!,
          _podSignatureMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      stopTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_type_id'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      locationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_status'],
      )!,
      recipientName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      accessCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_code'],
      )!,
      referenceNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_number'],
      )!,
      orderPin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_pin'],
      )!,
      dwellSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dwell_seconds'],
      ),
      timeWindows: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_windows'],
      )!,
      packageLongitudinal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_longitudinal'],
      )!,
      packageSide: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_side'],
      )!,
      packageLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_level'],
      )!,
      packageSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_size'],
      )!,
      packageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}package_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      legSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_seconds'],
      ),
      legMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_meters'],
      ),
      legFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}leg_from'],
      ),
      zoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone_id'],
      ),
      voiceClipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_clip_id'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_at'],
      ),
      completedLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}completed_lat'],
      ),
      completedLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}completed_lng'],
      ),
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      )!,
      podNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pod_notes'],
      )!,
      podSignedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pod_signed_by'],
      )!,
      podPhotos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pod_photos'],
      )!,
      podSignature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pod_signature'],
      ),
    );
  }

  @override
  $StopsTable createAlias(String alias) {
    return $StopsTable(attachedDatabase, alias);
  }
}

class StopRow extends DataClass implements Insertable<StopRow> {
  final String id;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String routeId;
  final String? stopTypeId;
  final int sequence;

  /// The address as JSON (line1, line2, locality, city, region, postcode, countryCode).
  final String address;
  final double? lat;
  final double? lng;
  final String locationStatus;
  final String recipientName;
  final String phone;
  final String notes;
  final String accessCode;
  final String referenceNumber;
  final String orderPin;
  final int? dwellSeconds;

  /// JSON list of "HH:mm-HH:mm".
  final String timeWindows;
  final String packageLongitudinal;
  final String packageSide;
  final String packageLevel;
  final String packageSize;
  final int packageCount;
  final String status;
  final int? legSeconds;
  final int? legMeters;

  /// 'start' or the id of the stop the leg was measured from.
  final String? legFrom;
  final String? zoneId;

  /// The voice clip this stop was dictated in (schema 3).
  final String? voiceClipId;
  final String? completedAt;
  final double? completedLat;
  final double? completedLng;
  final String failureReason;
  final String podNotes;
  final String podSignedBy;

  /// JSON list of photo file ids.
  final String podPhotos;
  final String? podSignature;
  const StopRow({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.routeId,
    this.stopTypeId,
    required this.sequence,
    required this.address,
    this.lat,
    this.lng,
    required this.locationStatus,
    required this.recipientName,
    required this.phone,
    required this.notes,
    required this.accessCode,
    required this.referenceNumber,
    required this.orderPin,
    this.dwellSeconds,
    required this.timeWindows,
    required this.packageLongitudinal,
    required this.packageSide,
    required this.packageLevel,
    required this.packageSize,
    required this.packageCount,
    required this.status,
    this.legSeconds,
    this.legMeters,
    this.legFrom,
    this.zoneId,
    this.voiceClipId,
    this.completedAt,
    this.completedLat,
    this.completedLng,
    required this.failureReason,
    required this.podNotes,
    required this.podSignedBy,
    required this.podPhotos,
    this.podSignature,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['route_id'] = Variable<String>(routeId);
    if (!nullToAbsent || stopTypeId != null) {
      map['stop_type_id'] = Variable<String>(stopTypeId);
    }
    map['sequence'] = Variable<int>(sequence);
    map['address'] = Variable<String>(address);
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['location_status'] = Variable<String>(locationStatus);
    map['recipient_name'] = Variable<String>(recipientName);
    map['phone'] = Variable<String>(phone);
    map['notes'] = Variable<String>(notes);
    map['access_code'] = Variable<String>(accessCode);
    map['reference_number'] = Variable<String>(referenceNumber);
    map['order_pin'] = Variable<String>(orderPin);
    if (!nullToAbsent || dwellSeconds != null) {
      map['dwell_seconds'] = Variable<int>(dwellSeconds);
    }
    map['time_windows'] = Variable<String>(timeWindows);
    map['package_longitudinal'] = Variable<String>(packageLongitudinal);
    map['package_side'] = Variable<String>(packageSide);
    map['package_level'] = Variable<String>(packageLevel);
    map['package_size'] = Variable<String>(packageSize);
    map['package_count'] = Variable<int>(packageCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || legSeconds != null) {
      map['leg_seconds'] = Variable<int>(legSeconds);
    }
    if (!nullToAbsent || legMeters != null) {
      map['leg_meters'] = Variable<int>(legMeters);
    }
    if (!nullToAbsent || legFrom != null) {
      map['leg_from'] = Variable<String>(legFrom);
    }
    if (!nullToAbsent || zoneId != null) {
      map['zone_id'] = Variable<String>(zoneId);
    }
    if (!nullToAbsent || voiceClipId != null) {
      map['voice_clip_id'] = Variable<String>(voiceClipId);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<String>(completedAt);
    }
    if (!nullToAbsent || completedLat != null) {
      map['completed_lat'] = Variable<double>(completedLat);
    }
    if (!nullToAbsent || completedLng != null) {
      map['completed_lng'] = Variable<double>(completedLng);
    }
    map['failure_reason'] = Variable<String>(failureReason);
    map['pod_notes'] = Variable<String>(podNotes);
    map['pod_signed_by'] = Variable<String>(podSignedBy);
    map['pod_photos'] = Variable<String>(podPhotos);
    if (!nullToAbsent || podSignature != null) {
      map['pod_signature'] = Variable<String>(podSignature);
    }
    return map;
  }

  StopsCompanion toCompanion(bool nullToAbsent) {
    return StopsCompanion(
      id: Value(id),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      routeId: Value(routeId),
      stopTypeId: stopTypeId == null && nullToAbsent
          ? const Value.absent()
          : Value(stopTypeId),
      sequence: Value(sequence),
      address: Value(address),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      locationStatus: Value(locationStatus),
      recipientName: Value(recipientName),
      phone: Value(phone),
      notes: Value(notes),
      accessCode: Value(accessCode),
      referenceNumber: Value(referenceNumber),
      orderPin: Value(orderPin),
      dwellSeconds: dwellSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(dwellSeconds),
      timeWindows: Value(timeWindows),
      packageLongitudinal: Value(packageLongitudinal),
      packageSide: Value(packageSide),
      packageLevel: Value(packageLevel),
      packageSize: Value(packageSize),
      packageCount: Value(packageCount),
      status: Value(status),
      legSeconds: legSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(legSeconds),
      legMeters: legMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(legMeters),
      legFrom: legFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(legFrom),
      zoneId: zoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(zoneId),
      voiceClipId: voiceClipId == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceClipId),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      completedLat: completedLat == null && nullToAbsent
          ? const Value.absent()
          : Value(completedLat),
      completedLng: completedLng == null && nullToAbsent
          ? const Value.absent()
          : Value(completedLng),
      failureReason: Value(failureReason),
      podNotes: Value(podNotes),
      podSignedBy: Value(podSignedBy),
      podPhotos: Value(podPhotos),
      podSignature: podSignature == null && nullToAbsent
          ? const Value.absent()
          : Value(podSignature),
    );
  }

  factory StopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      routeId: serializer.fromJson<String>(json['routeId']),
      stopTypeId: serializer.fromJson<String?>(json['stopTypeId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      address: serializer.fromJson<String>(json['address']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      locationStatus: serializer.fromJson<String>(json['locationStatus']),
      recipientName: serializer.fromJson<String>(json['recipientName']),
      phone: serializer.fromJson<String>(json['phone']),
      notes: serializer.fromJson<String>(json['notes']),
      accessCode: serializer.fromJson<String>(json['accessCode']),
      referenceNumber: serializer.fromJson<String>(json['referenceNumber']),
      orderPin: serializer.fromJson<String>(json['orderPin']),
      dwellSeconds: serializer.fromJson<int?>(json['dwellSeconds']),
      timeWindows: serializer.fromJson<String>(json['timeWindows']),
      packageLongitudinal: serializer.fromJson<String>(
        json['packageLongitudinal'],
      ),
      packageSide: serializer.fromJson<String>(json['packageSide']),
      packageLevel: serializer.fromJson<String>(json['packageLevel']),
      packageSize: serializer.fromJson<String>(json['packageSize']),
      packageCount: serializer.fromJson<int>(json['packageCount']),
      status: serializer.fromJson<String>(json['status']),
      legSeconds: serializer.fromJson<int?>(json['legSeconds']),
      legMeters: serializer.fromJson<int?>(json['legMeters']),
      legFrom: serializer.fromJson<String?>(json['legFrom']),
      zoneId: serializer.fromJson<String?>(json['zoneId']),
      voiceClipId: serializer.fromJson<String?>(json['voiceClipId']),
      completedAt: serializer.fromJson<String?>(json['completedAt']),
      completedLat: serializer.fromJson<double?>(json['completedLat']),
      completedLng: serializer.fromJson<double?>(json['completedLng']),
      failureReason: serializer.fromJson<String>(json['failureReason']),
      podNotes: serializer.fromJson<String>(json['podNotes']),
      podSignedBy: serializer.fromJson<String>(json['podSignedBy']),
      podPhotos: serializer.fromJson<String>(json['podPhotos']),
      podSignature: serializer.fromJson<String?>(json['podSignature']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'routeId': serializer.toJson<String>(routeId),
      'stopTypeId': serializer.toJson<String?>(stopTypeId),
      'sequence': serializer.toJson<int>(sequence),
      'address': serializer.toJson<String>(address),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'locationStatus': serializer.toJson<String>(locationStatus),
      'recipientName': serializer.toJson<String>(recipientName),
      'phone': serializer.toJson<String>(phone),
      'notes': serializer.toJson<String>(notes),
      'accessCode': serializer.toJson<String>(accessCode),
      'referenceNumber': serializer.toJson<String>(referenceNumber),
      'orderPin': serializer.toJson<String>(orderPin),
      'dwellSeconds': serializer.toJson<int?>(dwellSeconds),
      'timeWindows': serializer.toJson<String>(timeWindows),
      'packageLongitudinal': serializer.toJson<String>(packageLongitudinal),
      'packageSide': serializer.toJson<String>(packageSide),
      'packageLevel': serializer.toJson<String>(packageLevel),
      'packageSize': serializer.toJson<String>(packageSize),
      'packageCount': serializer.toJson<int>(packageCount),
      'status': serializer.toJson<String>(status),
      'legSeconds': serializer.toJson<int?>(legSeconds),
      'legMeters': serializer.toJson<int?>(legMeters),
      'legFrom': serializer.toJson<String?>(legFrom),
      'zoneId': serializer.toJson<String?>(zoneId),
      'voiceClipId': serializer.toJson<String?>(voiceClipId),
      'completedAt': serializer.toJson<String?>(completedAt),
      'completedLat': serializer.toJson<double?>(completedLat),
      'completedLng': serializer.toJson<double?>(completedLng),
      'failureReason': serializer.toJson<String>(failureReason),
      'podNotes': serializer.toJson<String>(podNotes),
      'podSignedBy': serializer.toJson<String>(podSignedBy),
      'podPhotos': serializer.toJson<String>(podPhotos),
      'podSignature': serializer.toJson<String?>(podSignature),
    };
  }

  StopRow copyWith({
    String? id,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? routeId,
    Value<String?> stopTypeId = const Value.absent(),
    int? sequence,
    String? address,
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    String? locationStatus,
    String? recipientName,
    String? phone,
    String? notes,
    String? accessCode,
    String? referenceNumber,
    String? orderPin,
    Value<int?> dwellSeconds = const Value.absent(),
    String? timeWindows,
    String? packageLongitudinal,
    String? packageSide,
    String? packageLevel,
    String? packageSize,
    int? packageCount,
    String? status,
    Value<int?> legSeconds = const Value.absent(),
    Value<int?> legMeters = const Value.absent(),
    Value<String?> legFrom = const Value.absent(),
    Value<String?> zoneId = const Value.absent(),
    Value<String?> voiceClipId = const Value.absent(),
    Value<String?> completedAt = const Value.absent(),
    Value<double?> completedLat = const Value.absent(),
    Value<double?> completedLng = const Value.absent(),
    String? failureReason,
    String? podNotes,
    String? podSignedBy,
    String? podPhotos,
    Value<String?> podSignature = const Value.absent(),
  }) => StopRow(
    id: id ?? this.id,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    routeId: routeId ?? this.routeId,
    stopTypeId: stopTypeId.present ? stopTypeId.value : this.stopTypeId,
    sequence: sequence ?? this.sequence,
    address: address ?? this.address,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    locationStatus: locationStatus ?? this.locationStatus,
    recipientName: recipientName ?? this.recipientName,
    phone: phone ?? this.phone,
    notes: notes ?? this.notes,
    accessCode: accessCode ?? this.accessCode,
    referenceNumber: referenceNumber ?? this.referenceNumber,
    orderPin: orderPin ?? this.orderPin,
    dwellSeconds: dwellSeconds.present ? dwellSeconds.value : this.dwellSeconds,
    timeWindows: timeWindows ?? this.timeWindows,
    packageLongitudinal: packageLongitudinal ?? this.packageLongitudinal,
    packageSide: packageSide ?? this.packageSide,
    packageLevel: packageLevel ?? this.packageLevel,
    packageSize: packageSize ?? this.packageSize,
    packageCount: packageCount ?? this.packageCount,
    status: status ?? this.status,
    legSeconds: legSeconds.present ? legSeconds.value : this.legSeconds,
    legMeters: legMeters.present ? legMeters.value : this.legMeters,
    legFrom: legFrom.present ? legFrom.value : this.legFrom,
    zoneId: zoneId.present ? zoneId.value : this.zoneId,
    voiceClipId: voiceClipId.present ? voiceClipId.value : this.voiceClipId,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    completedLat: completedLat.present ? completedLat.value : this.completedLat,
    completedLng: completedLng.present ? completedLng.value : this.completedLng,
    failureReason: failureReason ?? this.failureReason,
    podNotes: podNotes ?? this.podNotes,
    podSignedBy: podSignedBy ?? this.podSignedBy,
    podPhotos: podPhotos ?? this.podPhotos,
    podSignature: podSignature.present ? podSignature.value : this.podSignature,
  );
  StopRow copyWithCompanion(StopsCompanion data) {
    return StopRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      stopTypeId: data.stopTypeId.present
          ? data.stopTypeId.value
          : this.stopTypeId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      address: data.address.present ? data.address.value : this.address,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      locationStatus: data.locationStatus.present
          ? data.locationStatus.value
          : this.locationStatus,
      recipientName: data.recipientName.present
          ? data.recipientName.value
          : this.recipientName,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      accessCode: data.accessCode.present
          ? data.accessCode.value
          : this.accessCode,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
      orderPin: data.orderPin.present ? data.orderPin.value : this.orderPin,
      dwellSeconds: data.dwellSeconds.present
          ? data.dwellSeconds.value
          : this.dwellSeconds,
      timeWindows: data.timeWindows.present
          ? data.timeWindows.value
          : this.timeWindows,
      packageLongitudinal: data.packageLongitudinal.present
          ? data.packageLongitudinal.value
          : this.packageLongitudinal,
      packageSide: data.packageSide.present
          ? data.packageSide.value
          : this.packageSide,
      packageLevel: data.packageLevel.present
          ? data.packageLevel.value
          : this.packageLevel,
      packageSize: data.packageSize.present
          ? data.packageSize.value
          : this.packageSize,
      packageCount: data.packageCount.present
          ? data.packageCount.value
          : this.packageCount,
      status: data.status.present ? data.status.value : this.status,
      legSeconds: data.legSeconds.present
          ? data.legSeconds.value
          : this.legSeconds,
      legMeters: data.legMeters.present ? data.legMeters.value : this.legMeters,
      legFrom: data.legFrom.present ? data.legFrom.value : this.legFrom,
      zoneId: data.zoneId.present ? data.zoneId.value : this.zoneId,
      voiceClipId: data.voiceClipId.present
          ? data.voiceClipId.value
          : this.voiceClipId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      completedLat: data.completedLat.present
          ? data.completedLat.value
          : this.completedLat,
      completedLng: data.completedLng.present
          ? data.completedLng.value
          : this.completedLng,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
      podNotes: data.podNotes.present ? data.podNotes.value : this.podNotes,
      podSignedBy: data.podSignedBy.present
          ? data.podSignedBy.value
          : this.podSignedBy,
      podPhotos: data.podPhotos.present ? data.podPhotos.value : this.podPhotos,
      podSignature: data.podSignature.present
          ? data.podSignature.value
          : this.podSignature,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routeId: $routeId, ')
          ..write('stopTypeId: $stopTypeId, ')
          ..write('sequence: $sequence, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('locationStatus: $locationStatus, ')
          ..write('recipientName: $recipientName, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('accessCode: $accessCode, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('orderPin: $orderPin, ')
          ..write('dwellSeconds: $dwellSeconds, ')
          ..write('timeWindows: $timeWindows, ')
          ..write('packageLongitudinal: $packageLongitudinal, ')
          ..write('packageSide: $packageSide, ')
          ..write('packageLevel: $packageLevel, ')
          ..write('packageSize: $packageSize, ')
          ..write('packageCount: $packageCount, ')
          ..write('status: $status, ')
          ..write('legSeconds: $legSeconds, ')
          ..write('legMeters: $legMeters, ')
          ..write('legFrom: $legFrom, ')
          ..write('zoneId: $zoneId, ')
          ..write('voiceClipId: $voiceClipId, ')
          ..write('completedAt: $completedAt, ')
          ..write('completedLat: $completedLat, ')
          ..write('completedLng: $completedLng, ')
          ..write('failureReason: $failureReason, ')
          ..write('podNotes: $podNotes, ')
          ..write('podSignedBy: $podSignedBy, ')
          ..write('podPhotos: $podPhotos, ')
          ..write('podSignature: $podSignature')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    version,
    createdAt,
    updatedAt,
    routeId,
    stopTypeId,
    sequence,
    address,
    lat,
    lng,
    locationStatus,
    recipientName,
    phone,
    notes,
    accessCode,
    referenceNumber,
    orderPin,
    dwellSeconds,
    timeWindows,
    packageLongitudinal,
    packageSide,
    packageLevel,
    packageSize,
    packageCount,
    status,
    legSeconds,
    legMeters,
    legFrom,
    zoneId,
    voiceClipId,
    completedAt,
    completedLat,
    completedLng,
    failureReason,
    podNotes,
    podSignedBy,
    podPhotos,
    podSignature,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.routeId == this.routeId &&
          other.stopTypeId == this.stopTypeId &&
          other.sequence == this.sequence &&
          other.address == this.address &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.locationStatus == this.locationStatus &&
          other.recipientName == this.recipientName &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.accessCode == this.accessCode &&
          other.referenceNumber == this.referenceNumber &&
          other.orderPin == this.orderPin &&
          other.dwellSeconds == this.dwellSeconds &&
          other.timeWindows == this.timeWindows &&
          other.packageLongitudinal == this.packageLongitudinal &&
          other.packageSide == this.packageSide &&
          other.packageLevel == this.packageLevel &&
          other.packageSize == this.packageSize &&
          other.packageCount == this.packageCount &&
          other.status == this.status &&
          other.legSeconds == this.legSeconds &&
          other.legMeters == this.legMeters &&
          other.legFrom == this.legFrom &&
          other.zoneId == this.zoneId &&
          other.voiceClipId == this.voiceClipId &&
          other.completedAt == this.completedAt &&
          other.completedLat == this.completedLat &&
          other.completedLng == this.completedLng &&
          other.failureReason == this.failureReason &&
          other.podNotes == this.podNotes &&
          other.podSignedBy == this.podSignedBy &&
          other.podPhotos == this.podPhotos &&
          other.podSignature == this.podSignature);
}

class StopsCompanion extends UpdateCompanion<StopRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> routeId;
  final Value<String?> stopTypeId;
  final Value<int> sequence;
  final Value<String> address;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<String> locationStatus;
  final Value<String> recipientName;
  final Value<String> phone;
  final Value<String> notes;
  final Value<String> accessCode;
  final Value<String> referenceNumber;
  final Value<String> orderPin;
  final Value<int?> dwellSeconds;
  final Value<String> timeWindows;
  final Value<String> packageLongitudinal;
  final Value<String> packageSide;
  final Value<String> packageLevel;
  final Value<String> packageSize;
  final Value<int> packageCount;
  final Value<String> status;
  final Value<int?> legSeconds;
  final Value<int?> legMeters;
  final Value<String?> legFrom;
  final Value<String?> zoneId;
  final Value<String?> voiceClipId;
  final Value<String?> completedAt;
  final Value<double?> completedLat;
  final Value<double?> completedLng;
  final Value<String> failureReason;
  final Value<String> podNotes;
  final Value<String> podSignedBy;
  final Value<String> podPhotos;
  final Value<String?> podSignature;
  final Value<int> rowid;
  const StopsCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.routeId = const Value.absent(),
    this.stopTypeId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.locationStatus = const Value.absent(),
    this.recipientName = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.accessCode = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.orderPin = const Value.absent(),
    this.dwellSeconds = const Value.absent(),
    this.timeWindows = const Value.absent(),
    this.packageLongitudinal = const Value.absent(),
    this.packageSide = const Value.absent(),
    this.packageLevel = const Value.absent(),
    this.packageSize = const Value.absent(),
    this.packageCount = const Value.absent(),
    this.status = const Value.absent(),
    this.legSeconds = const Value.absent(),
    this.legMeters = const Value.absent(),
    this.legFrom = const Value.absent(),
    this.zoneId = const Value.absent(),
    this.voiceClipId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.completedLat = const Value.absent(),
    this.completedLng = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.podNotes = const Value.absent(),
    this.podSignedBy = const Value.absent(),
    this.podPhotos = const Value.absent(),
    this.podSignature = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StopsCompanion.insert({
    required String id,
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required String routeId,
    this.stopTypeId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.locationStatus = const Value.absent(),
    this.recipientName = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.accessCode = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.orderPin = const Value.absent(),
    this.dwellSeconds = const Value.absent(),
    this.timeWindows = const Value.absent(),
    this.packageLongitudinal = const Value.absent(),
    this.packageSide = const Value.absent(),
    this.packageLevel = const Value.absent(),
    this.packageSize = const Value.absent(),
    this.packageCount = const Value.absent(),
    this.status = const Value.absent(),
    this.legSeconds = const Value.absent(),
    this.legMeters = const Value.absent(),
    this.legFrom = const Value.absent(),
    this.zoneId = const Value.absent(),
    this.voiceClipId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.completedLat = const Value.absent(),
    this.completedLng = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.podNotes = const Value.absent(),
    this.podSignedBy = const Value.absent(),
    this.podPhotos = const Value.absent(),
    this.podSignature = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       routeId = Value(routeId);
  static Insertable<StopRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? routeId,
    Expression<String>? stopTypeId,
    Expression<int>? sequence,
    Expression<String>? address,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<String>? locationStatus,
    Expression<String>? recipientName,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<String>? accessCode,
    Expression<String>? referenceNumber,
    Expression<String>? orderPin,
    Expression<int>? dwellSeconds,
    Expression<String>? timeWindows,
    Expression<String>? packageLongitudinal,
    Expression<String>? packageSide,
    Expression<String>? packageLevel,
    Expression<String>? packageSize,
    Expression<int>? packageCount,
    Expression<String>? status,
    Expression<int>? legSeconds,
    Expression<int>? legMeters,
    Expression<String>? legFrom,
    Expression<String>? zoneId,
    Expression<String>? voiceClipId,
    Expression<String>? completedAt,
    Expression<double>? completedLat,
    Expression<double>? completedLng,
    Expression<String>? failureReason,
    Expression<String>? podNotes,
    Expression<String>? podSignedBy,
    Expression<String>? podPhotos,
    Expression<String>? podSignature,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (routeId != null) 'route_id': routeId,
      if (stopTypeId != null) 'stop_type_id': stopTypeId,
      if (sequence != null) 'sequence': sequence,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (locationStatus != null) 'location_status': locationStatus,
      if (recipientName != null) 'recipient_name': recipientName,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (accessCode != null) 'access_code': accessCode,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (orderPin != null) 'order_pin': orderPin,
      if (dwellSeconds != null) 'dwell_seconds': dwellSeconds,
      if (timeWindows != null) 'time_windows': timeWindows,
      if (packageLongitudinal != null)
        'package_longitudinal': packageLongitudinal,
      if (packageSide != null) 'package_side': packageSide,
      if (packageLevel != null) 'package_level': packageLevel,
      if (packageSize != null) 'package_size': packageSize,
      if (packageCount != null) 'package_count': packageCount,
      if (status != null) 'status': status,
      if (legSeconds != null) 'leg_seconds': legSeconds,
      if (legMeters != null) 'leg_meters': legMeters,
      if (legFrom != null) 'leg_from': legFrom,
      if (zoneId != null) 'zone_id': zoneId,
      if (voiceClipId != null) 'voice_clip_id': voiceClipId,
      if (completedAt != null) 'completed_at': completedAt,
      if (completedLat != null) 'completed_lat': completedLat,
      if (completedLng != null) 'completed_lng': completedLng,
      if (failureReason != null) 'failure_reason': failureReason,
      if (podNotes != null) 'pod_notes': podNotes,
      if (podSignedBy != null) 'pod_signed_by': podSignedBy,
      if (podPhotos != null) 'pod_photos': podPhotos,
      if (podSignature != null) 'pod_signature': podSignature,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StopsCompanion copyWith({
    Value<String>? id,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? routeId,
    Value<String?>? stopTypeId,
    Value<int>? sequence,
    Value<String>? address,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<String>? locationStatus,
    Value<String>? recipientName,
    Value<String>? phone,
    Value<String>? notes,
    Value<String>? accessCode,
    Value<String>? referenceNumber,
    Value<String>? orderPin,
    Value<int?>? dwellSeconds,
    Value<String>? timeWindows,
    Value<String>? packageLongitudinal,
    Value<String>? packageSide,
    Value<String>? packageLevel,
    Value<String>? packageSize,
    Value<int>? packageCount,
    Value<String>? status,
    Value<int?>? legSeconds,
    Value<int?>? legMeters,
    Value<String?>? legFrom,
    Value<String?>? zoneId,
    Value<String?>? voiceClipId,
    Value<String?>? completedAt,
    Value<double?>? completedLat,
    Value<double?>? completedLng,
    Value<String>? failureReason,
    Value<String>? podNotes,
    Value<String>? podSignedBy,
    Value<String>? podPhotos,
    Value<String?>? podSignature,
    Value<int>? rowid,
  }) {
    return StopsCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      routeId: routeId ?? this.routeId,
      stopTypeId: stopTypeId ?? this.stopTypeId,
      sequence: sequence ?? this.sequence,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      locationStatus: locationStatus ?? this.locationStatus,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      accessCode: accessCode ?? this.accessCode,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      orderPin: orderPin ?? this.orderPin,
      dwellSeconds: dwellSeconds ?? this.dwellSeconds,
      timeWindows: timeWindows ?? this.timeWindows,
      packageLongitudinal: packageLongitudinal ?? this.packageLongitudinal,
      packageSide: packageSide ?? this.packageSide,
      packageLevel: packageLevel ?? this.packageLevel,
      packageSize: packageSize ?? this.packageSize,
      packageCount: packageCount ?? this.packageCount,
      status: status ?? this.status,
      legSeconds: legSeconds ?? this.legSeconds,
      legMeters: legMeters ?? this.legMeters,
      legFrom: legFrom ?? this.legFrom,
      zoneId: zoneId ?? this.zoneId,
      voiceClipId: voiceClipId ?? this.voiceClipId,
      completedAt: completedAt ?? this.completedAt,
      completedLat: completedLat ?? this.completedLat,
      completedLng: completedLng ?? this.completedLng,
      failureReason: failureReason ?? this.failureReason,
      podNotes: podNotes ?? this.podNotes,
      podSignedBy: podSignedBy ?? this.podSignedBy,
      podPhotos: podPhotos ?? this.podPhotos,
      podSignature: podSignature ?? this.podSignature,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (stopTypeId.present) {
      map['stop_type_id'] = Variable<String>(stopTypeId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (locationStatus.present) {
      map['location_status'] = Variable<String>(locationStatus.value);
    }
    if (recipientName.present) {
      map['recipient_name'] = Variable<String>(recipientName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (accessCode.present) {
      map['access_code'] = Variable<String>(accessCode.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
    }
    if (orderPin.present) {
      map['order_pin'] = Variable<String>(orderPin.value);
    }
    if (dwellSeconds.present) {
      map['dwell_seconds'] = Variable<int>(dwellSeconds.value);
    }
    if (timeWindows.present) {
      map['time_windows'] = Variable<String>(timeWindows.value);
    }
    if (packageLongitudinal.present) {
      map['package_longitudinal'] = Variable<String>(packageLongitudinal.value);
    }
    if (packageSide.present) {
      map['package_side'] = Variable<String>(packageSide.value);
    }
    if (packageLevel.present) {
      map['package_level'] = Variable<String>(packageLevel.value);
    }
    if (packageSize.present) {
      map['package_size'] = Variable<String>(packageSize.value);
    }
    if (packageCount.present) {
      map['package_count'] = Variable<int>(packageCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (legSeconds.present) {
      map['leg_seconds'] = Variable<int>(legSeconds.value);
    }
    if (legMeters.present) {
      map['leg_meters'] = Variable<int>(legMeters.value);
    }
    if (legFrom.present) {
      map['leg_from'] = Variable<String>(legFrom.value);
    }
    if (zoneId.present) {
      map['zone_id'] = Variable<String>(zoneId.value);
    }
    if (voiceClipId.present) {
      map['voice_clip_id'] = Variable<String>(voiceClipId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(completedAt.value);
    }
    if (completedLat.present) {
      map['completed_lat'] = Variable<double>(completedLat.value);
    }
    if (completedLng.present) {
      map['completed_lng'] = Variable<double>(completedLng.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (podNotes.present) {
      map['pod_notes'] = Variable<String>(podNotes.value);
    }
    if (podSignedBy.present) {
      map['pod_signed_by'] = Variable<String>(podSignedBy.value);
    }
    if (podPhotos.present) {
      map['pod_photos'] = Variable<String>(podPhotos.value);
    }
    if (podSignature.present) {
      map['pod_signature'] = Variable<String>(podSignature.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopsCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routeId: $routeId, ')
          ..write('stopTypeId: $stopTypeId, ')
          ..write('sequence: $sequence, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('locationStatus: $locationStatus, ')
          ..write('recipientName: $recipientName, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('accessCode: $accessCode, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('orderPin: $orderPin, ')
          ..write('dwellSeconds: $dwellSeconds, ')
          ..write('timeWindows: $timeWindows, ')
          ..write('packageLongitudinal: $packageLongitudinal, ')
          ..write('packageSide: $packageSide, ')
          ..write('packageLevel: $packageLevel, ')
          ..write('packageSize: $packageSize, ')
          ..write('packageCount: $packageCount, ')
          ..write('status: $status, ')
          ..write('legSeconds: $legSeconds, ')
          ..write('legMeters: $legMeters, ')
          ..write('legFrom: $legFrom, ')
          ..write('zoneId: $zoneId, ')
          ..write('voiceClipId: $voiceClipId, ')
          ..write('completedAt: $completedAt, ')
          ..write('completedLat: $completedLat, ')
          ..write('completedLng: $completedLng, ')
          ..write('failureReason: $failureReason, ')
          ..write('podNotes: $podNotes, ')
          ..write('podSignedBy: $podSignedBy, ')
          ..write('podPhotos: $podPhotos, ')
          ..write('podSignature: $podSignature, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportTemplatesTable extends ImportTemplates
    with TableInfo<$ImportTemplatesTable, ImportTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta(
    'signature',
  );
  @override
  late final GeneratedColumn<String> signature = GeneratedColumn<String>(
    'signature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mappingMeta = const VerificationMeta(
    'mapping',
  );
  @override
  late final GeneratedColumn<String> mapping = GeneratedColumn<String>(
    'mapping',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _headerRowMeta = const VerificationMeta(
    'headerRow',
  );
  @override
  late final GeneratedColumn<int> headerRow = GeneratedColumn<int>(
    'header_row',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    updatedAt,
    name,
    signature,
    mapping,
    headerRow,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    if (data.containsKey('mapping')) {
      context.handle(
        _mappingMeta,
        mapping.isAcceptableOrUnknown(data['mapping']!, _mappingMeta),
      );
    }
    if (data.containsKey('header_row')) {
      context.handle(
        _headerRowMeta,
        headerRow.isAcceptableOrUnknown(data['header_row']!, _headerRowMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature'],
      )!,
      mapping: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mapping'],
      )!,
      headerRow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}header_row'],
      )!,
    );
  }

  @override
  $ImportTemplatesTable createAlias(String alias) {
    return $ImportTemplatesTable(attachedDatabase, alias);
  }
}

class ImportTemplateRow extends DataClass
    implements Insertable<ImportTemplateRow> {
  final String id;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String signature;

  /// JSON object: stop field → column index.
  final String mapping;
  final int headerRow;
  const ImportTemplateRow({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.signature,
    required this.mapping,
    required this.headerRow,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['name'] = Variable<String>(name);
    map['signature'] = Variable<String>(signature);
    map['mapping'] = Variable<String>(mapping);
    map['header_row'] = Variable<int>(headerRow);
    return map;
  }

  ImportTemplatesCompanion toCompanion(bool nullToAbsent) {
    return ImportTemplatesCompanion(
      id: Value(id),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      signature: Value(signature),
      mapping: Value(mapping),
      headerRow: Value(headerRow),
    );
  }

  factory ImportTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportTemplateRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      signature: serializer.fromJson<String>(json['signature']),
      mapping: serializer.fromJson<String>(json['mapping']),
      headerRow: serializer.fromJson<int>(json['headerRow']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'signature': serializer.toJson<String>(signature),
      'mapping': serializer.toJson<String>(mapping),
      'headerRow': serializer.toJson<int>(headerRow),
    };
  }

  ImportTemplateRow copyWith({
    String? id,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    String? signature,
    String? mapping,
    int? headerRow,
  }) => ImportTemplateRow(
    id: id ?? this.id,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    signature: signature ?? this.signature,
    mapping: mapping ?? this.mapping,
    headerRow: headerRow ?? this.headerRow,
  );
  ImportTemplateRow copyWithCompanion(ImportTemplatesCompanion data) {
    return ImportTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      signature: data.signature.present ? data.signature.value : this.signature,
      mapping: data.mapping.present ? data.mapping.value : this.mapping,
      headerRow: data.headerRow.present ? data.headerRow.value : this.headerRow,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportTemplateRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('signature: $signature, ')
          ..write('mapping: $mapping, ')
          ..write('headerRow: $headerRow')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    version,
    createdAt,
    updatedAt,
    name,
    signature,
    mapping,
    headerRow,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportTemplateRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.signature == this.signature &&
          other.mapping == this.mapping &&
          other.headerRow == this.headerRow);
}

class ImportTemplatesCompanion extends UpdateCompanion<ImportTemplateRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<String> signature;
  final Value<String> mapping;
  final Value<int> headerRow;
  final Value<int> rowid;
  const ImportTemplatesCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.signature = const Value.absent(),
    this.mapping = const Value.absent(),
    this.headerRow = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportTemplatesCompanion.insert({
    required String id,
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.name = const Value.absent(),
    required String signature,
    this.mapping = const Value.absent(),
    this.headerRow = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       signature = Value(signature);
  static Insertable<ImportTemplateRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? signature,
    Expression<String>? mapping,
    Expression<int>? headerRow,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (signature != null) 'signature': signature,
      if (mapping != null) 'mapping': mapping,
      if (headerRow != null) 'header_row': headerRow,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportTemplatesCompanion copyWith({
    Value<String>? id,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<String>? signature,
    Value<String>? mapping,
    Value<int>? headerRow,
    Value<int>? rowid,
  }) {
    return ImportTemplatesCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      signature: signature ?? this.signature,
      mapping: mapping ?? this.mapping,
      headerRow: headerRow ?? this.headerRow,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (signature.present) {
      map['signature'] = Variable<String>(signature.value);
    }
    if (mapping.present) {
      map['mapping'] = Variable<String>(mapping.value);
    }
    if (headerRow.present) {
      map['header_row'] = Variable<int>(headerRow.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('signature: $signature, ')
          ..write('mapping: $mapping, ')
          ..write('headerRow: $headerRow, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VoiceClipsTable extends VoiceClips
    with TableInfo<$VoiceClipsTable, VoiceClipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceClipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stopsCreatedMeta = const VerificationMeta(
    'stopsCreated',
  );
  @override
  late final GeneratedColumn<bool> stopsCreated = GeneratedColumn<bool>(
    'stops_created',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stops_created" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    updatedAt,
    routeId,
    durationMs,
    status,
    transcript,
    localPath,
    stopsCreated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_clips';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceClipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('stops_created')) {
      context.handle(
        _stopsCreatedMeta,
        stopsCreated.isAcceptableOrUnknown(
          data['stops_created']!,
          _stopsCreatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceClipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceClipRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      stopsCreated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stops_created'],
      )!,
    );
  }

  @override
  $VoiceClipsTable createAlias(String alias) {
    return $VoiceClipsTable(attachedDatabase, alias);
  }
}

class VoiceClipRow extends DataClass implements Insertable<VoiceClipRow> {
  final String id;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String routeId;
  final int durationMs;

  /// pending (not uploaded), uploaded (waiting for text), done, failed.
  final String status;
  final String transcript;
  final String? localPath;

  /// Set once the addresses in the transcript have been turned into stops.
  final bool stopsCreated;
  const VoiceClipRow({
    required this.id,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    required this.routeId,
    required this.durationMs,
    required this.status,
    required this.transcript,
    this.localPath,
    required this.stopsCreated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['route_id'] = Variable<String>(routeId);
    map['duration_ms'] = Variable<int>(durationMs);
    map['status'] = Variable<String>(status);
    map['transcript'] = Variable<String>(transcript);
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    map['stops_created'] = Variable<bool>(stopsCreated);
    return map;
  }

  VoiceClipsCompanion toCompanion(bool nullToAbsent) {
    return VoiceClipsCompanion(
      id: Value(id),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      routeId: Value(routeId),
      durationMs: Value(durationMs),
      status: Value(status),
      transcript: Value(transcript),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      stopsCreated: Value(stopsCreated),
    );
  }

  factory VoiceClipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceClipRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      routeId: serializer.fromJson<String>(json['routeId']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      status: serializer.fromJson<String>(json['status']),
      transcript: serializer.fromJson<String>(json['transcript']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      stopsCreated: serializer.fromJson<bool>(json['stopsCreated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'routeId': serializer.toJson<String>(routeId),
      'durationMs': serializer.toJson<int>(durationMs),
      'status': serializer.toJson<String>(status),
      'transcript': serializer.toJson<String>(transcript),
      'localPath': serializer.toJson<String?>(localPath),
      'stopsCreated': serializer.toJson<bool>(stopsCreated),
    };
  }

  VoiceClipRow copyWith({
    String? id,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? routeId,
    int? durationMs,
    String? status,
    String? transcript,
    Value<String?> localPath = const Value.absent(),
    bool? stopsCreated,
  }) => VoiceClipRow(
    id: id ?? this.id,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    routeId: routeId ?? this.routeId,
    durationMs: durationMs ?? this.durationMs,
    status: status ?? this.status,
    transcript: transcript ?? this.transcript,
    localPath: localPath.present ? localPath.value : this.localPath,
    stopsCreated: stopsCreated ?? this.stopsCreated,
  );
  VoiceClipRow copyWithCompanion(VoiceClipsCompanion data) {
    return VoiceClipRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      status: data.status.present ? data.status.value : this.status,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      stopsCreated: data.stopsCreated.present
          ? data.stopsCreated.value
          : this.stopsCreated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceClipRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routeId: $routeId, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('transcript: $transcript, ')
          ..write('localPath: $localPath, ')
          ..write('stopsCreated: $stopsCreated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    version,
    createdAt,
    updatedAt,
    routeId,
    durationMs,
    status,
    transcript,
    localPath,
    stopsCreated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceClipRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.routeId == this.routeId &&
          other.durationMs == this.durationMs &&
          other.status == this.status &&
          other.transcript == this.transcript &&
          other.localPath == this.localPath &&
          other.stopsCreated == this.stopsCreated);
}

class VoiceClipsCompanion extends UpdateCompanion<VoiceClipRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> routeId;
  final Value<int> durationMs;
  final Value<String> status;
  final Value<String> transcript;
  final Value<String?> localPath;
  final Value<bool> stopsCreated;
  final Value<int> rowid;
  const VoiceClipsCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.routeId = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.transcript = const Value.absent(),
    this.localPath = const Value.absent(),
    this.stopsCreated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoiceClipsCompanion.insert({
    required String id,
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required String routeId,
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.transcript = const Value.absent(),
    this.localPath = const Value.absent(),
    this.stopsCreated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       routeId = Value(routeId);
  static Insertable<VoiceClipRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? routeId,
    Expression<int>? durationMs,
    Expression<String>? status,
    Expression<String>? transcript,
    Expression<String>? localPath,
    Expression<bool>? stopsCreated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (routeId != null) 'route_id': routeId,
      if (durationMs != null) 'duration_ms': durationMs,
      if (status != null) 'status': status,
      if (transcript != null) 'transcript': transcript,
      if (localPath != null) 'local_path': localPath,
      if (stopsCreated != null) 'stops_created': stopsCreated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoiceClipsCompanion copyWith({
    Value<String>? id,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? routeId,
    Value<int>? durationMs,
    Value<String>? status,
    Value<String>? transcript,
    Value<String?>? localPath,
    Value<bool>? stopsCreated,
    Value<int>? rowid,
  }) {
    return VoiceClipsCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      routeId: routeId ?? this.routeId,
      durationMs: durationMs ?? this.durationMs,
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      localPath: localPath ?? this.localPath,
      stopsCreated: stopsCreated ?? this.stopsCreated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (stopsCreated.present) {
      map['stops_created'] = Variable<bool>(stopsCreated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceClipsCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('routeId: $routeId, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('transcript: $transcript, ')
          ..write('localPath: $localPath, ')
          ..write('stopsCreated: $stopsCreated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PodFilesTable extends PodFiles
    with TableInfo<$PodFilesTable, PodFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PodFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _uploadedMeta = const VerificationMeta(
    'uploaded',
  );
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    stopId,
    kind,
    localPath,
    uploaded,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pod_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<PodFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PodFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PodFileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PodFilesTable createAlias(String alias) {
    return $PodFilesTable(attachedDatabase, alias);
  }
}

class PodFileRow extends DataClass implements Insertable<PodFileRow> {
  final String id;
  final String stopId;

  /// photo or signature.
  final String kind;
  final String localPath;
  final bool uploaded;
  final DateTime createdAt;
  const PodFileRow({
    required this.id,
    required this.stopId,
    required this.kind,
    required this.localPath,
    required this.uploaded,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['stop_id'] = Variable<String>(stopId);
    map['kind'] = Variable<String>(kind);
    map['local_path'] = Variable<String>(localPath);
    map['uploaded'] = Variable<bool>(uploaded);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PodFilesCompanion toCompanion(bool nullToAbsent) {
    return PodFilesCompanion(
      id: Value(id),
      stopId: Value(stopId),
      kind: Value(kind),
      localPath: Value(localPath),
      uploaded: Value(uploaded),
      createdAt: Value(createdAt),
    );
  }

  factory PodFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PodFileRow(
      id: serializer.fromJson<String>(json['id']),
      stopId: serializer.fromJson<String>(json['stopId']),
      kind: serializer.fromJson<String>(json['kind']),
      localPath: serializer.fromJson<String>(json['localPath']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'stopId': serializer.toJson<String>(stopId),
      'kind': serializer.toJson<String>(kind),
      'localPath': serializer.toJson<String>(localPath),
      'uploaded': serializer.toJson<bool>(uploaded),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PodFileRow copyWith({
    String? id,
    String? stopId,
    String? kind,
    String? localPath,
    bool? uploaded,
    DateTime? createdAt,
  }) => PodFileRow(
    id: id ?? this.id,
    stopId: stopId ?? this.stopId,
    kind: kind ?? this.kind,
    localPath: localPath ?? this.localPath,
    uploaded: uploaded ?? this.uploaded,
    createdAt: createdAt ?? this.createdAt,
  );
  PodFileRow copyWithCompanion(PodFilesCompanion data) {
    return PodFileRow(
      id: data.id.present ? data.id.value : this.id,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      kind: data.kind.present ? data.kind.value : this.kind,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PodFileRow(')
          ..write('id: $id, ')
          ..write('stopId: $stopId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('uploaded: $uploaded, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, stopId, kind, localPath, uploaded, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PodFileRow &&
          other.id == this.id &&
          other.stopId == this.stopId &&
          other.kind == this.kind &&
          other.localPath == this.localPath &&
          other.uploaded == this.uploaded &&
          other.createdAt == this.createdAt);
}

class PodFilesCompanion extends UpdateCompanion<PodFileRow> {
  final Value<String> id;
  final Value<String> stopId;
  final Value<String> kind;
  final Value<String> localPath;
  final Value<bool> uploaded;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PodFilesCompanion({
    this.id = const Value.absent(),
    this.stopId = const Value.absent(),
    this.kind = const Value.absent(),
    this.localPath = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PodFilesCompanion.insert({
    required String id,
    required String stopId,
    required String kind,
    required String localPath,
    this.uploaded = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       stopId = Value(stopId),
       kind = Value(kind),
       localPath = Value(localPath),
       createdAt = Value(createdAt);
  static Insertable<PodFileRow> custom({
    Expression<String>? id,
    Expression<String>? stopId,
    Expression<String>? kind,
    Expression<String>? localPath,
    Expression<bool>? uploaded,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stopId != null) 'stop_id': stopId,
      if (kind != null) 'kind': kind,
      if (localPath != null) 'local_path': localPath,
      if (uploaded != null) 'uploaded': uploaded,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PodFilesCompanion copyWith({
    Value<String>? id,
    Value<String>? stopId,
    Value<String>? kind,
    Value<String>? localPath,
    Value<bool>? uploaded,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PodFilesCompanion(
      id: id ?? this.id,
      stopId: stopId ?? this.stopId,
      kind: kind ?? this.kind,
      localPath: localPath ?? this.localPath,
      uploaded: uploaded ?? this.uploaded,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PodFilesCompanion(')
          ..write('id: $id, ')
          ..write('stopId: $stopId, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('uploaded: $uploaded, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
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
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    mutationId,
    entity,
    op,
    entityId,
    fields,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(
        _fieldsMeta,
        fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String mutationId;
  final String entity;
  final String op;
  final String entityId;

  /// JSON object of the changed fields.
  final String fields;
  final DateTime createdAt;
  const OutboxRow({
    required this.seq,
    required this.mutationId,
    required this.entity,
    required this.op,
    required this.entityId,
    required this.fields,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['mutation_id'] = Variable<String>(mutationId);
    map['entity'] = Variable<String>(entity);
    map['op'] = Variable<String>(op);
    map['entity_id'] = Variable<String>(entityId);
    map['fields'] = Variable<String>(fields);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      mutationId: Value(mutationId),
      entity: Value(entity),
      op: Value(op),
      entityId: Value(entityId),
      fields: Value(fields),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      entity: serializer.fromJson<String>(json['entity']),
      op: serializer.fromJson<String>(json['op']),
      entityId: serializer.fromJson<String>(json['entityId']),
      fields: serializer.fromJson<String>(json['fields']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'mutationId': serializer.toJson<String>(mutationId),
      'entity': serializer.toJson<String>(entity),
      'op': serializer.toJson<String>(op),
      'entityId': serializer.toJson<String>(entityId),
      'fields': serializer.toJson<String>(fields),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? mutationId,
    String? entity,
    String? op,
    String? entityId,
    String? fields,
    DateTime? createdAt,
  }) => OutboxRow(
    seq: seq ?? this.seq,
    mutationId: mutationId ?? this.mutationId,
    entity: entity ?? this.entity,
    op: op ?? this.op,
    entityId: entityId ?? this.entityId,
    fields: fields ?? this.fields,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      entity: data.entity.present ? data.entity.value : this.entity,
      op: data.op.present ? data.op.value : this.op,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      fields: data.fields.present ? data.fields.value : this.fields,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('fields: $fields, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, mutationId, entity, op, entityId, fields, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.mutationId == this.mutationId &&
          other.entity == this.entity &&
          other.op == this.op &&
          other.entityId == this.entityId &&
          other.fields == this.fields &&
          other.createdAt == this.createdAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> mutationId;
  final Value<String> entity;
  final Value<String> op;
  final Value<String> entityId;
  final Value<String> fields;
  final Value<DateTime> createdAt;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.entity = const Value.absent(),
    this.op = const Value.absent(),
    this.entityId = const Value.absent(),
    this.fields = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String mutationId,
    required String entity,
    required String op,
    required String entityId,
    this.fields = const Value.absent(),
    required DateTime createdAt,
  }) : mutationId = Value(mutationId),
       entity = Value(entity),
       op = Value(op),
       entityId = Value(entityId),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? mutationId,
    Expression<String>? entity,
    Expression<String>? op,
    Expression<String>? entityId,
    Expression<String>? fields,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (mutationId != null) 'mutation_id': mutationId,
      if (entity != null) 'entity': entity,
      if (op != null) 'op': op,
      if (entityId != null) 'entity_id': entityId,
      if (fields != null) 'fields': fields,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? mutationId,
    Value<String>? entity,
    Value<String>? op,
    Value<String>? entityId,
    Value<String>? fields,
    Value<DateTime>? createdAt,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      mutationId: mutationId ?? this.mutationId,
      entity: entity ?? this.entity,
      op: op ?? this.op,
      entityId: entityId ?? this.entityId,
      fields: fields ?? this.fields,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('fields: $fields, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RejectionsTable extends Rejections
    with TableInfo<$RejectionsTable, RejectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RejectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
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
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rejectedAtMeta = const VerificationMeta(
    'rejectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> rejectedAt = GeneratedColumn<DateTime>(
    'rejected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    mutationId,
    entity,
    op,
    entityId,
    fields,
    error,
    message,
    rejectedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rejections';
  @override
  VerificationContext validateIntegrity(
    Insertable<RejectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(
        _fieldsMeta,
        fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    } else if (isInserting) {
      context.missing(_errorMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('rejected_at')) {
      context.handle(
        _rejectedAtMeta,
        rejectedAt.isAcceptableOrUnknown(data['rejected_at']!, _rejectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_rejectedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mutationId};
  @override
  RejectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RejectionRow(
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      rejectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rejected_at'],
      )!,
    );
  }

  @override
  $RejectionsTable createAlias(String alias) {
    return $RejectionsTable(attachedDatabase, alias);
  }
}

class RejectionRow extends DataClass implements Insertable<RejectionRow> {
  final String mutationId;
  final String entity;
  final String op;
  final String entityId;
  final String fields;
  final String error;
  final String message;
  final DateTime rejectedAt;
  const RejectionRow({
    required this.mutationId,
    required this.entity,
    required this.op,
    required this.entityId,
    required this.fields,
    required this.error,
    required this.message,
    required this.rejectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mutation_id'] = Variable<String>(mutationId);
    map['entity'] = Variable<String>(entity);
    map['op'] = Variable<String>(op);
    map['entity_id'] = Variable<String>(entityId);
    map['fields'] = Variable<String>(fields);
    map['error'] = Variable<String>(error);
    map['message'] = Variable<String>(message);
    map['rejected_at'] = Variable<DateTime>(rejectedAt);
    return map;
  }

  RejectionsCompanion toCompanion(bool nullToAbsent) {
    return RejectionsCompanion(
      mutationId: Value(mutationId),
      entity: Value(entity),
      op: Value(op),
      entityId: Value(entityId),
      fields: Value(fields),
      error: Value(error),
      message: Value(message),
      rejectedAt: Value(rejectedAt),
    );
  }

  factory RejectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RejectionRow(
      mutationId: serializer.fromJson<String>(json['mutationId']),
      entity: serializer.fromJson<String>(json['entity']),
      op: serializer.fromJson<String>(json['op']),
      entityId: serializer.fromJson<String>(json['entityId']),
      fields: serializer.fromJson<String>(json['fields']),
      error: serializer.fromJson<String>(json['error']),
      message: serializer.fromJson<String>(json['message']),
      rejectedAt: serializer.fromJson<DateTime>(json['rejectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mutationId': serializer.toJson<String>(mutationId),
      'entity': serializer.toJson<String>(entity),
      'op': serializer.toJson<String>(op),
      'entityId': serializer.toJson<String>(entityId),
      'fields': serializer.toJson<String>(fields),
      'error': serializer.toJson<String>(error),
      'message': serializer.toJson<String>(message),
      'rejectedAt': serializer.toJson<DateTime>(rejectedAt),
    };
  }

  RejectionRow copyWith({
    String? mutationId,
    String? entity,
    String? op,
    String? entityId,
    String? fields,
    String? error,
    String? message,
    DateTime? rejectedAt,
  }) => RejectionRow(
    mutationId: mutationId ?? this.mutationId,
    entity: entity ?? this.entity,
    op: op ?? this.op,
    entityId: entityId ?? this.entityId,
    fields: fields ?? this.fields,
    error: error ?? this.error,
    message: message ?? this.message,
    rejectedAt: rejectedAt ?? this.rejectedAt,
  );
  RejectionRow copyWithCompanion(RejectionsCompanion data) {
    return RejectionRow(
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      entity: data.entity.present ? data.entity.value : this.entity,
      op: data.op.present ? data.op.value : this.op,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      fields: data.fields.present ? data.fields.value : this.fields,
      error: data.error.present ? data.error.value : this.error,
      message: data.message.present ? data.message.value : this.message,
      rejectedAt: data.rejectedAt.present
          ? data.rejectedAt.value
          : this.rejectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RejectionRow(')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('fields: $fields, ')
          ..write('error: $error, ')
          ..write('message: $message, ')
          ..write('rejectedAt: $rejectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mutationId,
    entity,
    op,
    entityId,
    fields,
    error,
    message,
    rejectedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RejectionRow &&
          other.mutationId == this.mutationId &&
          other.entity == this.entity &&
          other.op == this.op &&
          other.entityId == this.entityId &&
          other.fields == this.fields &&
          other.error == this.error &&
          other.message == this.message &&
          other.rejectedAt == this.rejectedAt);
}

class RejectionsCompanion extends UpdateCompanion<RejectionRow> {
  final Value<String> mutationId;
  final Value<String> entity;
  final Value<String> op;
  final Value<String> entityId;
  final Value<String> fields;
  final Value<String> error;
  final Value<String> message;
  final Value<DateTime> rejectedAt;
  final Value<int> rowid;
  const RejectionsCompanion({
    this.mutationId = const Value.absent(),
    this.entity = const Value.absent(),
    this.op = const Value.absent(),
    this.entityId = const Value.absent(),
    this.fields = const Value.absent(),
    this.error = const Value.absent(),
    this.message = const Value.absent(),
    this.rejectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RejectionsCompanion.insert({
    required String mutationId,
    required String entity,
    required String op,
    required String entityId,
    required String fields,
    required String error,
    required String message,
    required DateTime rejectedAt,
    this.rowid = const Value.absent(),
  }) : mutationId = Value(mutationId),
       entity = Value(entity),
       op = Value(op),
       entityId = Value(entityId),
       fields = Value(fields),
       error = Value(error),
       message = Value(message),
       rejectedAt = Value(rejectedAt);
  static Insertable<RejectionRow> custom({
    Expression<String>? mutationId,
    Expression<String>? entity,
    Expression<String>? op,
    Expression<String>? entityId,
    Expression<String>? fields,
    Expression<String>? error,
    Expression<String>? message,
    Expression<DateTime>? rejectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mutationId != null) 'mutation_id': mutationId,
      if (entity != null) 'entity': entity,
      if (op != null) 'op': op,
      if (entityId != null) 'entity_id': entityId,
      if (fields != null) 'fields': fields,
      if (error != null) 'error': error,
      if (message != null) 'message': message,
      if (rejectedAt != null) 'rejected_at': rejectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RejectionsCompanion copyWith({
    Value<String>? mutationId,
    Value<String>? entity,
    Value<String>? op,
    Value<String>? entityId,
    Value<String>? fields,
    Value<String>? error,
    Value<String>? message,
    Value<DateTime>? rejectedAt,
    Value<int>? rowid,
  }) {
    return RejectionsCompanion(
      mutationId: mutationId ?? this.mutationId,
      entity: entity ?? this.entity,
      op: op ?? this.op,
      entityId: entityId ?? this.entityId,
      fields: fields ?? this.fields,
      error: error ?? this.error,
      message: message ?? this.message,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (rejectedAt.present) {
      map['rejected_at'] = Variable<DateTime>(rejectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RejectionsCompanion(')
          ..write('mutationId: $mutationId, ')
          ..write('entity: $entity, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('fields: $fields, ')
          ..write('error: $error, ')
          ..write('message: $message, ')
          ..write('rejectedAt: $rejectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvTable extends Kv with TableInfo<$KvTable, KvRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KvTable createAlias(String alias) {
    return $KvTable(attachedDatabase, alias);
  }
}

class KvRow extends DataClass implements Insertable<KvRow> {
  final String key;
  final String value;
  const KvRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KvRow copyWith({String? key, String? value}) =>
      KvRow(key: key ?? this.key, value: value ?? this.value);
  KvRow copyWithCompanion(KvCompanion data) {
    return KvRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KvRow && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KvRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KvCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StopTypesTable stopTypes = $StopTypesTable(this);
  late final $RoutesTable routes = $RoutesTable(this);
  late final $StopsTable stops = $StopsTable(this);
  late final $ImportTemplatesTable importTemplates = $ImportTemplatesTable(
    this,
  );
  late final $VoiceClipsTable voiceClips = $VoiceClipsTable(this);
  late final $PodFilesTable podFiles = $PodFilesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $RejectionsTable rejections = $RejectionsTable(this);
  late final $KvTable kv = $KvTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stopTypes,
    routes,
    stops,
    importTemplates,
    voiceClips,
    podFiles,
    outbox,
    rejections,
    kv,
  ];
}

typedef $$StopTypesTableCreateCompanionBuilder = StopTypesCompanion Function({
  required String id,
  Value<int> version,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String name,
  Value<String> kind,
  Value<bool> builtIn,
  Value<String> color,
  Value<String> defaultOrderPin,
  Value<int?> defaultDwellSeconds,
  Value<String?> defaultWindowStart,
  Value<String?> defaultWindowEnd,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$StopTypesTableUpdateCompanionBuilder = StopTypesCompanion Function({
  Value<String> id,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<String> kind,
  Value<bool> builtIn,
  Value<String> color,
  Value<String> defaultOrderPin,
  Value<int?> defaultDwellSeconds,
  Value<String?> defaultWindowStart,
  Value<String?> defaultWindowEnd,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$StopTypesTableFilterComposer
    extends Composer<_$AppDatabase, $StopTypesTable> {
  $$StopTypesTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultOrderPin => $composableBuilder(
    column: $table.defaultOrderPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultWindowStart => $composableBuilder(
    column: $table.defaultWindowStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultWindowEnd => $composableBuilder(
    column: $table.defaultWindowEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StopTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $StopTypesTable> {
  $$StopTypesTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultOrderPin => $composableBuilder(
    column: $table.defaultOrderPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultWindowStart => $composableBuilder(
    column: $table.defaultWindowStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultWindowEnd => $composableBuilder(
    column: $table.defaultWindowEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopTypesTable> {
  $$StopTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get defaultOrderPin => $composableBuilder(
    column: $table.defaultOrderPin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultWindowStart => $composableBuilder(
    column: $table.defaultWindowStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultWindowEnd => $composableBuilder(
    column: $table.defaultWindowEnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$StopTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopTypesTable,
          StopTypeRow,
          $$StopTypesTableFilterComposer,
          $$StopTypesTableOrderingComposer,
          $$StopTypesTableAnnotationComposer,
          $$StopTypesTableCreateCompanionBuilder,
          $$StopTypesTableUpdateCompanionBuilder,
          (
            StopTypeRow,
            BaseReferences<_$AppDatabase, $StopTypesTable, StopTypeRow>,
          ),
          StopTypeRow,
          PrefetchHooks Function()
        > {
  $$StopTypesTableTableManager(_$AppDatabase db, $StopTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> defaultOrderPin = const Value.absent(),
                Value<int?> defaultDwellSeconds = const Value.absent(),
                Value<String?> defaultWindowStart = const Value.absent(),
                Value<String?> defaultWindowEnd = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopTypesCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                kind: kind,
                builtIn: builtIn,
                color: color,
                defaultOrderPin: defaultOrderPin,
                defaultDwellSeconds: defaultDwellSeconds,
                defaultWindowStart: defaultWindowStart,
                defaultWindowEnd: defaultWindowEnd,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                Value<String> kind = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> defaultOrderPin = const Value.absent(),
                Value<int?> defaultDwellSeconds = const Value.absent(),
                Value<String?> defaultWindowStart = const Value.absent(),
                Value<String?> defaultWindowEnd = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopTypesCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                kind: kind,
                builtIn: builtIn,
                color: color,
                defaultOrderPin: defaultOrderPin,
                defaultDwellSeconds: defaultDwellSeconds,
                defaultWindowStart: defaultWindowStart,
                defaultWindowEnd: defaultWindowEnd,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopTypesTable, StopTypeRow>(table),
                  BaseReferences<_$AppDatabase, $StopTypesTable, StopTypeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StopTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopTypesTable,
      StopTypeRow,
      $$StopTypesTableFilterComposer,
      $$StopTypesTableOrderingComposer,
      $$StopTypesTableAnnotationComposer,
      $$StopTypesTableCreateCompanionBuilder,
      $$StopTypesTableUpdateCompanionBuilder,
      (
        StopTypeRow,
        BaseReferences<_$AppDatabase, $StopTypesTable, StopTypeRow>,
      ),
      StopTypeRow,
      PrefetchHooks Function()
    >;
typedef $$RoutesTableCreateCompanionBuilder = RoutesCompanion Function({
  required String id,
  Value<int> version,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String name,
  required String routeDate,
  Value<String> status,
  Value<String> notes,
  Value<String> startMode,
  Value<double?> startLat,
  Value<double?> startLng,
  Value<String?> startAddress,
  Value<String> endMode,
  Value<double?> endLat,
  Value<double?> endLng,
  Value<String?> endAddress,
  Value<String?> startTime,
  Value<String> breaks,
  Value<String> zones,
  Value<String> orderMode,
  Value<String?> optimizedAt,
  Value<int> defaultDwellSeconds,
  Value<int?> planMeters,
  Value<int?> planDriveSeconds,
  Value<bool> planEstimated,
  Value<String?> sourceRouteId,
  Value<int> rowid,
});
typedef $$RoutesTableUpdateCompanionBuilder = RoutesCompanion Function({
  Value<String> id,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<String> routeDate,
  Value<String> status,
  Value<String> notes,
  Value<String> startMode,
  Value<double?> startLat,
  Value<double?> startLng,
  Value<String?> startAddress,
  Value<String> endMode,
  Value<double?> endLat,
  Value<double?> endLng,
  Value<String?> endAddress,
  Value<String?> startTime,
  Value<String> breaks,
  Value<String> zones,
  Value<String> orderMode,
  Value<String?> optimizedAt,
  Value<int> defaultDwellSeconds,
  Value<int?> planMeters,
  Value<int?> planDriveSeconds,
  Value<bool> planEstimated,
  Value<String?> sourceRouteId,
  Value<int> rowid,
});

class $$RoutesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeDate => $composableBuilder(
    column: $table.routeDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startMode => $composableBuilder(
    column: $table.startMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startLng => $composableBuilder(
    column: $table.startLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endMode => $composableBuilder(
    column: $table.endMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endLng => $composableBuilder(
    column: $table.endLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breaks => $composableBuilder(
    column: $table.breaks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zones => $composableBuilder(
    column: $table.zones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderMode => $composableBuilder(
    column: $table.orderMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optimizedAt => $composableBuilder(
    column: $table.optimizedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planMeters => $composableBuilder(
    column: $table.planMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planDriveSeconds => $composableBuilder(
    column: $table.planDriveSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planEstimated => $composableBuilder(
    column: $table.planEstimated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRouteId => $composableBuilder(
    column: $table.sourceRouteId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeDate => $composableBuilder(
    column: $table.routeDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startMode => $composableBuilder(
    column: $table.startMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLat => $composableBuilder(
    column: $table.startLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startLng => $composableBuilder(
    column: $table.startLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endMode => $composableBuilder(
    column: $table.endMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLat => $composableBuilder(
    column: $table.endLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endLng => $composableBuilder(
    column: $table.endLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breaks => $composableBuilder(
    column: $table.breaks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zones => $composableBuilder(
    column: $table.zones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderMode => $composableBuilder(
    column: $table.orderMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optimizedAt => $composableBuilder(
    column: $table.optimizedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planMeters => $composableBuilder(
    column: $table.planMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planDriveSeconds => $composableBuilder(
    column: $table.planDriveSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planEstimated => $composableBuilder(
    column: $table.planEstimated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRouteId => $composableBuilder(
    column: $table.sourceRouteId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutesTable> {
  $$RoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get routeDate =>
      $composableBuilder(column: $table.routeDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get startMode =>
      $composableBuilder(column: $table.startMode, builder: (column) => column);

  GeneratedColumn<double> get startLat =>
      $composableBuilder(column: $table.startLat, builder: (column) => column);

  GeneratedColumn<double> get startLng =>
      $composableBuilder(column: $table.startLng, builder: (column) => column);

  GeneratedColumn<String> get startAddress => $composableBuilder(
    column: $table.startAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endMode =>
      $composableBuilder(column: $table.endMode, builder: (column) => column);

  GeneratedColumn<double> get endLat =>
      $composableBuilder(column: $table.endLat, builder: (column) => column);

  GeneratedColumn<double> get endLng =>
      $composableBuilder(column: $table.endLng, builder: (column) => column);

  GeneratedColumn<String> get endAddress => $composableBuilder(
    column: $table.endAddress,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<String> get breaks =>
      $composableBuilder(column: $table.breaks, builder: (column) => column);

  GeneratedColumn<String> get zones =>
      $composableBuilder(column: $table.zones, builder: (column) => column);

  GeneratedColumn<String> get orderMode =>
      $composableBuilder(column: $table.orderMode, builder: (column) => column);

  GeneratedColumn<String> get optimizedAt => $composableBuilder(
    column: $table.optimizedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDwellSeconds => $composableBuilder(
    column: $table.defaultDwellSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planMeters => $composableBuilder(
    column: $table.planMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planDriveSeconds => $composableBuilder(
    column: $table.planDriveSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get planEstimated => $composableBuilder(
    column: $table.planEstimated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceRouteId => $composableBuilder(
    column: $table.sourceRouteId,
    builder: (column) => column,
  );
}

class $$RoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutesTable,
          RouteRow,
          $$RoutesTableFilterComposer,
          $$RoutesTableOrderingComposer,
          $$RoutesTableAnnotationComposer,
          $$RoutesTableCreateCompanionBuilder,
          $$RoutesTableUpdateCompanionBuilder,
          (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
          RouteRow,
          PrefetchHooks Function()
        > {
  $$RoutesTableTableManager(_$AppDatabase db, $RoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> routeDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> startMode = const Value.absent(),
                Value<double?> startLat = const Value.absent(),
                Value<double?> startLng = const Value.absent(),
                Value<String?> startAddress = const Value.absent(),
                Value<String> endMode = const Value.absent(),
                Value<double?> endLat = const Value.absent(),
                Value<double?> endLng = const Value.absent(),
                Value<String?> endAddress = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String> breaks = const Value.absent(),
                Value<String> zones = const Value.absent(),
                Value<String> orderMode = const Value.absent(),
                Value<String?> optimizedAt = const Value.absent(),
                Value<int> defaultDwellSeconds = const Value.absent(),
                Value<int?> planMeters = const Value.absent(),
                Value<int?> planDriveSeconds = const Value.absent(),
                Value<bool> planEstimated = const Value.absent(),
                Value<String?> sourceRouteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutesCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                routeDate: routeDate,
                status: status,
                notes: notes,
                startMode: startMode,
                startLat: startLat,
                startLng: startLng,
                startAddress: startAddress,
                endMode: endMode,
                endLat: endLat,
                endLng: endLng,
                endAddress: endAddress,
                startTime: startTime,
                breaks: breaks,
                zones: zones,
                orderMode: orderMode,
                optimizedAt: optimizedAt,
                defaultDwellSeconds: defaultDwellSeconds,
                planMeters: planMeters,
                planDriveSeconds: planDriveSeconds,
                planEstimated: planEstimated,
                sourceRouteId: sourceRouteId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                required String routeDate,
                Value<String> status = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> startMode = const Value.absent(),
                Value<double?> startLat = const Value.absent(),
                Value<double?> startLng = const Value.absent(),
                Value<String?> startAddress = const Value.absent(),
                Value<String> endMode = const Value.absent(),
                Value<double?> endLat = const Value.absent(),
                Value<double?> endLng = const Value.absent(),
                Value<String?> endAddress = const Value.absent(),
                Value<String?> startTime = const Value.absent(),
                Value<String> breaks = const Value.absent(),
                Value<String> zones = const Value.absent(),
                Value<String> orderMode = const Value.absent(),
                Value<String?> optimizedAt = const Value.absent(),
                Value<int> defaultDwellSeconds = const Value.absent(),
                Value<int?> planMeters = const Value.absent(),
                Value<int?> planDriveSeconds = const Value.absent(),
                Value<bool> planEstimated = const Value.absent(),
                Value<String?> sourceRouteId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutesCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                routeDate: routeDate,
                status: status,
                notes: notes,
                startMode: startMode,
                startLat: startLat,
                startLng: startLng,
                startAddress: startAddress,
                endMode: endMode,
                endLat: endLat,
                endLng: endLng,
                endAddress: endAddress,
                startTime: startTime,
                breaks: breaks,
                zones: zones,
                orderMode: orderMode,
                optimizedAt: optimizedAt,
                defaultDwellSeconds: defaultDwellSeconds,
                planMeters: planMeters,
                planDriveSeconds: planDriveSeconds,
                planEstimated: planEstimated,
                sourceRouteId: sourceRouteId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutesTable, RouteRow>(table),
                  BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutesTable,
      RouteRow,
      $$RoutesTableFilterComposer,
      $$RoutesTableOrderingComposer,
      $$RoutesTableAnnotationComposer,
      $$RoutesTableCreateCompanionBuilder,
      $$RoutesTableUpdateCompanionBuilder,
      (RouteRow, BaseReferences<_$AppDatabase, $RoutesTable, RouteRow>),
      RouteRow,
      PrefetchHooks Function()
    >;
typedef $$StopsTableCreateCompanionBuilder = StopsCompanion Function({
  required String id,
  Value<int> version,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String routeId,
  Value<String?> stopTypeId,
  Value<int> sequence,
  Value<String> address,
  Value<double?> lat,
  Value<double?> lng,
  Value<String> locationStatus,
  Value<String> recipientName,
  Value<String> phone,
  Value<String> notes,
  Value<String> accessCode,
  Value<String> referenceNumber,
  Value<String> orderPin,
  Value<int?> dwellSeconds,
  Value<String> timeWindows,
  Value<String> packageLongitudinal,
  Value<String> packageSide,
  Value<String> packageLevel,
  Value<String> packageSize,
  Value<int> packageCount,
  Value<String> status,
  Value<int?> legSeconds,
  Value<int?> legMeters,
  Value<String?> legFrom,
  Value<String?> zoneId,
  Value<String?> voiceClipId,
  Value<String?> completedAt,
  Value<double?> completedLat,
  Value<double?> completedLng,
  Value<String> failureReason,
  Value<String> podNotes,
  Value<String> podSignedBy,
  Value<String> podPhotos,
  Value<String?> podSignature,
  Value<int> rowid,
});
typedef $$StopsTableUpdateCompanionBuilder = StopsCompanion Function({
  Value<String> id,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> routeId,
  Value<String?> stopTypeId,
  Value<int> sequence,
  Value<String> address,
  Value<double?> lat,
  Value<double?> lng,
  Value<String> locationStatus,
  Value<String> recipientName,
  Value<String> phone,
  Value<String> notes,
  Value<String> accessCode,
  Value<String> referenceNumber,
  Value<String> orderPin,
  Value<int?> dwellSeconds,
  Value<String> timeWindows,
  Value<String> packageLongitudinal,
  Value<String> packageSide,
  Value<String> packageLevel,
  Value<String> packageSize,
  Value<int> packageCount,
  Value<String> status,
  Value<int?> legSeconds,
  Value<int?> legMeters,
  Value<String?> legFrom,
  Value<String?> zoneId,
  Value<String?> voiceClipId,
  Value<String?> completedAt,
  Value<double?> completedLat,
  Value<double?> completedLng,
  Value<String> failureReason,
  Value<String> podNotes,
  Value<String> podSignedBy,
  Value<String> podPhotos,
  Value<String?> podSignature,
  Value<int> rowid,
});

class $$StopsTableFilterComposer extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopTypeId => $composableBuilder(
    column: $table.stopTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationStatus => $composableBuilder(
    column: $table.locationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientName => $composableBuilder(
    column: $table.recipientName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderPin => $composableBuilder(
    column: $table.orderPin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeWindows => $composableBuilder(
    column: $table.timeWindows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageLongitudinal => $composableBuilder(
    column: $table.packageLongitudinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageSide => $composableBuilder(
    column: $table.packageSide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageLevel => $composableBuilder(
    column: $table.packageLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageSize => $composableBuilder(
    column: $table.packageSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legSeconds => $composableBuilder(
    column: $table.legSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legMeters => $composableBuilder(
    column: $table.legMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get legFrom => $composableBuilder(
    column: $table.legFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zoneId => $composableBuilder(
    column: $table.zoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceClipId => $composableBuilder(
    column: $table.voiceClipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get completedLat => $composableBuilder(
    column: $table.completedLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get completedLng => $composableBuilder(
    column: $table.completedLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get podNotes => $composableBuilder(
    column: $table.podNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get podSignedBy => $composableBuilder(
    column: $table.podSignedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get podPhotos => $composableBuilder(
    column: $table.podPhotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get podSignature => $composableBuilder(
    column: $table.podSignature,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StopsTableOrderingComposer
    extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopTypeId => $composableBuilder(
    column: $table.stopTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationStatus => $composableBuilder(
    column: $table.locationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientName => $composableBuilder(
    column: $table.recipientName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderPin => $composableBuilder(
    column: $table.orderPin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeWindows => $composableBuilder(
    column: $table.timeWindows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageLongitudinal => $composableBuilder(
    column: $table.packageLongitudinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageSide => $composableBuilder(
    column: $table.packageSide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageLevel => $composableBuilder(
    column: $table.packageLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageSize => $composableBuilder(
    column: $table.packageSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legSeconds => $composableBuilder(
    column: $table.legSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legMeters => $composableBuilder(
    column: $table.legMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legFrom => $composableBuilder(
    column: $table.legFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zoneId => $composableBuilder(
    column: $table.zoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceClipId => $composableBuilder(
    column: $table.voiceClipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get completedLat => $composableBuilder(
    column: $table.completedLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get completedLng => $composableBuilder(
    column: $table.completedLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get podNotes => $composableBuilder(
    column: $table.podNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get podSignedBy => $composableBuilder(
    column: $table.podSignedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get podPhotos => $composableBuilder(
    column: $table.podPhotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get podSignature => $composableBuilder(
    column: $table.podSignature,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopsTable> {
  $$StopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get stopTypeId => $composableBuilder(
    column: $table.stopTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<String> get locationStatus => $composableBuilder(
    column: $table.locationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recipientName => $composableBuilder(
    column: $table.recipientName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get accessCode => $composableBuilder(
    column: $table.accessCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceNumber => $composableBuilder(
    column: $table.referenceNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderPin =>
      $composableBuilder(column: $table.orderPin, builder: (column) => column);

  GeneratedColumn<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeWindows => $composableBuilder(
    column: $table.timeWindows,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageLongitudinal => $composableBuilder(
    column: $table.packageLongitudinal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageSide => $composableBuilder(
    column: $table.packageSide,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageLevel => $composableBuilder(
    column: $table.packageLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get packageSize => $composableBuilder(
    column: $table.packageSize,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packageCount => $composableBuilder(
    column: $table.packageCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get legSeconds => $composableBuilder(
    column: $table.legSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get legMeters =>
      $composableBuilder(column: $table.legMeters, builder: (column) => column);

  GeneratedColumn<String> get legFrom =>
      $composableBuilder(column: $table.legFrom, builder: (column) => column);

  GeneratedColumn<String> get zoneId =>
      $composableBuilder(column: $table.zoneId, builder: (column) => column);

  GeneratedColumn<String> get voiceClipId => $composableBuilder(
    column: $table.voiceClipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get completedLat => $composableBuilder(
    column: $table.completedLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get completedLng => $composableBuilder(
    column: $table.completedLng,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get podNotes =>
      $composableBuilder(column: $table.podNotes, builder: (column) => column);

  GeneratedColumn<String> get podSignedBy => $composableBuilder(
    column: $table.podSignedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get podPhotos =>
      $composableBuilder(column: $table.podPhotos, builder: (column) => column);

  GeneratedColumn<String> get podSignature => $composableBuilder(
    column: $table.podSignature,
    builder: (column) => column,
  );
}

class $$StopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopsTable,
          StopRow,
          $$StopsTableFilterComposer,
          $$StopsTableOrderingComposer,
          $$StopsTableAnnotationComposer,
          $$StopsTableCreateCompanionBuilder,
          $$StopsTableUpdateCompanionBuilder,
          (StopRow, BaseReferences<_$AppDatabase, $StopsTable, StopRow>),
          StopRow,
          PrefetchHooks Function()
        > {
  $$StopsTableTableManager(_$AppDatabase db, $StopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String?> stopTypeId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String> locationStatus = const Value.absent(),
                Value<String> recipientName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> accessCode = const Value.absent(),
                Value<String> referenceNumber = const Value.absent(),
                Value<String> orderPin = const Value.absent(),
                Value<int?> dwellSeconds = const Value.absent(),
                Value<String> timeWindows = const Value.absent(),
                Value<String> packageLongitudinal = const Value.absent(),
                Value<String> packageSide = const Value.absent(),
                Value<String> packageLevel = const Value.absent(),
                Value<String> packageSize = const Value.absent(),
                Value<int> packageCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> legSeconds = const Value.absent(),
                Value<int?> legMeters = const Value.absent(),
                Value<String?> legFrom = const Value.absent(),
                Value<String?> zoneId = const Value.absent(),
                Value<String?> voiceClipId = const Value.absent(),
                Value<String?> completedAt = const Value.absent(),
                Value<double?> completedLat = const Value.absent(),
                Value<double?> completedLng = const Value.absent(),
                Value<String> failureReason = const Value.absent(),
                Value<String> podNotes = const Value.absent(),
                Value<String> podSignedBy = const Value.absent(),
                Value<String> podPhotos = const Value.absent(),
                Value<String?> podSignature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopsCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routeId: routeId,
                stopTypeId: stopTypeId,
                sequence: sequence,
                address: address,
                lat: lat,
                lng: lng,
                locationStatus: locationStatus,
                recipientName: recipientName,
                phone: phone,
                notes: notes,
                accessCode: accessCode,
                referenceNumber: referenceNumber,
                orderPin: orderPin,
                dwellSeconds: dwellSeconds,
                timeWindows: timeWindows,
                packageLongitudinal: packageLongitudinal,
                packageSide: packageSide,
                packageLevel: packageLevel,
                packageSize: packageSize,
                packageCount: packageCount,
                status: status,
                legSeconds: legSeconds,
                legMeters: legMeters,
                legFrom: legFrom,
                zoneId: zoneId,
                voiceClipId: voiceClipId,
                completedAt: completedAt,
                completedLat: completedLat,
                completedLng: completedLng,
                failureReason: failureReason,
                podNotes: podNotes,
                podSignedBy: podSignedBy,
                podPhotos: podPhotos,
                podSignature: podSignature,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required String routeId,
                Value<String?> stopTypeId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<String> locationStatus = const Value.absent(),
                Value<String> recipientName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> accessCode = const Value.absent(),
                Value<String> referenceNumber = const Value.absent(),
                Value<String> orderPin = const Value.absent(),
                Value<int?> dwellSeconds = const Value.absent(),
                Value<String> timeWindows = const Value.absent(),
                Value<String> packageLongitudinal = const Value.absent(),
                Value<String> packageSide = const Value.absent(),
                Value<String> packageLevel = const Value.absent(),
                Value<String> packageSize = const Value.absent(),
                Value<int> packageCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> legSeconds = const Value.absent(),
                Value<int?> legMeters = const Value.absent(),
                Value<String?> legFrom = const Value.absent(),
                Value<String?> zoneId = const Value.absent(),
                Value<String?> voiceClipId = const Value.absent(),
                Value<String?> completedAt = const Value.absent(),
                Value<double?> completedLat = const Value.absent(),
                Value<double?> completedLng = const Value.absent(),
                Value<String> failureReason = const Value.absent(),
                Value<String> podNotes = const Value.absent(),
                Value<String> podSignedBy = const Value.absent(),
                Value<String> podPhotos = const Value.absent(),
                Value<String?> podSignature = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StopsCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routeId: routeId,
                stopTypeId: stopTypeId,
                sequence: sequence,
                address: address,
                lat: lat,
                lng: lng,
                locationStatus: locationStatus,
                recipientName: recipientName,
                phone: phone,
                notes: notes,
                accessCode: accessCode,
                referenceNumber: referenceNumber,
                orderPin: orderPin,
                dwellSeconds: dwellSeconds,
                timeWindows: timeWindows,
                packageLongitudinal: packageLongitudinal,
                packageSide: packageSide,
                packageLevel: packageLevel,
                packageSize: packageSize,
                packageCount: packageCount,
                status: status,
                legSeconds: legSeconds,
                legMeters: legMeters,
                legFrom: legFrom,
                zoneId: zoneId,
                voiceClipId: voiceClipId,
                completedAt: completedAt,
                completedLat: completedLat,
                completedLng: completedLng,
                failureReason: failureReason,
                podNotes: podNotes,
                podSignedBy: podSignedBy,
                podPhotos: podPhotos,
                podSignature: podSignature,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopsTable, StopRow>(table),
                  BaseReferences<_$AppDatabase, $StopsTable, StopRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopsTable,
      StopRow,
      $$StopsTableFilterComposer,
      $$StopsTableOrderingComposer,
      $$StopsTableAnnotationComposer,
      $$StopsTableCreateCompanionBuilder,
      $$StopsTableUpdateCompanionBuilder,
      (StopRow, BaseReferences<_$AppDatabase, $StopsTable, StopRow>),
      StopRow,
      PrefetchHooks Function()
    >;
typedef $$ImportTemplatesTableCreateCompanionBuilder =
    ImportTemplatesCompanion Function({
      required String id,
      Value<int> version,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> name,
      required String signature,
      Value<String> mapping,
      Value<int> headerRow,
      Value<int> rowid,
    });
typedef $$ImportTemplatesTableUpdateCompanionBuilder =
    ImportTemplatesCompanion Function({
      Value<String> id,
      Value<int> version,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> name,
      Value<String> signature,
      Value<String> mapping,
      Value<int> headerRow,
      Value<int> rowid,
    });

class $$ImportTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportTemplatesTable> {
  $$ImportTemplatesTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapping => $composableBuilder(
    column: $table.mapping,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get headerRow => $composableBuilder(
    column: $table.headerRow,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportTemplatesTable> {
  $$ImportTemplatesTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signature => $composableBuilder(
    column: $table.signature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapping => $composableBuilder(
    column: $table.mapping,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get headerRow => $composableBuilder(
    column: $table.headerRow,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportTemplatesTable> {
  $$ImportTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumn<String> get mapping =>
      $composableBuilder(column: $table.mapping, builder: (column) => column);

  GeneratedColumn<int> get headerRow =>
      $composableBuilder(column: $table.headerRow, builder: (column) => column);
}

class $$ImportTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportTemplatesTable,
          ImportTemplateRow,
          $$ImportTemplatesTableFilterComposer,
          $$ImportTemplatesTableOrderingComposer,
          $$ImportTemplatesTableAnnotationComposer,
          $$ImportTemplatesTableCreateCompanionBuilder,
          $$ImportTemplatesTableUpdateCompanionBuilder,
          (
            ImportTemplateRow,
            BaseReferences<
              _$AppDatabase,
              $ImportTemplatesTable,
              ImportTemplateRow
            >,
          ),
          ImportTemplateRow,
          PrefetchHooks Function()
        > {
  $$ImportTemplatesTableTableManager(
    _$AppDatabase db,
    $ImportTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> signature = const Value.absent(),
                Value<String> mapping = const Value.absent(),
                Value<int> headerRow = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportTemplatesCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                signature: signature,
                mapping: mapping,
                headerRow: headerRow,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> name = const Value.absent(),
                required String signature,
                Value<String> mapping = const Value.absent(),
                Value<int> headerRow = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportTemplatesCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                signature: signature,
                mapping: mapping,
                headerRow: headerRow,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportTemplatesTable, ImportTemplateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportTemplatesTable,
                    ImportTemplateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportTemplatesTable,
      ImportTemplateRow,
      $$ImportTemplatesTableFilterComposer,
      $$ImportTemplatesTableOrderingComposer,
      $$ImportTemplatesTableAnnotationComposer,
      $$ImportTemplatesTableCreateCompanionBuilder,
      $$ImportTemplatesTableUpdateCompanionBuilder,
      (
        ImportTemplateRow,
        BaseReferences<_$AppDatabase, $ImportTemplatesTable, ImportTemplateRow>,
      ),
      ImportTemplateRow,
      PrefetchHooks Function()
    >;
typedef $$VoiceClipsTableCreateCompanionBuilder = VoiceClipsCompanion Function({
  required String id,
  Value<int> version,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String routeId,
  Value<int> durationMs,
  Value<String> status,
  Value<String> transcript,
  Value<String?> localPath,
  Value<bool> stopsCreated,
  Value<int> rowid,
});
typedef $$VoiceClipsTableUpdateCompanionBuilder = VoiceClipsCompanion Function({
  Value<String> id,
  Value<int> version,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> routeId,
  Value<int> durationMs,
  Value<String> status,
  Value<String> transcript,
  Value<String?> localPath,
  Value<bool> stopsCreated,
  Value<int> rowid,
});

class $$VoiceClipsTableFilterComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stopsCreated => $composableBuilder(
    column: $table.stopsCreated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VoiceClipsTableOrderingComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stopsCreated => $composableBuilder(
    column: $table.stopsCreated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoiceClipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoiceClipsTable> {
  $$VoiceClipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<bool> get stopsCreated => $composableBuilder(
    column: $table.stopsCreated,
    builder: (column) => column,
  );
}

class $$VoiceClipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoiceClipsTable,
          VoiceClipRow,
          $$VoiceClipsTableFilterComposer,
          $$VoiceClipsTableOrderingComposer,
          $$VoiceClipsTableAnnotationComposer,
          $$VoiceClipsTableCreateCompanionBuilder,
          $$VoiceClipsTableUpdateCompanionBuilder,
          (
            VoiceClipRow,
            BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClipRow>,
          ),
          VoiceClipRow,
          PrefetchHooks Function()
        > {
  $$VoiceClipsTableTableManager(_$AppDatabase db, $VoiceClipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceClipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceClipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceClipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<bool> stopsCreated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceClipsCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routeId: routeId,
                durationMs: durationMs,
                status: status,
                transcript: transcript,
                localPath: localPath,
                stopsCreated: stopsCreated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required String routeId,
                Value<int> durationMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<bool> stopsCreated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceClipsCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                routeId: routeId,
                durationMs: durationMs,
                status: status,
                transcript: transcript,
                localPath: localPath,
                stopsCreated: stopsCreated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoiceClipsTable, VoiceClipRow>(table),
                  BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClipRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VoiceClipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoiceClipsTable,
      VoiceClipRow,
      $$VoiceClipsTableFilterComposer,
      $$VoiceClipsTableOrderingComposer,
      $$VoiceClipsTableAnnotationComposer,
      $$VoiceClipsTableCreateCompanionBuilder,
      $$VoiceClipsTableUpdateCompanionBuilder,
      (
        VoiceClipRow,
        BaseReferences<_$AppDatabase, $VoiceClipsTable, VoiceClipRow>,
      ),
      VoiceClipRow,
      PrefetchHooks Function()
    >;
typedef $$PodFilesTableCreateCompanionBuilder = PodFilesCompanion Function({
  required String id,
  required String stopId,
  required String kind,
  required String localPath,
  Value<bool> uploaded,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PodFilesTableUpdateCompanionBuilder = PodFilesCompanion Function({
  Value<String> id,
  Value<String> stopId,
  Value<String> kind,
  Value<String> localPath,
  Value<bool> uploaded,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PodFilesTableFilterComposer
    extends Composer<_$AppDatabase, $PodFilesTable> {
  $$PodFilesTableFilterComposer({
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

  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PodFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PodFilesTable> {
  $$PodFilesTableOrderingComposer({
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

  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PodFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PodFilesTable> {
  $$PodFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PodFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PodFilesTable,
          PodFileRow,
          $$PodFilesTableFilterComposer,
          $$PodFilesTableOrderingComposer,
          $$PodFilesTableAnnotationComposer,
          $$PodFilesTableCreateCompanionBuilder,
          $$PodFilesTableUpdateCompanionBuilder,
          (
            PodFileRow,
            BaseReferences<_$AppDatabase, $PodFilesTable, PodFileRow>,
          ),
          PodFileRow,
          PrefetchHooks Function()
        > {
  $$PodFilesTableTableManager(_$AppDatabase db, $PodFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PodFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PodFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PodFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> stopId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PodFilesCompanion(
                id: id,
                stopId: stopId,
                kind: kind,
                localPath: localPath,
                uploaded: uploaded,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String stopId,
                required String kind,
                required String localPath,
                Value<bool> uploaded = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PodFilesCompanion.insert(
                id: id,
                stopId: stopId,
                kind: kind,
                localPath: localPath,
                uploaded: uploaded,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PodFilesTable, PodFileRow>(table),
                  BaseReferences<_$AppDatabase, $PodFilesTable, PodFileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PodFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PodFilesTable,
      PodFileRow,
      $$PodFilesTableFilterComposer,
      $$PodFilesTableOrderingComposer,
      $$PodFilesTableAnnotationComposer,
      $$PodFilesTableCreateCompanionBuilder,
      $$PodFilesTableUpdateCompanionBuilder,
      (PodFileRow, BaseReferences<_$AppDatabase, $PodFilesTable, PodFileRow>),
      PodFileRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String mutationId,
  required String entity,
  required String op,
  required String entityId,
  Value<String> fields,
  required DateTime createdAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> mutationId,
  Value<String> entity,
  Value<String> op,
  Value<String> entityId,
  Value<String> fields,
  Value<DateTime> createdAt,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                mutationId: mutationId,
                entity: entity,
                op: op,
                entityId: entityId,
                fields: fields,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String mutationId,
                required String entity,
                required String op,
                required String entityId,
                Value<String> fields = const Value.absent(),
                required DateTime createdAt,
              }) => OutboxCompanion.insert(
                seq: seq,
                mutationId: mutationId,
                entity: entity,
                op: op,
                entityId: entityId,
                fields: fields,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$RejectionsTableCreateCompanionBuilder = RejectionsCompanion Function({
  required String mutationId,
  required String entity,
  required String op,
  required String entityId,
  required String fields,
  required String error,
  required String message,
  required DateTime rejectedAt,
  Value<int> rowid,
});
typedef $$RejectionsTableUpdateCompanionBuilder = RejectionsCompanion Function({
  Value<String> mutationId,
  Value<String> entity,
  Value<String> op,
  Value<String> entityId,
  Value<String> fields,
  Value<String> error,
  Value<String> message,
  Value<DateTime> rejectedAt,
  Value<int> rowid,
});

class $$RejectionsTableFilterComposer
    extends Composer<_$AppDatabase, $RejectionsTable> {
  $$RejectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RejectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RejectionsTable> {
  $$RejectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RejectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RejectionsTable> {
  $$RejectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => column,
  );
}

class $$RejectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RejectionsTable,
          RejectionRow,
          $$RejectionsTableFilterComposer,
          $$RejectionsTableOrderingComposer,
          $$RejectionsTableAnnotationComposer,
          $$RejectionsTableCreateCompanionBuilder,
          $$RejectionsTableUpdateCompanionBuilder,
          (
            RejectionRow,
            BaseReferences<_$AppDatabase, $RejectionsTable, RejectionRow>,
          ),
          RejectionRow,
          PrefetchHooks Function()
        > {
  $$RejectionsTableTableManager(_$AppDatabase db, $RejectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RejectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RejectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RejectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mutationId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<String> error = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime> rejectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RejectionsCompanion(
                mutationId: mutationId,
                entity: entity,
                op: op,
                entityId: entityId,
                fields: fields,
                error: error,
                message: message,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mutationId,
                required String entity,
                required String op,
                required String entityId,
                required String fields,
                required String error,
                required String message,
                required DateTime rejectedAt,
                Value<int> rowid = const Value.absent(),
              }) => RejectionsCompanion.insert(
                mutationId: mutationId,
                entity: entity,
                op: op,
                entityId: entityId,
                fields: fields,
                error: error,
                message: message,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RejectionsTable, RejectionRow>(table),
                  BaseReferences<_$AppDatabase, $RejectionsTable, RejectionRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RejectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RejectionsTable,
      RejectionRow,
      $$RejectionsTableFilterComposer,
      $$RejectionsTableOrderingComposer,
      $$RejectionsTableAnnotationComposer,
      $$RejectionsTableCreateCompanionBuilder,
      $$RejectionsTableUpdateCompanionBuilder,
      (
        RejectionRow,
        BaseReferences<_$AppDatabase, $RejectionsTable, RejectionRow>,
      ),
      RejectionRow,
      PrefetchHooks Function()
    >;
typedef $$KvTableCreateCompanionBuilder = KvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KvTableUpdateCompanionBuilder = KvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KvTableFilterComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KvTableOrderingComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KvTableAnnotationComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KvTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KvTable,
          KvRow,
          $$KvTableFilterComposer,
          $$KvTableOrderingComposer,
          $$KvTableAnnotationComposer,
          $$KvTableCreateCompanionBuilder,
          $$KvTableUpdateCompanionBuilder,
          (KvRow, BaseReferences<_$AppDatabase, $KvTable, KvRow>),
          KvRow,
          PrefetchHooks Function()
        > {
  $$KvTableTableManager(_$AppDatabase db, $KvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KvTable, KvRow>(table),
                  BaseReferences<_$AppDatabase, $KvTable, KvRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KvTable,
      KvRow,
      $$KvTableFilterComposer,
      $$KvTableOrderingComposer,
      $$KvTableAnnotationComposer,
      $$KvTableCreateCompanionBuilder,
      $$KvTableUpdateCompanionBuilder,
      (KvRow, BaseReferences<_$AppDatabase, $KvTable, KvRow>),
      KvRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StopTypesTableTableManager get stopTypes =>
      $$StopTypesTableTableManager(_db, _db.stopTypes);
  $$RoutesTableTableManager get routes =>
      $$RoutesTableTableManager(_db, _db.routes);
  $$StopsTableTableManager get stops =>
      $$StopsTableTableManager(_db, _db.stops);
  $$ImportTemplatesTableTableManager get importTemplates =>
      $$ImportTemplatesTableTableManager(_db, _db.importTemplates);
  $$VoiceClipsTableTableManager get voiceClips =>
      $$VoiceClipsTableTableManager(_db, _db.voiceClips);
  $$PodFilesTableTableManager get podFiles =>
      $$PodFilesTableTableManager(_db, _db.podFiles);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$RejectionsTableTableManager get rejections =>
      $$RejectionsTableTableManager(_db, _db.rejections);
  $$KvTableTableManager get kv => $$KvTableTableManager(_db, _db.kv);
}
