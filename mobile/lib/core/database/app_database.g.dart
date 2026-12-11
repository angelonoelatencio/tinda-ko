// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StoresTable extends Stores with TableInfo<$StoresTable, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setupCompletedAtUtcMeta =
      const VerificationMeta('setupCompletedAtUtc');
  @override
  late final GeneratedColumn<int> setupCompletedAtUtc = GeneratedColumn<int>(
    'setup_completed_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isDemo,
    createdAtUtc,
    version,
    updatedAtUtc,
    setupCompletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('setup_completed_at_utc')) {
      context.handle(
        _setupCompletedAtUtcMeta,
        setupCompletedAtUtc.isAcceptableOrUnknown(
          data['setup_completed_at_utc']!,
          _setupCompletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      ),
      setupCompletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}setup_completed_at_utc'],
      ),
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class Store extends DataClass implements Insertable<Store> {
  final String id;

  /// Display name. Set by the owner during first-run setup (v2).
  final String name;

  /// True only for the debug demo database. Demo seeding refuses to run
  /// against a store where this is false.
  final bool isDemo;
  final int createdAtUtc;
  final int version;
  final int? updatedAtUtc;

  /// When the owner confirmed the store name. NULL = setup still needed.
  /// Demo stores are always considered set up.
  final int? setupCompletedAtUtc;
  const Store({
    required this.id,
    required this.name,
    required this.isDemo,
    required this.createdAtUtc,
    required this.version,
    this.updatedAtUtc,
    this.setupCompletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || updatedAtUtc != null) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    }
    if (!nullToAbsent || setupCompletedAtUtc != null) {
      map['setup_completed_at_utc'] = Variable<int>(setupCompletedAtUtc);
    }
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      name: Value(name),
      isDemo: Value(isDemo),
      createdAtUtc: Value(createdAtUtc),
      version: Value(version),
      updatedAtUtc: updatedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAtUtc),
      setupCompletedAtUtc: setupCompletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(setupCompletedAtUtc),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      updatedAtUtc: serializer.fromJson<int?>(json['updatedAtUtc']),
      setupCompletedAtUtc: serializer.fromJson<int?>(
        json['setupCompletedAtUtc'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'version': serializer.toJson<int>(version),
      'updatedAtUtc': serializer.toJson<int?>(updatedAtUtc),
      'setupCompletedAtUtc': serializer.toJson<int?>(setupCompletedAtUtc),
    };
  }

  Store copyWith({
    String? id,
    String? name,
    bool? isDemo,
    int? createdAtUtc,
    int? version,
    Value<int?> updatedAtUtc = const Value.absent(),
    Value<int?> setupCompletedAtUtc = const Value.absent(),
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    isDemo: isDemo ?? this.isDemo,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    version: version ?? this.version,
    updatedAtUtc: updatedAtUtc.present ? updatedAtUtc.value : this.updatedAtUtc,
    setupCompletedAtUtc: setupCompletedAtUtc.present
        ? setupCompletedAtUtc.value
        : this.setupCompletedAtUtc,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      version: data.version.present ? data.version.value : this.version,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      setupCompletedAtUtc: data.setupCompletedAtUtc.present
          ? data.setupCompletedAtUtc.value
          : this.setupCompletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('version: $version, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('setupCompletedAtUtc: $setupCompletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    isDemo,
    createdAtUtc,
    version,
    updatedAtUtc,
    setupCompletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.name == this.name &&
          other.isDemo == this.isDemo &&
          other.createdAtUtc == this.createdAtUtc &&
          other.version == this.version &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.setupCompletedAtUtc == this.setupCompletedAtUtc);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isDemo;
  final Value<int> createdAtUtc;
  final Value<int> version;
  final Value<int?> updatedAtUtc;
  final Value<int?> setupCompletedAtUtc;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.setupCompletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String name,
    this.isDemo = const Value.absent(),
    required int createdAtUtc,
    this.version = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.setupCompletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isDemo,
    Expression<int>? createdAtUtc,
    Expression<int>? version,
    Expression<int>? updatedAtUtc,
    Expression<int>? setupCompletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (version != null) 'version': version,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (setupCompletedAtUtc != null)
        'setup_completed_at_utc': setupCompletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isDemo,
    Value<int>? createdAtUtc,
    Value<int>? version,
    Value<int?>? updatedAtUtc,
    Value<int?>? setupCompletedAtUtc,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isDemo: isDemo ?? this.isDemo,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      version: version ?? this.version,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      setupCompletedAtUtc: setupCompletedAtUtc ?? this.setupCompletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (setupCompletedAtUtc.present) {
      map['setup_completed_at_utc'] = Variable<int>(setupCompletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('version: $version, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('setupCompletedAtUtc: $setupCompletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, Device> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, storeId, createdAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Device> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Device map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Device(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class Device extends DataClass implements Insertable<Device> {
  final String id;
  final String storeId;
  final int createdAtUtc;
  const Device({
    required this.id,
    required this.storeId,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Device.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Device(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
    };
  }

  Device copyWith({String? id, String? storeId, int? createdAtUtc}) => Device(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Device copyWithCompanion(DevicesCompanion data) {
    return Device(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Device(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, storeId, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Device &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.createdAtUtc == this.createdAtUtc);
}

class DevicesCompanion extends UpdateCompanion<Device> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<int> createdAtUtc;
  final Value<int> rowid;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    required String id,
    required String storeId,
    required int createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Device> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<int>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<int>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fil'),
  );
  static const VerificationMeta _textSizePreferenceMeta =
      const VerificationMeta('textSizePreference');
  @override
  late final GeneratedColumn<String> textSizePreference =
      GeneratedColumn<String>(
        'text_size_preference',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('normal'),
      );
  static const VerificationMeta _selectedModeMeta = const VerificationMeta(
    'selectedMode',
  );
  @override
  late final GeneratedColumn<String> selectedMode = GeneratedColumn<String>(
    'selected_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('simple'),
  );
  static const VerificationMeta _lastBackupAtUtcMeta = const VerificationMeta(
    'lastBackupAtUtc',
  );
  @override
  late final GeneratedColumn<int> lastBackupAtUtc = GeneratedColumn<int>(
    'last_backup_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastBackupFileNameMeta =
      const VerificationMeta('lastBackupFileName');
  @override
  late final GeneratedColumn<String> lastBackupFileName =
      GeneratedColumn<String>(
        'last_backup_file_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _scanSoundEnabledMeta = const VerificationMeta(
    'scanSoundEnabled',
  );
  @override
  late final GeneratedColumn<bool> scanSoundEnabled = GeneratedColumn<bool>(
    'scan_sound_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scan_sound_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _scanVolumeMeta = const VerificationMeta(
    'scanVolume',
  );
  @override
  late final GeneratedColumn<int> scanVolume = GeneratedColumn<int>(
    'scan_volume',
    aliasedName,
    false,
    check: () => ComparableExpr(scanVolume).isBetweenValues(0, 100),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(80),
  );
  static const VerificationMeta _scanVibrationEnabledMeta =
      const VerificationMeta('scanVibrationEnabled');
  @override
  late final GeneratedColumn<bool> scanVibrationEnabled = GeneratedColumn<bool>(
    'scan_vibration_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scan_vibration_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    storeId,
    locale,
    textSizePreference,
    selectedMode,
    lastBackupAtUtc,
    lastBackupFileName,
    scanSoundEnabled,
    scanVolume,
    scanVibrationEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    }
    if (data.containsKey('text_size_preference')) {
      context.handle(
        _textSizePreferenceMeta,
        textSizePreference.isAcceptableOrUnknown(
          data['text_size_preference']!,
          _textSizePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('selected_mode')) {
      context.handle(
        _selectedModeMeta,
        selectedMode.isAcceptableOrUnknown(
          data['selected_mode']!,
          _selectedModeMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_at_utc')) {
      context.handle(
        _lastBackupAtUtcMeta,
        lastBackupAtUtc.isAcceptableOrUnknown(
          data['last_backup_at_utc']!,
          _lastBackupAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_file_name')) {
      context.handle(
        _lastBackupFileNameMeta,
        lastBackupFileName.isAcceptableOrUnknown(
          data['last_backup_file_name']!,
          _lastBackupFileNameMeta,
        ),
      );
    }
    if (data.containsKey('scan_sound_enabled')) {
      context.handle(
        _scanSoundEnabledMeta,
        scanSoundEnabled.isAcceptableOrUnknown(
          data['scan_sound_enabled']!,
          _scanSoundEnabledMeta,
        ),
      );
    }
    if (data.containsKey('scan_volume')) {
      context.handle(
        _scanVolumeMeta,
        scanVolume.isAcceptableOrUnknown(data['scan_volume']!, _scanVolumeMeta),
      );
    }
    if (data.containsKey('scan_vibration_enabled')) {
      context.handle(
        _scanVibrationEnabledMeta,
        scanVibrationEnabled.isAcceptableOrUnknown(
          data['scan_vibration_enabled']!,
          _scanVibrationEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {storeId};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      textSizePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_size_preference'],
      )!,
      selectedMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_mode'],
      )!,
      lastBackupAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_backup_at_utc'],
      ),
      lastBackupFileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_backup_file_name'],
      ),
      scanSoundEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scan_sound_enabled'],
      )!,
      scanVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scan_volume'],
      )!,
      scanVibrationEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scan_vibration_enabled'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final String storeId;

  /// `fil` or `en`.
  final String locale;

  /// `normal`, `large` or `extraLarge`. Multiplies the system font scale.
  final String textSizePreference;

  /// `simple` or `owner`. Presentation only. This is NOT authorization.
  final String selectedMode;

  /// Last backup the owner exported successfully (local info only).
  final int? lastBackupAtUtc;
  final String? lastBackupFileName;

  /// Scanner feedback (device preference; not synced). Volume is 0–100.
  final bool scanSoundEnabled;
  final int scanVolume;
  final bool scanVibrationEnabled;
  const AppSettingsRow({
    required this.storeId,
    required this.locale,
    required this.textSizePreference,
    required this.selectedMode,
    this.lastBackupAtUtc,
    this.lastBackupFileName,
    required this.scanSoundEnabled,
    required this.scanVolume,
    required this.scanVibrationEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['store_id'] = Variable<String>(storeId);
    map['locale'] = Variable<String>(locale);
    map['text_size_preference'] = Variable<String>(textSizePreference);
    map['selected_mode'] = Variable<String>(selectedMode);
    if (!nullToAbsent || lastBackupAtUtc != null) {
      map['last_backup_at_utc'] = Variable<int>(lastBackupAtUtc);
    }
    if (!nullToAbsent || lastBackupFileName != null) {
      map['last_backup_file_name'] = Variable<String>(lastBackupFileName);
    }
    map['scan_sound_enabled'] = Variable<bool>(scanSoundEnabled);
    map['scan_volume'] = Variable<int>(scanVolume);
    map['scan_vibration_enabled'] = Variable<bool>(scanVibrationEnabled);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      storeId: Value(storeId),
      locale: Value(locale),
      textSizePreference: Value(textSizePreference),
      selectedMode: Value(selectedMode),
      lastBackupAtUtc: lastBackupAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupAtUtc),
      lastBackupFileName: lastBackupFileName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupFileName),
      scanSoundEnabled: Value(scanSoundEnabled),
      scanVolume: Value(scanVolume),
      scanVibrationEnabled: Value(scanVibrationEnabled),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      storeId: serializer.fromJson<String>(json['storeId']),
      locale: serializer.fromJson<String>(json['locale']),
      textSizePreference: serializer.fromJson<String>(
        json['textSizePreference'],
      ),
      selectedMode: serializer.fromJson<String>(json['selectedMode']),
      lastBackupAtUtc: serializer.fromJson<int?>(json['lastBackupAtUtc']),
      lastBackupFileName: serializer.fromJson<String?>(
        json['lastBackupFileName'],
      ),
      scanSoundEnabled: serializer.fromJson<bool>(json['scanSoundEnabled']),
      scanVolume: serializer.fromJson<int>(json['scanVolume']),
      scanVibrationEnabled: serializer.fromJson<bool>(
        json['scanVibrationEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'storeId': serializer.toJson<String>(storeId),
      'locale': serializer.toJson<String>(locale),
      'textSizePreference': serializer.toJson<String>(textSizePreference),
      'selectedMode': serializer.toJson<String>(selectedMode),
      'lastBackupAtUtc': serializer.toJson<int?>(lastBackupAtUtc),
      'lastBackupFileName': serializer.toJson<String?>(lastBackupFileName),
      'scanSoundEnabled': serializer.toJson<bool>(scanSoundEnabled),
      'scanVolume': serializer.toJson<int>(scanVolume),
      'scanVibrationEnabled': serializer.toJson<bool>(scanVibrationEnabled),
    };
  }

  AppSettingsRow copyWith({
    String? storeId,
    String? locale,
    String? textSizePreference,
    String? selectedMode,
    Value<int?> lastBackupAtUtc = const Value.absent(),
    Value<String?> lastBackupFileName = const Value.absent(),
    bool? scanSoundEnabled,
    int? scanVolume,
    bool? scanVibrationEnabled,
  }) => AppSettingsRow(
    storeId: storeId ?? this.storeId,
    locale: locale ?? this.locale,
    textSizePreference: textSizePreference ?? this.textSizePreference,
    selectedMode: selectedMode ?? this.selectedMode,
    lastBackupAtUtc: lastBackupAtUtc.present
        ? lastBackupAtUtc.value
        : this.lastBackupAtUtc,
    lastBackupFileName: lastBackupFileName.present
        ? lastBackupFileName.value
        : this.lastBackupFileName,
    scanSoundEnabled: scanSoundEnabled ?? this.scanSoundEnabled,
    scanVolume: scanVolume ?? this.scanVolume,
    scanVibrationEnabled: scanVibrationEnabled ?? this.scanVibrationEnabled,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      locale: data.locale.present ? data.locale.value : this.locale,
      textSizePreference: data.textSizePreference.present
          ? data.textSizePreference.value
          : this.textSizePreference,
      selectedMode: data.selectedMode.present
          ? data.selectedMode.value
          : this.selectedMode,
      lastBackupAtUtc: data.lastBackupAtUtc.present
          ? data.lastBackupAtUtc.value
          : this.lastBackupAtUtc,
      lastBackupFileName: data.lastBackupFileName.present
          ? data.lastBackupFileName.value
          : this.lastBackupFileName,
      scanSoundEnabled: data.scanSoundEnabled.present
          ? data.scanSoundEnabled.value
          : this.scanSoundEnabled,
      scanVolume: data.scanVolume.present
          ? data.scanVolume.value
          : this.scanVolume,
      scanVibrationEnabled: data.scanVibrationEnabled.present
          ? data.scanVibrationEnabled.value
          : this.scanVibrationEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('storeId: $storeId, ')
          ..write('locale: $locale, ')
          ..write('textSizePreference: $textSizePreference, ')
          ..write('selectedMode: $selectedMode, ')
          ..write('lastBackupAtUtc: $lastBackupAtUtc, ')
          ..write('lastBackupFileName: $lastBackupFileName, ')
          ..write('scanSoundEnabled: $scanSoundEnabled, ')
          ..write('scanVolume: $scanVolume, ')
          ..write('scanVibrationEnabled: $scanVibrationEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    storeId,
    locale,
    textSizePreference,
    selectedMode,
    lastBackupAtUtc,
    lastBackupFileName,
    scanSoundEnabled,
    scanVolume,
    scanVibrationEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.storeId == this.storeId &&
          other.locale == this.locale &&
          other.textSizePreference == this.textSizePreference &&
          other.selectedMode == this.selectedMode &&
          other.lastBackupAtUtc == this.lastBackupAtUtc &&
          other.lastBackupFileName == this.lastBackupFileName &&
          other.scanSoundEnabled == this.scanSoundEnabled &&
          other.scanVolume == this.scanVolume &&
          other.scanVibrationEnabled == this.scanVibrationEnabled);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<String> storeId;
  final Value<String> locale;
  final Value<String> textSizePreference;
  final Value<String> selectedMode;
  final Value<int?> lastBackupAtUtc;
  final Value<String?> lastBackupFileName;
  final Value<bool> scanSoundEnabled;
  final Value<int> scanVolume;
  final Value<bool> scanVibrationEnabled;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.storeId = const Value.absent(),
    this.locale = const Value.absent(),
    this.textSizePreference = const Value.absent(),
    this.selectedMode = const Value.absent(),
    this.lastBackupAtUtc = const Value.absent(),
    this.lastBackupFileName = const Value.absent(),
    this.scanSoundEnabled = const Value.absent(),
    this.scanVolume = const Value.absent(),
    this.scanVibrationEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String storeId,
    this.locale = const Value.absent(),
    this.textSizePreference = const Value.absent(),
    this.selectedMode = const Value.absent(),
    this.lastBackupAtUtc = const Value.absent(),
    this.lastBackupFileName = const Value.absent(),
    this.scanSoundEnabled = const Value.absent(),
    this.scanVolume = const Value.absent(),
    this.scanVibrationEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : storeId = Value(storeId);
  static Insertable<AppSettingsRow> custom({
    Expression<String>? storeId,
    Expression<String>? locale,
    Expression<String>? textSizePreference,
    Expression<String>? selectedMode,
    Expression<int>? lastBackupAtUtc,
    Expression<String>? lastBackupFileName,
    Expression<bool>? scanSoundEnabled,
    Expression<int>? scanVolume,
    Expression<bool>? scanVibrationEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (storeId != null) 'store_id': storeId,
      if (locale != null) 'locale': locale,
      if (textSizePreference != null)
        'text_size_preference': textSizePreference,
      if (selectedMode != null) 'selected_mode': selectedMode,
      if (lastBackupAtUtc != null) 'last_backup_at_utc': lastBackupAtUtc,
      if (lastBackupFileName != null)
        'last_backup_file_name': lastBackupFileName,
      if (scanSoundEnabled != null) 'scan_sound_enabled': scanSoundEnabled,
      if (scanVolume != null) 'scan_volume': scanVolume,
      if (scanVibrationEnabled != null)
        'scan_vibration_enabled': scanVibrationEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? storeId,
    Value<String>? locale,
    Value<String>? textSizePreference,
    Value<String>? selectedMode,
    Value<int?>? lastBackupAtUtc,
    Value<String?>? lastBackupFileName,
    Value<bool>? scanSoundEnabled,
    Value<int>? scanVolume,
    Value<bool>? scanVibrationEnabled,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      storeId: storeId ?? this.storeId,
      locale: locale ?? this.locale,
      textSizePreference: textSizePreference ?? this.textSizePreference,
      selectedMode: selectedMode ?? this.selectedMode,
      lastBackupAtUtc: lastBackupAtUtc ?? this.lastBackupAtUtc,
      lastBackupFileName: lastBackupFileName ?? this.lastBackupFileName,
      scanSoundEnabled: scanSoundEnabled ?? this.scanSoundEnabled,
      scanVolume: scanVolume ?? this.scanVolume,
      scanVibrationEnabled: scanVibrationEnabled ?? this.scanVibrationEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (textSizePreference.present) {
      map['text_size_preference'] = Variable<String>(textSizePreference.value);
    }
    if (selectedMode.present) {
      map['selected_mode'] = Variable<String>(selectedMode.value);
    }
    if (lastBackupAtUtc.present) {
      map['last_backup_at_utc'] = Variable<int>(lastBackupAtUtc.value);
    }
    if (lastBackupFileName.present) {
      map['last_backup_file_name'] = Variable<String>(lastBackupFileName.value);
    }
    if (scanSoundEnabled.present) {
      map['scan_sound_enabled'] = Variable<bool>(scanSoundEnabled.value);
    }
    if (scanVolume.present) {
      map['scan_volume'] = Variable<int>(scanVolume.value);
    }
    if (scanVibrationEnabled.present) {
      map['scan_vibration_enabled'] = Variable<bool>(
        scanVibrationEnabled.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('storeId: $storeId, ')
          ..write('locale: $locale, ')
          ..write('textSizePreference: $textSizePreference, ')
          ..write('selectedMode: $selectedMode, ')
          ..write('lastBackupAtUtc: $lastBackupAtUtc, ')
          ..write('lastBackupFileName: $lastBackupFileName, ')
          ..write('scanSoundEnabled: $scanSoundEnabled, ')
          ..write('scanVolume: $scanVolume, ')
          ..write('scanVibrationEnabled: $scanVibrationEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    name,
    normalizedName,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, storeId},
  ];
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String storeId;
  final String name;

  /// Folded with `SearchText.normalize`; used for uniqueness.
  final String normalizedName;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const Category({
    required this.id,
    required this.storeId,
    required this.name,
    required this.normalizedName,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      name: Value(name),
      normalizedName: Value(normalizedName),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  Category copyWith({
    String? id,
    String? storeId,
    String? name,
    String? normalizedName,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => Category(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    name,
    normalizedName,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String storeId,
    required String name,
    required String normalizedName,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       normalizedName = Value(normalizedName),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseUnitMeta = const VerificationMeta(
    'baseUnit',
  );
  @override
  late final GeneratedColumn<String> baseUnit = GeneratedColumn<String>(
    'base_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(const ['merchandise', 'service', 'charge']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('merchandise'),
  );
  static const VerificationMeta _stockPolicyMeta = const VerificationMeta(
    'stockPolicy',
  );
  @override
  late final GeneratedColumn<String> stockPolicy = GeneratedColumn<String>(
    'stock_policy',
    aliasedName,
    false,
    check: () => stockPolicy.isIn(const [
      'tracked',
      'bulk_shared',
      'prepared',
      'untracked',
      'optional_supplies',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tracked'),
  );
  static const VerificationMeta _chargeClassMeta = const VerificationMeta(
    'chargeClass',
  );
  @override
  late final GeneratedColumn<String> chargeClass = GeneratedColumn<String>(
    'charge_class',
    aliasedName,
    true,
    check: () => chargeClass.isIn(const ['packaging', 'other']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    name,
    alias,
    sku,
    category,
    baseUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
    categoryId,
    searchText,
    kind,
    stockPolicy,
    chargeClass,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('base_unit')) {
      context.handle(
        _baseUnitMeta,
        baseUnit.isAcceptableOrUnknown(data['base_unit']!, _baseUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUnitMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('stock_policy')) {
      context.handle(
        _stockPolicyMeta,
        stockPolicy.isAcceptableOrUnknown(
          data['stock_policy']!,
          _stockPolicyMeta,
        ),
      );
    }
    if (data.containsKey('charge_class')) {
      context.handle(
        _chargeClassMeta,
        chargeClass.isAcceptableOrUnknown(
          data['charge_class']!,
          _chargeClassMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {storeId, sku},
    {id, storeId},
  ];
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      ),
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      baseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_unit'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      stockPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_policy'],
      )!,
      chargeClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charge_class'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String storeId;
  final String name;

  /// Other names, comma-separated, e.g. "Mantika" for Cooking Oil.
  final String? alias;

  /// Normalized to trimmed upper case; unique within a store, including
  /// soft-deleted products (identifiers are never silently reused).
  final String sku;

  /// LEGACY (v1) free-text category. Kept untouched by the v2 migration to
  /// avoid guessing; new code uses [categoryId].
  final String? category;

  /// `piece`, `gram` or `milliliter`.
  final String baseUnit;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;

  /// Soft-delete tombstone (needed for future sync).
  final int? deletedAtUtc;

  /// NULL = Uncategorized.
  final String? categoryId;

  /// Local search key: folded name, aliases, SKU and active barcodes.
  /// Derived data; never synced.
  final String searchText;

  /// `merchandise`, `service` or `charge`. v1/v2 rows become merchandise.
  final String kind;

  /// `tracked`, `bulk_shared`, `prepared`, `untracked` or `optional_supplies`.
  /// Metadata only on Day 2: no stock is counted or deducted.
  final String stockPolicy;

  /// For `charge` items only: `packaging` (non-refundable container fee) or
  /// `other`. Refundable bottle deposits are NOT charges; see [DepositRules].
  final String? chargeClass;
  const Product({
    required this.id,
    required this.storeId,
    required this.name,
    this.alias,
    required this.sku,
    this.category,
    required this.baseUnit,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
    this.categoryId,
    required this.searchText,
    required this.kind,
    required this.stockPolicy,
    this.chargeClass,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || alias != null) {
      map['alias'] = Variable<String>(alias);
    }
    map['sku'] = Variable<String>(sku);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['base_unit'] = Variable<String>(baseUnit);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['search_text'] = Variable<String>(searchText);
    map['kind'] = Variable<String>(kind);
    map['stock_policy'] = Variable<String>(stockPolicy);
    if (!nullToAbsent || chargeClass != null) {
      map['charge_class'] = Variable<String>(chargeClass);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      name: Value(name),
      alias: alias == null && nullToAbsent
          ? const Value.absent()
          : Value(alias),
      sku: Value(sku),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      baseUnit: Value(baseUnit),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      searchText: Value(searchText),
      kind: Value(kind),
      stockPolicy: Value(stockPolicy),
      chargeClass: chargeClass == null && nullToAbsent
          ? const Value.absent()
          : Value(chargeClass),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      name: serializer.fromJson<String>(json['name']),
      alias: serializer.fromJson<String?>(json['alias']),
      sku: serializer.fromJson<String>(json['sku']),
      category: serializer.fromJson<String?>(json['category']),
      baseUnit: serializer.fromJson<String>(json['baseUnit']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      searchText: serializer.fromJson<String>(json['searchText']),
      kind: serializer.fromJson<String>(json['kind']),
      stockPolicy: serializer.fromJson<String>(json['stockPolicy']),
      chargeClass: serializer.fromJson<String?>(json['chargeClass']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'name': serializer.toJson<String>(name),
      'alias': serializer.toJson<String?>(alias),
      'sku': serializer.toJson<String>(sku),
      'category': serializer.toJson<String?>(category),
      'baseUnit': serializer.toJson<String>(baseUnit),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
      'categoryId': serializer.toJson<String?>(categoryId),
      'searchText': serializer.toJson<String>(searchText),
      'kind': serializer.toJson<String>(kind),
      'stockPolicy': serializer.toJson<String>(stockPolicy),
      'chargeClass': serializer.toJson<String?>(chargeClass),
    };
  }

  Product copyWith({
    String? id,
    String? storeId,
    String? name,
    Value<String?> alias = const Value.absent(),
    String? sku,
    Value<String?> category = const Value.absent(),
    String? baseUnit,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? searchText,
    String? kind,
    String? stockPolicy,
    Value<String?> chargeClass = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    name: name ?? this.name,
    alias: alias.present ? alias.value : this.alias,
    sku: sku ?? this.sku,
    category: category.present ? category.value : this.category,
    baseUnit: baseUnit ?? this.baseUnit,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    searchText: searchText ?? this.searchText,
    kind: kind ?? this.kind,
    stockPolicy: stockPolicy ?? this.stockPolicy,
    chargeClass: chargeClass.present ? chargeClass.value : this.chargeClass,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      name: data.name.present ? data.name.value : this.name,
      alias: data.alias.present ? data.alias.value : this.alias,
      sku: data.sku.present ? data.sku.value : this.sku,
      category: data.category.present ? data.category.value : this.category,
      baseUnit: data.baseUnit.present ? data.baseUnit.value : this.baseUnit,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      kind: data.kind.present ? data.kind.value : this.kind,
      stockPolicy: data.stockPolicy.present
          ? data.stockPolicy.value
          : this.stockPolicy,
      chargeClass: data.chargeClass.present
          ? data.chargeClass.value
          : this.chargeClass,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('alias: $alias, ')
          ..write('sku: $sku, ')
          ..write('category: $category, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('categoryId: $categoryId, ')
          ..write('searchText: $searchText, ')
          ..write('kind: $kind, ')
          ..write('stockPolicy: $stockPolicy, ')
          ..write('chargeClass: $chargeClass')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    name,
    alias,
    sku,
    category,
    baseUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
    categoryId,
    searchText,
    kind,
    stockPolicy,
    chargeClass,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.name == this.name &&
          other.alias == this.alias &&
          other.sku == this.sku &&
          other.category == this.category &&
          other.baseUnit == this.baseUnit &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.categoryId == this.categoryId &&
          other.searchText == this.searchText &&
          other.kind == this.kind &&
          other.stockPolicy == this.stockPolicy &&
          other.chargeClass == this.chargeClass);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> name;
  final Value<String?> alias;
  final Value<String> sku;
  final Value<String?> category;
  final Value<String> baseUnit;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<String?> categoryId;
  final Value<String> searchText;
  final Value<String> kind;
  final Value<String> stockPolicy;
  final Value<String?> chargeClass;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.name = const Value.absent(),
    this.alias = const Value.absent(),
    this.sku = const Value.absent(),
    this.category = const Value.absent(),
    this.baseUnit = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.searchText = const Value.absent(),
    this.kind = const Value.absent(),
    this.stockPolicy = const Value.absent(),
    this.chargeClass = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String storeId,
    required String name,
    this.alias = const Value.absent(),
    required String sku,
    this.category = const Value.absent(),
    required String baseUnit,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.searchText = const Value.absent(),
    this.kind = const Value.absent(),
    this.stockPolicy = const Value.absent(),
    this.chargeClass = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       name = Value(name),
       sku = Value(sku),
       baseUnit = Value(baseUnit),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? name,
    Expression<String>? alias,
    Expression<String>? sku,
    Expression<String>? category,
    Expression<String>? baseUnit,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<String>? categoryId,
    Expression<String>? searchText,
    Expression<String>? kind,
    Expression<String>? stockPolicy,
    Expression<String>? chargeClass,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (name != null) 'name': name,
      if (alias != null) 'alias': alias,
      if (sku != null) 'sku': sku,
      if (category != null) 'category': category,
      if (baseUnit != null) 'base_unit': baseUnit,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (categoryId != null) 'category_id': categoryId,
      if (searchText != null) 'search_text': searchText,
      if (kind != null) 'kind': kind,
      if (stockPolicy != null) 'stock_policy': stockPolicy,
      if (chargeClass != null) 'charge_class': chargeClass,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? name,
    Value<String?>? alias,
    Value<String>? sku,
    Value<String?>? category,
    Value<String>? baseUnit,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<String?>? categoryId,
    Value<String>? searchText,
    Value<String>? kind,
    Value<String>? stockPolicy,
    Value<String?>? chargeClass,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      name: name ?? this.name,
      alias: alias ?? this.alias,
      sku: sku ?? this.sku,
      category: category ?? this.category,
      baseUnit: baseUnit ?? this.baseUnit,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      categoryId: categoryId ?? this.categoryId,
      searchText: searchText ?? this.searchText,
      kind: kind ?? this.kind,
      stockPolicy: stockPolicy ?? this.stockPolicy,
      chargeClass: chargeClass ?? this.chargeClass,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (baseUnit.present) {
      map['base_unit'] = Variable<String>(baseUnit.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (stockPolicy.present) {
      map['stock_policy'] = Variable<String>(stockPolicy.value);
    }
    if (chargeClass.present) {
      map['charge_class'] = Variable<String>(chargeClass.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('name: $name, ')
          ..write('alias: $alias, ')
          ..write('sku: $sku, ')
          ..write('category: $category, ')
          ..write('baseUnit: $baseUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('categoryId: $categoryId, ')
          ..write('searchText: $searchText, ')
          ..write('kind: $kind, ')
          ..write('stockPolicy: $stockPolicy, ')
          ..write('chargeClass: $chargeClass, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductVariantsTable extends ProductVariants
    with TableInfo<$ProductVariantsTable, ProductVariant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductVariantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseQuantityMeta = const VerificationMeta(
    'baseQuantity',
  );
  @override
  late final GeneratedColumn<int> baseQuantity = GeneratedColumn<int>(
    'base_quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(baseQuantity).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellingPriceCentavosMeta =
      const VerificationMeta('sellingPriceCentavos');
  @override
  late final GeneratedColumn<int> sellingPriceCentavos = GeneratedColumn<int>(
    'selling_price_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(sellingPriceCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costModeMeta = const VerificationMeta(
    'costMode',
  );
  @override
  late final GeneratedColumn<String> costMode = GeneratedColumn<String>(
    'cost_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitCostCentavosMeta = const VerificationMeta(
    'unitCostCentavos',
  );
  @override
  late final GeneratedColumn<int> unitCostCentavos = GeneratedColumn<int>(
    'unit_cost_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(unitCostCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bulkCostCentavosMeta = const VerificationMeta(
    'bulkCostCentavos',
  );
  @override
  late final GeneratedColumn<int> bulkCostCentavos = GeneratedColumn<int>(
    'bulk_cost_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(bulkCostCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bulkQuantityMeta = const VerificationMeta(
    'bulkQuantity',
  );
  @override
  late final GeneratedColumn<int> bulkQuantity = GeneratedColumn<int>(
    'bulk_quantity',
    aliasedName,
    true,
    check: () => ComparableExpr(bulkQuantity).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packagingCostCentavosMeta =
      const VerificationMeta('packagingCostCentavos');
  @override
  late final GeneratedColumn<int> packagingCostCentavos = GeneratedColumn<int>(
    'packaging_cost_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(packagingCostCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    productId,
    label,
    baseQuantity,
    sellingPriceCentavos,
    barcode,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
    costMode,
    unitCostCentavos,
    bulkCostCentavos,
    bulkQuantity,
    packagingCostCentavos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_variants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductVariant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('base_quantity')) {
      context.handle(
        _baseQuantityMeta,
        baseQuantity.isAcceptableOrUnknown(
          data['base_quantity']!,
          _baseQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baseQuantityMeta);
    }
    if (data.containsKey('selling_price_centavos')) {
      context.handle(
        _sellingPriceCentavosMeta,
        sellingPriceCentavos.isAcceptableOrUnknown(
          data['selling_price_centavos']!,
          _sellingPriceCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sellingPriceCentavosMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('cost_mode')) {
      context.handle(
        _costModeMeta,
        costMode.isAcceptableOrUnknown(data['cost_mode']!, _costModeMeta),
      );
    }
    if (data.containsKey('unit_cost_centavos')) {
      context.handle(
        _unitCostCentavosMeta,
        unitCostCentavos.isAcceptableOrUnknown(
          data['unit_cost_centavos']!,
          _unitCostCentavosMeta,
        ),
      );
    }
    if (data.containsKey('bulk_cost_centavos')) {
      context.handle(
        _bulkCostCentavosMeta,
        bulkCostCentavos.isAcceptableOrUnknown(
          data['bulk_cost_centavos']!,
          _bulkCostCentavosMeta,
        ),
      );
    }
    if (data.containsKey('bulk_quantity')) {
      context.handle(
        _bulkQuantityMeta,
        bulkQuantity.isAcceptableOrUnknown(
          data['bulk_quantity']!,
          _bulkQuantityMeta,
        ),
      );
    }
    if (data.containsKey('packaging_cost_centavos')) {
      context.handle(
        _packagingCostCentavosMeta,
        packagingCostCentavos.isAcceptableOrUnknown(
          data['packaging_cost_centavos']!,
          _packagingCostCentavosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductVariant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductVariant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      baseQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_quantity'],
      )!,
      sellingPriceCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selling_price_centavos'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      costMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cost_mode'],
      ),
      unitCostCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_centavos'],
      ),
      bulkCostCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bulk_cost_centavos'],
      ),
      bulkQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bulk_quantity'],
      ),
      packagingCostCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}packaging_cost_centavos'],
      ),
    );
  }

  @override
  $ProductVariantsTable createAlias(String alias) {
    return $ProductVariantsTable(attachedDatabase, alias);
  }
}

class ProductVariant extends DataClass implements Insertable<ProductVariant> {
  final String id;
  final String storeId;
  final String productId;
  final String label;

  /// Quantity in the product's base unit. Always positive.
  final int baseQuantity;

  /// Selling price in centavos. Never negative.
  final int sellingPriceCentavos;

  /// Optional. Empty strings are normalized to NULL before writing.
  final String? barcode;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;

  /// `unit` (cost per piece/portion) or `bulk` (cost allocated from a bulk
  /// purchase). NULL = cost unknown.
  final String? costMode;
  final int? unitCostCentavos;
  final int? bulkCostCentavos;

  /// Bulk purchase size in the product's base unit (e.g. 5000 mL).
  final int? bulkQuantity;

  /// Per-portion packaging (bottle, plastic). Added to the portion cost.
  final int? packagingCostCentavos;
  const ProductVariant({
    required this.id,
    required this.storeId,
    required this.productId,
    required this.label,
    required this.baseQuantity,
    required this.sellingPriceCentavos,
    this.barcode,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
    this.costMode,
    this.unitCostCentavos,
    this.bulkCostCentavos,
    this.bulkQuantity,
    this.packagingCostCentavos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['product_id'] = Variable<String>(productId);
    map['label'] = Variable<String>(label);
    map['base_quantity'] = Variable<int>(baseQuantity);
    map['selling_price_centavos'] = Variable<int>(sellingPriceCentavos);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    if (!nullToAbsent || costMode != null) {
      map['cost_mode'] = Variable<String>(costMode);
    }
    if (!nullToAbsent || unitCostCentavos != null) {
      map['unit_cost_centavos'] = Variable<int>(unitCostCentavos);
    }
    if (!nullToAbsent || bulkCostCentavos != null) {
      map['bulk_cost_centavos'] = Variable<int>(bulkCostCentavos);
    }
    if (!nullToAbsent || bulkQuantity != null) {
      map['bulk_quantity'] = Variable<int>(bulkQuantity);
    }
    if (!nullToAbsent || packagingCostCentavos != null) {
      map['packaging_cost_centavos'] = Variable<int>(packagingCostCentavos);
    }
    return map;
  }

  ProductVariantsCompanion toCompanion(bool nullToAbsent) {
    return ProductVariantsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      productId: Value(productId),
      label: Value(label),
      baseQuantity: Value(baseQuantity),
      sellingPriceCentavos: Value(sellingPriceCentavos),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      costMode: costMode == null && nullToAbsent
          ? const Value.absent()
          : Value(costMode),
      unitCostCentavos: unitCostCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostCentavos),
      bulkCostCentavos: bulkCostCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(bulkCostCentavos),
      bulkQuantity: bulkQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(bulkQuantity),
      packagingCostCentavos: packagingCostCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(packagingCostCentavos),
    );
  }

  factory ProductVariant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductVariant(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      productId: serializer.fromJson<String>(json['productId']),
      label: serializer.fromJson<String>(json['label']),
      baseQuantity: serializer.fromJson<int>(json['baseQuantity']),
      sellingPriceCentavos: serializer.fromJson<int>(
        json['sellingPriceCentavos'],
      ),
      barcode: serializer.fromJson<String?>(json['barcode']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
      costMode: serializer.fromJson<String?>(json['costMode']),
      unitCostCentavos: serializer.fromJson<int?>(json['unitCostCentavos']),
      bulkCostCentavos: serializer.fromJson<int?>(json['bulkCostCentavos']),
      bulkQuantity: serializer.fromJson<int?>(json['bulkQuantity']),
      packagingCostCentavos: serializer.fromJson<int?>(
        json['packagingCostCentavos'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'productId': serializer.toJson<String>(productId),
      'label': serializer.toJson<String>(label),
      'baseQuantity': serializer.toJson<int>(baseQuantity),
      'sellingPriceCentavos': serializer.toJson<int>(sellingPriceCentavos),
      'barcode': serializer.toJson<String?>(barcode),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
      'costMode': serializer.toJson<String?>(costMode),
      'unitCostCentavos': serializer.toJson<int?>(unitCostCentavos),
      'bulkCostCentavos': serializer.toJson<int?>(bulkCostCentavos),
      'bulkQuantity': serializer.toJson<int?>(bulkQuantity),
      'packagingCostCentavos': serializer.toJson<int?>(packagingCostCentavos),
    };
  }

  ProductVariant copyWith({
    String? id,
    String? storeId,
    String? productId,
    String? label,
    int? baseQuantity,
    int? sellingPriceCentavos,
    Value<String?> barcode = const Value.absent(),
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
    Value<String?> costMode = const Value.absent(),
    Value<int?> unitCostCentavos = const Value.absent(),
    Value<int?> bulkCostCentavos = const Value.absent(),
    Value<int?> bulkQuantity = const Value.absent(),
    Value<int?> packagingCostCentavos = const Value.absent(),
  }) => ProductVariant(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    productId: productId ?? this.productId,
    label: label ?? this.label,
    baseQuantity: baseQuantity ?? this.baseQuantity,
    sellingPriceCentavos: sellingPriceCentavos ?? this.sellingPriceCentavos,
    barcode: barcode.present ? barcode.value : this.barcode,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    costMode: costMode.present ? costMode.value : this.costMode,
    unitCostCentavos: unitCostCentavos.present
        ? unitCostCentavos.value
        : this.unitCostCentavos,
    bulkCostCentavos: bulkCostCentavos.present
        ? bulkCostCentavos.value
        : this.bulkCostCentavos,
    bulkQuantity: bulkQuantity.present ? bulkQuantity.value : this.bulkQuantity,
    packagingCostCentavos: packagingCostCentavos.present
        ? packagingCostCentavos.value
        : this.packagingCostCentavos,
  );
  ProductVariant copyWithCompanion(ProductVariantsCompanion data) {
    return ProductVariant(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      productId: data.productId.present ? data.productId.value : this.productId,
      label: data.label.present ? data.label.value : this.label,
      baseQuantity: data.baseQuantity.present
          ? data.baseQuantity.value
          : this.baseQuantity,
      sellingPriceCentavos: data.sellingPriceCentavos.present
          ? data.sellingPriceCentavos.value
          : this.sellingPriceCentavos,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      costMode: data.costMode.present ? data.costMode.value : this.costMode,
      unitCostCentavos: data.unitCostCentavos.present
          ? data.unitCostCentavos.value
          : this.unitCostCentavos,
      bulkCostCentavos: data.bulkCostCentavos.present
          ? data.bulkCostCentavos.value
          : this.bulkCostCentavos,
      bulkQuantity: data.bulkQuantity.present
          ? data.bulkQuantity.value
          : this.bulkQuantity,
      packagingCostCentavos: data.packagingCostCentavos.present
          ? data.packagingCostCentavos.value
          : this.packagingCostCentavos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariant(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('baseQuantity: $baseQuantity, ')
          ..write('sellingPriceCentavos: $sellingPriceCentavos, ')
          ..write('barcode: $barcode, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('costMode: $costMode, ')
          ..write('unitCostCentavos: $unitCostCentavos, ')
          ..write('bulkCostCentavos: $bulkCostCentavos, ')
          ..write('bulkQuantity: $bulkQuantity, ')
          ..write('packagingCostCentavos: $packagingCostCentavos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    productId,
    label,
    baseQuantity,
    sellingPriceCentavos,
    barcode,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
    costMode,
    unitCostCentavos,
    bulkCostCentavos,
    bulkQuantity,
    packagingCostCentavos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductVariant &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.productId == this.productId &&
          other.label == this.label &&
          other.baseQuantity == this.baseQuantity &&
          other.sellingPriceCentavos == this.sellingPriceCentavos &&
          other.barcode == this.barcode &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.costMode == this.costMode &&
          other.unitCostCentavos == this.unitCostCentavos &&
          other.bulkCostCentavos == this.bulkCostCentavos &&
          other.bulkQuantity == this.bulkQuantity &&
          other.packagingCostCentavos == this.packagingCostCentavos);
}

class ProductVariantsCompanion extends UpdateCompanion<ProductVariant> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> productId;
  final Value<String> label;
  final Value<int> baseQuantity;
  final Value<int> sellingPriceCentavos;
  final Value<String?> barcode;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<String?> costMode;
  final Value<int?> unitCostCentavos;
  final Value<int?> bulkCostCentavos;
  final Value<int?> bulkQuantity;
  final Value<int?> packagingCostCentavos;
  final Value<int> rowid;
  const ProductVariantsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.productId = const Value.absent(),
    this.label = const Value.absent(),
    this.baseQuantity = const Value.absent(),
    this.sellingPriceCentavos = const Value.absent(),
    this.barcode = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.costMode = const Value.absent(),
    this.unitCostCentavos = const Value.absent(),
    this.bulkCostCentavos = const Value.absent(),
    this.bulkQuantity = const Value.absent(),
    this.packagingCostCentavos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductVariantsCompanion.insert({
    required String id,
    required String storeId,
    required String productId,
    required String label,
    required int baseQuantity,
    required int sellingPriceCentavos,
    this.barcode = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.costMode = const Value.absent(),
    this.unitCostCentavos = const Value.absent(),
    this.bulkCostCentavos = const Value.absent(),
    this.bulkQuantity = const Value.absent(),
    this.packagingCostCentavos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       productId = Value(productId),
       label = Value(label),
       baseQuantity = Value(baseQuantity),
       sellingPriceCentavos = Value(sellingPriceCentavos),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<ProductVariant> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? productId,
    Expression<String>? label,
    Expression<int>? baseQuantity,
    Expression<int>? sellingPriceCentavos,
    Expression<String>? barcode,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<String>? costMode,
    Expression<int>? unitCostCentavos,
    Expression<int>? bulkCostCentavos,
    Expression<int>? bulkQuantity,
    Expression<int>? packagingCostCentavos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (productId != null) 'product_id': productId,
      if (label != null) 'label': label,
      if (baseQuantity != null) 'base_quantity': baseQuantity,
      if (sellingPriceCentavos != null)
        'selling_price_centavos': sellingPriceCentavos,
      if (barcode != null) 'barcode': barcode,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (costMode != null) 'cost_mode': costMode,
      if (unitCostCentavos != null) 'unit_cost_centavos': unitCostCentavos,
      if (bulkCostCentavos != null) 'bulk_cost_centavos': bulkCostCentavos,
      if (bulkQuantity != null) 'bulk_quantity': bulkQuantity,
      if (packagingCostCentavos != null)
        'packaging_cost_centavos': packagingCostCentavos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductVariantsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? productId,
    Value<String>? label,
    Value<int>? baseQuantity,
    Value<int>? sellingPriceCentavos,
    Value<String?>? barcode,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<String?>? costMode,
    Value<int?>? unitCostCentavos,
    Value<int?>? bulkCostCentavos,
    Value<int?>? bulkQuantity,
    Value<int?>? packagingCostCentavos,
    Value<int>? rowid,
  }) {
    return ProductVariantsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      productId: productId ?? this.productId,
      label: label ?? this.label,
      baseQuantity: baseQuantity ?? this.baseQuantity,
      sellingPriceCentavos: sellingPriceCentavos ?? this.sellingPriceCentavos,
      barcode: barcode ?? this.barcode,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      costMode: costMode ?? this.costMode,
      unitCostCentavos: unitCostCentavos ?? this.unitCostCentavos,
      bulkCostCentavos: bulkCostCentavos ?? this.bulkCostCentavos,
      bulkQuantity: bulkQuantity ?? this.bulkQuantity,
      packagingCostCentavos:
          packagingCostCentavos ?? this.packagingCostCentavos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (baseQuantity.present) {
      map['base_quantity'] = Variable<int>(baseQuantity.value);
    }
    if (sellingPriceCentavos.present) {
      map['selling_price_centavos'] = Variable<int>(sellingPriceCentavos.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (costMode.present) {
      map['cost_mode'] = Variable<String>(costMode.value);
    }
    if (unitCostCentavos.present) {
      map['unit_cost_centavos'] = Variable<int>(unitCostCentavos.value);
    }
    if (bulkCostCentavos.present) {
      map['bulk_cost_centavos'] = Variable<int>(bulkCostCentavos.value);
    }
    if (bulkQuantity.present) {
      map['bulk_quantity'] = Variable<int>(bulkQuantity.value);
    }
    if (packagingCostCentavos.present) {
      map['packaging_cost_centavos'] = Variable<int>(
        packagingCostCentavos.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('baseQuantity: $baseQuantity, ')
          ..write('sellingPriceCentavos: $sellingPriceCentavos, ')
          ..write('barcode: $barcode, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('costMode: $costMode, ')
          ..write('unitCostCentavos: $unitCostCentavos, ')
          ..write('bulkCostCentavos: $bulkCostCentavos, ')
          ..write('bulkQuantity: $bulkQuantity, ')
          ..write('packagingCostCentavos: $packagingCostCentavos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductPhotosTable extends ProductPhotos
    with TableInfo<$ProductPhotosTable, ProductPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    check: () => ComparableExpr(sizeBytes).isBiggerThanValue(0),
    type: DriftSqlType.int,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    productId,
    relativePath,
    mimeType,
    sizeBytes,
    sha256,
    status,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $ProductPhotosTable createAlias(String alias) {
    return $ProductPhotosTable(attachedDatabase, alias);
  }
}

class ProductPhoto extends DataClass implements Insertable<ProductPhoto> {
  final String id;
  final String storeId;
  final String productId;

  /// e.g. `3f2c….jpg`, relative to the photo folder. Never absolute.
  final String relativePath;
  final String mimeType;
  final int sizeBytes;
  final String sha256;

  /// `active`, `replaced` or `removed`.
  final String status;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const ProductPhoto({
    required this.id,
    required this.storeId,
    required this.productId,
    required this.relativePath,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
    required this.status,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['product_id'] = Variable<String>(productId);
    map['relative_path'] = Variable<String>(relativePath);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['status'] = Variable<String>(status);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  ProductPhotosCompanion toCompanion(bool nullToAbsent) {
    return ProductPhotosCompanion(
      id: Value(id),
      storeId: Value(storeId),
      productId: Value(productId),
      relativePath: Value(relativePath),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      status: Value(status),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory ProductPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductPhoto(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      productId: serializer.fromJson<String>(json['productId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      status: serializer.fromJson<String>(json['status']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'productId': serializer.toJson<String>(productId),
      'relativePath': serializer.toJson<String>(relativePath),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'status': serializer.toJson<String>(status),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  ProductPhoto copyWith({
    String? id,
    String? storeId,
    String? productId,
    String? relativePath,
    String? mimeType,
    int? sizeBytes,
    String? sha256,
    String? status,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => ProductPhoto(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    productId: productId ?? this.productId,
    relativePath: relativePath ?? this.relativePath,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    status: status ?? this.status,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  ProductPhoto copyWithCompanion(ProductPhotosCompanion data) {
    return ProductPhoto(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      productId: data.productId.present ? data.productId.value : this.productId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      status: data.status.present ? data.status.value : this.status,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductPhoto(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('relativePath: $relativePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('status: $status, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    productId,
    relativePath,
    mimeType,
    sizeBytes,
    sha256,
    status,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductPhoto &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.productId == this.productId &&
          other.relativePath == this.relativePath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.status == this.status &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class ProductPhotosCompanion extends UpdateCompanion<ProductPhoto> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> productId;
  final Value<String> relativePath;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<String> status;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const ProductPhotosCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.productId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductPhotosCompanion.insert({
    required String id,
    required String storeId,
    required String productId,
    required String relativePath,
    required String mimeType,
    required int sizeBytes,
    required String sha256,
    required String status,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       productId = Value(productId),
       relativePath = Value(relativePath),
       mimeType = Value(mimeType),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       status = Value(status),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<ProductPhoto> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? productId,
    Expression<String>? relativePath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<String>? status,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (productId != null) 'product_id': productId,
      if (relativePath != null) 'relative_path': relativePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (status != null) 'status': status,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? productId,
    Value<String>? relativePath,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<String>? status,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return ProductPhotosCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      productId: productId ?? this.productId,
      relativePath: relativePath ?? this.relativePath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      status: status ?? this.status,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductPhotosCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('productId: $productId, ')
          ..write('relativePath: $relativePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('status: $status, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES devices (id)',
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
  static const VerificationMeta _operationTypeMeta = const VerificationMeta(
    'operationType',
  );
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
    'operation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _payloadVersionMeta = const VerificationMeta(
    'payloadVersion',
  );
  @override
  late final GeneratedColumn<int> payloadVersion = GeneratedColumn<int>(
    'payload_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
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
  @override
  List<GeneratedColumn> get $columns => [
    operationId,
    storeId,
    deviceId,
    entityType,
    entityId,
    operationType,
    payloadJson,
    payloadVersion,
    createdAtUtc,
    status,
    retryCount,
    lastError,
    sequence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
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
    if (data.containsKey('operation_type')) {
      context.handle(
        _operationTypeMeta,
        operationType.isAcceptableOrUnknown(
          data['operation_type']!,
          _operationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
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
    if (data.containsKey('payload_version')) {
      context.handle(
        _payloadVersionMeta,
        payloadVersion.isAcceptableOrUnknown(
          data['payload_version']!,
          _payloadVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadVersionMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      payloadVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payload_version'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final String operationId;
  final String storeId;
  final String deviceId;
  final String entityType;
  final String entityId;

  /// `create`, `update` or `delete`.
  final String operationType;
  final String payloadJson;
  final int payloadVersion;
  final int createdAtUtc;

  /// `pending` only on Day 1.
  final String status;
  final int retryCount;
  final String? lastError;

  /// Monotonic write order (1, 2, 3, …). Operations are pushed in this
  /// order so dependencies (category → product → variant → photo) hold.
  /// Explicit because SQLite rowids may be renumbered by VACUUM.
  final int sequence;
  const OutboxEntry({
    required this.operationId,
    required this.storeId,
    required this.deviceId,
    required this.entityType,
    required this.entityId,
    required this.operationType,
    required this.payloadJson,
    required this.payloadVersion,
    required this.createdAtUtc,
    required this.status,
    required this.retryCount,
    this.lastError,
    required this.sequence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['store_id'] = Variable<String>(storeId);
    map['device_id'] = Variable<String>(deviceId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation_type'] = Variable<String>(operationType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['payload_version'] = Variable<int>(payloadVersion);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['sequence'] = Variable<int>(sequence);
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      operationId: Value(operationId),
      storeId: Value(storeId),
      deviceId: Value(deviceId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operationType: Value(operationType),
      payloadJson: Value(payloadJson),
      payloadVersion: Value(payloadVersion),
      createdAtUtc: Value(createdAtUtc),
      status: Value(status),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      sequence: Value(sequence),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      operationId: serializer.fromJson<String>(json['operationId']),
      storeId: serializer.fromJson<String>(json['storeId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operationType: serializer.fromJson<String>(json['operationType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      payloadVersion: serializer.fromJson<int>(json['payloadVersion']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      sequence: serializer.fromJson<int>(json['sequence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'storeId': serializer.toJson<String>(storeId),
      'deviceId': serializer.toJson<String>(deviceId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operationType': serializer.toJson<String>(operationType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'payloadVersion': serializer.toJson<int>(payloadVersion),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'sequence': serializer.toJson<int>(sequence),
    };
  }

  OutboxEntry copyWith({
    String? operationId,
    String? storeId,
    String? deviceId,
    String? entityType,
    String? entityId,
    String? operationType,
    String? payloadJson,
    int? payloadVersion,
    int? createdAtUtc,
    String? status,
    int? retryCount,
    Value<String?> lastError = const Value.absent(),
    int? sequence,
  }) => OutboxEntry(
    operationId: operationId ?? this.operationId,
    storeId: storeId ?? this.storeId,
    deviceId: deviceId ?? this.deviceId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operationType: operationType ?? this.operationType,
    payloadJson: payloadJson ?? this.payloadJson,
    payloadVersion: payloadVersion ?? this.payloadVersion,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    lastError: lastError.present ? lastError.value : this.lastError,
    sequence: sequence ?? this.sequence,
  );
  OutboxEntry copyWithCompanion(SyncOutboxCompanion data) {
    return OutboxEntry(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      payloadVersion: data.payloadVersion.present
          ? data.payloadVersion.value
          : this.payloadVersion,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      status: data.status.present ? data.status.value : this.status,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('operationId: $operationId, ')
          ..write('storeId: $storeId, ')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadVersion: $payloadVersion, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('sequence: $sequence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    operationId,
    storeId,
    deviceId,
    entityType,
    entityId,
    operationType,
    payloadJson,
    payloadVersion,
    createdAtUtc,
    status,
    retryCount,
    lastError,
    sequence,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.operationId == this.operationId &&
          other.storeId == this.storeId &&
          other.deviceId == this.deviceId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operationType == this.operationType &&
          other.payloadJson == this.payloadJson &&
          other.payloadVersion == this.payloadVersion &&
          other.createdAtUtc == this.createdAtUtc &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.sequence == this.sequence);
}

class SyncOutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<String> operationId;
  final Value<String> storeId;
  final Value<String> deviceId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operationType;
  final Value<String> payloadJson;
  final Value<int> payloadVersion;
  final Value<int> createdAtUtc;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<int> sequence;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.operationId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operationType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.payloadVersion = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.sequence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String operationId,
    required String storeId,
    required String deviceId,
    required String entityType,
    required String entityId,
    required String operationType,
    required String payloadJson,
    required int payloadVersion,
    required int createdAtUtc,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.sequence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       storeId = Value(storeId),
       deviceId = Value(deviceId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operationType = Value(operationType),
       payloadJson = Value(payloadJson),
       payloadVersion = Value(payloadVersion),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<OutboxEntry> custom({
    Expression<String>? operationId,
    Expression<String>? storeId,
    Expression<String>? deviceId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operationType,
    Expression<String>? payloadJson,
    Expression<int>? payloadVersion,
    Expression<int>? createdAtUtc,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<int>? sequence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (storeId != null) 'store_id': storeId,
      if (deviceId != null) 'device_id': deviceId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operationType != null) 'operation_type': operationType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (payloadVersion != null) 'payload_version': payloadVersion,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (sequence != null) 'sequence': sequence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? operationId,
    Value<String>? storeId,
    Value<String>? deviceId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operationType,
    Value<String>? payloadJson,
    Value<int>? payloadVersion,
    Value<int>? createdAtUtc,
    Value<String>? status,
    Value<int>? retryCount,
    Value<String?>? lastError,
    Value<int>? sequence,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      operationId: operationId ?? this.operationId,
      storeId: storeId ?? this.storeId,
      deviceId: deviceId ?? this.deviceId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operationType: operationType ?? this.operationType,
      payloadJson: payloadJson ?? this.payloadJson,
      payloadVersion: payloadVersion ?? this.payloadVersion,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      sequence: sequence ?? this.sequence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (payloadVersion.present) {
      map['payload_version'] = Variable<int>(payloadVersion.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('operationId: $operationId, ')
          ..write('storeId: $storeId, ')
          ..write('deviceId: $deviceId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('payloadVersion: $payloadVersion, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('sequence: $sequence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitDefinitionsTable extends UnitDefinitions
    with TableInfo<$UnitDefinitionsTable, UnitDefinition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _normalizedLabelMeta = const VerificationMeta(
    'normalizedLabel',
  );
  @override
  late final GeneratedColumn<String> normalizedLabel = GeneratedColumn<String>(
    'normalized_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dimensionMeta = const VerificationMeta(
    'dimension',
  );
  @override
  late final GeneratedColumn<String> dimension = GeneratedColumn<String>(
    'dimension',
    aliasedName,
    false,
    check: () => dimension.isIn(const ['count', 'mass', 'volume', 'time']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _factorMeta = const VerificationMeta('factor');
  @override
  late final GeneratedColumn<int> factor = GeneratedColumn<int>(
    'factor',
    aliasedName,
    false,
    check: () => ComparableExpr(factor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    code,
    label,
    normalizedLabel,
    dimension,
    factor,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unit_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitDefinition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('normalized_label')) {
      context.handle(
        _normalizedLabelMeta,
        normalizedLabel.isAcceptableOrUnknown(
          data['normalized_label']!,
          _normalizedLabelMeta,
        ),
      );
    }
    if (data.containsKey('dimension')) {
      context.handle(
        _dimensionMeta,
        dimension.isAcceptableOrUnknown(data['dimension']!, _dimensionMeta),
      );
    } else if (isInserting) {
      context.missing(_dimensionMeta);
    }
    if (data.containsKey('factor')) {
      context.handle(
        _factorMeta,
        factor.isAcceptableOrUnknown(data['factor']!, _factorMeta),
      );
    } else if (isInserting) {
      context.missing(_factorMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, storeId},
  ];
  @override
  UnitDefinition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitDefinition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      normalizedLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_label'],
      ),
      dimension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimension'],
      )!,
      factor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $UnitDefinitionsTable createAlias(String alias) {
    return $UnitDefinitionsTable(attachedDatabase, alias);
  }
}

class UnitDefinition extends DataClass implements Insertable<UnitDefinition> {
  final String id;
  final String storeId;

  /// Standard unit key (`piece`, `pack`, `hour`, …); NULL for owner units.
  final String? code;

  /// Owner-defined label; NULL for standard units (localized in the app).
  final String? label;
  final String? normalizedLabel;

  /// `count`, `mass`, `volume` or `time`.
  final String dimension;

  /// Base units per one of this unit (kg = 1000 g, hour = 60 minutes).
  final int factor;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const UnitDefinition({
    required this.id,
    required this.storeId,
    this.code,
    this.label,
    this.normalizedLabel,
    required this.dimension,
    required this.factor,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || normalizedLabel != null) {
      map['normalized_label'] = Variable<String>(normalizedLabel);
    }
    map['dimension'] = Variable<String>(dimension);
    map['factor'] = Variable<int>(factor);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  UnitDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return UnitDefinitionsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      normalizedLabel: normalizedLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedLabel),
      dimension: Value(dimension),
      factor: Value(factor),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory UnitDefinition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitDefinition(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      code: serializer.fromJson<String?>(json['code']),
      label: serializer.fromJson<String?>(json['label']),
      normalizedLabel: serializer.fromJson<String?>(json['normalizedLabel']),
      dimension: serializer.fromJson<String>(json['dimension']),
      factor: serializer.fromJson<int>(json['factor']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'code': serializer.toJson<String?>(code),
      'label': serializer.toJson<String?>(label),
      'normalizedLabel': serializer.toJson<String?>(normalizedLabel),
      'dimension': serializer.toJson<String>(dimension),
      'factor': serializer.toJson<int>(factor),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  UnitDefinition copyWith({
    String? id,
    String? storeId,
    Value<String?> code = const Value.absent(),
    Value<String?> label = const Value.absent(),
    Value<String?> normalizedLabel = const Value.absent(),
    String? dimension,
    int? factor,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => UnitDefinition(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    code: code.present ? code.value : this.code,
    label: label.present ? label.value : this.label,
    normalizedLabel: normalizedLabel.present
        ? normalizedLabel.value
        : this.normalizedLabel,
    dimension: dimension ?? this.dimension,
    factor: factor ?? this.factor,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  UnitDefinition copyWithCompanion(UnitDefinitionsCompanion data) {
    return UnitDefinition(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      code: data.code.present ? data.code.value : this.code,
      label: data.label.present ? data.label.value : this.label,
      normalizedLabel: data.normalizedLabel.present
          ? data.normalizedLabel.value
          : this.normalizedLabel,
      dimension: data.dimension.present ? data.dimension.value : this.dimension,
      factor: data.factor.present ? data.factor.value : this.factor,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitDefinition(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('code: $code, ')
          ..write('label: $label, ')
          ..write('normalizedLabel: $normalizedLabel, ')
          ..write('dimension: $dimension, ')
          ..write('factor: $factor, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    code,
    label,
    normalizedLabel,
    dimension,
    factor,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitDefinition &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.code == this.code &&
          other.label == this.label &&
          other.normalizedLabel == this.normalizedLabel &&
          other.dimension == this.dimension &&
          other.factor == this.factor &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class UnitDefinitionsCompanion extends UpdateCompanion<UnitDefinition> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> code;
  final Value<String?> label;
  final Value<String?> normalizedLabel;
  final Value<String> dimension;
  final Value<int> factor;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const UnitDefinitionsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.code = const Value.absent(),
    this.label = const Value.absent(),
    this.normalizedLabel = const Value.absent(),
    this.dimension = const Value.absent(),
    this.factor = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitDefinitionsCompanion.insert({
    required String id,
    required String storeId,
    this.code = const Value.absent(),
    this.label = const Value.absent(),
    this.normalizedLabel = const Value.absent(),
    required String dimension,
    required int factor,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       dimension = Value(dimension),
       factor = Value(factor),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<UnitDefinition> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? code,
    Expression<String>? label,
    Expression<String>? normalizedLabel,
    Expression<String>? dimension,
    Expression<int>? factor,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (code != null) 'code': code,
      if (label != null) 'label': label,
      if (normalizedLabel != null) 'normalized_label': normalizedLabel,
      if (dimension != null) 'dimension': dimension,
      if (factor != null) 'factor': factor,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? code,
    Value<String?>? label,
    Value<String?>? normalizedLabel,
    Value<String>? dimension,
    Value<int>? factor,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return UnitDefinitionsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      code: code ?? this.code,
      label: label ?? this.label,
      normalizedLabel: normalizedLabel ?? this.normalizedLabel,
      dimension: dimension ?? this.dimension,
      factor: factor ?? this.factor,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (normalizedLabel.present) {
      map['normalized_label'] = Variable<String>(normalizedLabel.value);
    }
    if (dimension.present) {
      map['dimension'] = Variable<String>(dimension.value);
    }
    if (factor.present) {
      map['factor'] = Variable<int>(factor.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('code: $code, ')
          ..write('label: $label, ')
          ..write('normalizedLabel: $normalizedLabel, ')
          ..write('dimension: $dimension, ')
          ..write('factor: $factor, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServicePricingTable extends ServicePricing
    with TableInfo<$ServicePricingTable, ServicePricingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServicePricingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    check: () =>
        mode.isIn(const ['fixed', 'per_quantity', 'per_duration', 'manual']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manualMinCentavosMeta = const VerificationMeta(
    'manualMinCentavos',
  );
  @override
  late final GeneratedColumn<int> manualMinCentavos = GeneratedColumn<int>(
    'manual_min_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(manualMinCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manualMaxCentavosMeta = const VerificationMeta(
    'manualMaxCentavos',
  );
  @override
  late final GeneratedColumn<int> manualMaxCentavos = GeneratedColumn<int>(
    'manual_max_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(manualMaxCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    variantId,
    storeId,
    mode,
    unitId,
    manualMinCentavos,
    manualMaxCentavos,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_pricing';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServicePricingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('manual_min_centavos')) {
      context.handle(
        _manualMinCentavosMeta,
        manualMinCentavos.isAcceptableOrUnknown(
          data['manual_min_centavos']!,
          _manualMinCentavosMeta,
        ),
      );
    }
    if (data.containsKey('manual_max_centavos')) {
      context.handle(
        _manualMaxCentavosMeta,
        manualMaxCentavos.isAcceptableOrUnknown(
          data['manual_max_centavos']!,
          _manualMaxCentavosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {variantId};
  @override
  ServicePricingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServicePricingRow(
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      manualMinCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_min_centavos'],
      ),
      manualMaxCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_max_centavos'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $ServicePricingTable createAlias(String alias) {
    return $ServicePricingTable(attachedDatabase, alias);
  }
}

class ServicePricingRow extends DataClass
    implements Insertable<ServicePricingRow> {
  final String variantId;
  final String storeId;

  /// `fixed`, `per_quantity`, `per_duration` or `manual`.
  final String mode;

  /// Required for per_quantity (count unit) and per_duration (time unit).
  final String? unitId;

  /// Bounds for `manual` amounts (inclusive). Never negative.
  final int? manualMinCentavos;
  final int? manualMaxCentavos;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const ServicePricingRow({
    required this.variantId,
    required this.storeId,
    required this.mode,
    this.unitId,
    this.manualMinCentavos,
    this.manualMaxCentavos,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['variant_id'] = Variable<String>(variantId);
    map['store_id'] = Variable<String>(storeId);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || manualMinCentavos != null) {
      map['manual_min_centavos'] = Variable<int>(manualMinCentavos);
    }
    if (!nullToAbsent || manualMaxCentavos != null) {
      map['manual_max_centavos'] = Variable<int>(manualMaxCentavos);
    }
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  ServicePricingCompanion toCompanion(bool nullToAbsent) {
    return ServicePricingCompanion(
      variantId: Value(variantId),
      storeId: Value(storeId),
      mode: Value(mode),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      manualMinCentavos: manualMinCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(manualMinCentavos),
      manualMaxCentavos: manualMaxCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(manualMaxCentavos),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory ServicePricingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServicePricingRow(
      variantId: serializer.fromJson<String>(json['variantId']),
      storeId: serializer.fromJson<String>(json['storeId']),
      mode: serializer.fromJson<String>(json['mode']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      manualMinCentavos: serializer.fromJson<int?>(json['manualMinCentavos']),
      manualMaxCentavos: serializer.fromJson<int?>(json['manualMaxCentavos']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'variantId': serializer.toJson<String>(variantId),
      'storeId': serializer.toJson<String>(storeId),
      'mode': serializer.toJson<String>(mode),
      'unitId': serializer.toJson<String?>(unitId),
      'manualMinCentavos': serializer.toJson<int?>(manualMinCentavos),
      'manualMaxCentavos': serializer.toJson<int?>(manualMaxCentavos),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  ServicePricingRow copyWith({
    String? variantId,
    String? storeId,
    String? mode,
    Value<String?> unitId = const Value.absent(),
    Value<int?> manualMinCentavos = const Value.absent(),
    Value<int?> manualMaxCentavos = const Value.absent(),
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => ServicePricingRow(
    variantId: variantId ?? this.variantId,
    storeId: storeId ?? this.storeId,
    mode: mode ?? this.mode,
    unitId: unitId.present ? unitId.value : this.unitId,
    manualMinCentavos: manualMinCentavos.present
        ? manualMinCentavos.value
        : this.manualMinCentavos,
    manualMaxCentavos: manualMaxCentavos.present
        ? manualMaxCentavos.value
        : this.manualMaxCentavos,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  ServicePricingRow copyWithCompanion(ServicePricingCompanion data) {
    return ServicePricingRow(
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      mode: data.mode.present ? data.mode.value : this.mode,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      manualMinCentavos: data.manualMinCentavos.present
          ? data.manualMinCentavos.value
          : this.manualMinCentavos,
      manualMaxCentavos: data.manualMaxCentavos.present
          ? data.manualMaxCentavos.value
          : this.manualMaxCentavos,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServicePricingRow(')
          ..write('variantId: $variantId, ')
          ..write('storeId: $storeId, ')
          ..write('mode: $mode, ')
          ..write('unitId: $unitId, ')
          ..write('manualMinCentavos: $manualMinCentavos, ')
          ..write('manualMaxCentavos: $manualMaxCentavos, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    variantId,
    storeId,
    mode,
    unitId,
    manualMinCentavos,
    manualMaxCentavos,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServicePricingRow &&
          other.variantId == this.variantId &&
          other.storeId == this.storeId &&
          other.mode == this.mode &&
          other.unitId == this.unitId &&
          other.manualMinCentavos == this.manualMinCentavos &&
          other.manualMaxCentavos == this.manualMaxCentavos &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class ServicePricingCompanion extends UpdateCompanion<ServicePricingRow> {
  final Value<String> variantId;
  final Value<String> storeId;
  final Value<String> mode;
  final Value<String?> unitId;
  final Value<int?> manualMinCentavos;
  final Value<int?> manualMaxCentavos;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const ServicePricingCompanion({
    this.variantId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.mode = const Value.absent(),
    this.unitId = const Value.absent(),
    this.manualMinCentavos = const Value.absent(),
    this.manualMaxCentavos = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServicePricingCompanion.insert({
    required String variantId,
    required String storeId,
    required String mode,
    this.unitId = const Value.absent(),
    this.manualMinCentavos = const Value.absent(),
    this.manualMaxCentavos = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : variantId = Value(variantId),
       storeId = Value(storeId),
       mode = Value(mode),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<ServicePricingRow> custom({
    Expression<String>? variantId,
    Expression<String>? storeId,
    Expression<String>? mode,
    Expression<String>? unitId,
    Expression<int>? manualMinCentavos,
    Expression<int>? manualMaxCentavos,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (variantId != null) 'variant_id': variantId,
      if (storeId != null) 'store_id': storeId,
      if (mode != null) 'mode': mode,
      if (unitId != null) 'unit_id': unitId,
      if (manualMinCentavos != null) 'manual_min_centavos': manualMinCentavos,
      if (manualMaxCentavos != null) 'manual_max_centavos': manualMaxCentavos,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServicePricingCompanion copyWith({
    Value<String>? variantId,
    Value<String>? storeId,
    Value<String>? mode,
    Value<String?>? unitId,
    Value<int?>? manualMinCentavos,
    Value<int?>? manualMaxCentavos,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return ServicePricingCompanion(
      variantId: variantId ?? this.variantId,
      storeId: storeId ?? this.storeId,
      mode: mode ?? this.mode,
      unitId: unitId ?? this.unitId,
      manualMinCentavos: manualMinCentavos ?? this.manualMinCentavos,
      manualMaxCentavos: manualMaxCentavos ?? this.manualMaxCentavos,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (manualMinCentavos.present) {
      map['manual_min_centavos'] = Variable<int>(manualMinCentavos.value);
    }
    if (manualMaxCentavos.present) {
      map['manual_max_centavos'] = Variable<int>(manualMaxCentavos.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServicePricingCompanion(')
          ..write('variantId: $variantId, ')
          ..write('storeId: $storeId, ')
          ..write('mode: $mode, ')
          ..write('unitId: $unitId, ')
          ..write('manualMinCentavos: $manualMinCentavos, ')
          ..write('manualMaxCentavos: $manualMaxCentavos, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AddonLinksTable extends AddonLinks
    with TableInfo<$AddonLinksTable, AddonLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AddonLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _parentProductIdMeta = const VerificationMeta(
    'parentProductId',
  );
  @override
  late final GeneratedColumn<String> parentProductId = GeneratedColumn<String>(
    'parent_product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentVariantIdMeta = const VerificationMeta(
    'parentVariantId',
  );
  @override
  late final GeneratedColumn<String> parentVariantId = GeneratedColumn<String>(
    'parent_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addonVariantIdMeta = const VerificationMeta(
    'addonVariantId',
  );
  @override
  late final GeneratedColumn<String> addonVariantId = GeneratedColumn<String>(
    'addon_variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requiredMeta = const VerificationMeta(
    'required',
  );
  @override
  late final GeneratedColumn<bool> required = GeneratedColumn<bool>(
    'required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chargePerMeta = const VerificationMeta(
    'chargePer',
  );
  @override
  late final GeneratedColumn<String> chargePer = GeneratedColumn<String>(
    'charge_per',
    aliasedName,
    false,
    check: () => chargePer.isIn(const ['unit', 'line']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultQuantityMeta = const VerificationMeta(
    'defaultQuantity',
  );
  @override
  late final GeneratedColumn<int> defaultQuantity = GeneratedColumn<int>(
    'default_quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(defaultQuantity).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minQuantityMeta = const VerificationMeta(
    'minQuantity',
  );
  @override
  late final GeneratedColumn<int> minQuantity = GeneratedColumn<int>(
    'min_quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(minQuantity).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxQuantityMeta = const VerificationMeta(
    'maxQuantity',
  );
  @override
  late final GeneratedColumn<int> maxQuantity = GeneratedColumn<int>(
    'max_quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(maxQuantity).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    parentProductId,
    parentVariantId,
    addonVariantId,
    required,
    chargePer,
    defaultQuantity,
    minQuantity,
    maxQuantity,
    sortOrder,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'addon_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<AddonLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('parent_product_id')) {
      context.handle(
        _parentProductIdMeta,
        parentProductId.isAcceptableOrUnknown(
          data['parent_product_id']!,
          _parentProductIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parentProductIdMeta);
    }
    if (data.containsKey('parent_variant_id')) {
      context.handle(
        _parentVariantIdMeta,
        parentVariantId.isAcceptableOrUnknown(
          data['parent_variant_id']!,
          _parentVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('addon_variant_id')) {
      context.handle(
        _addonVariantIdMeta,
        addonVariantId.isAcceptableOrUnknown(
          data['addon_variant_id']!,
          _addonVariantIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addonVariantIdMeta);
    }
    if (data.containsKey('required')) {
      context.handle(
        _requiredMeta,
        required.isAcceptableOrUnknown(data['required']!, _requiredMeta),
      );
    }
    if (data.containsKey('charge_per')) {
      context.handle(
        _chargePerMeta,
        chargePer.isAcceptableOrUnknown(data['charge_per']!, _chargePerMeta),
      );
    } else if (isInserting) {
      context.missing(_chargePerMeta);
    }
    if (data.containsKey('default_quantity')) {
      context.handle(
        _defaultQuantityMeta,
        defaultQuantity.isAcceptableOrUnknown(
          data['default_quantity']!,
          _defaultQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultQuantityMeta);
    }
    if (data.containsKey('min_quantity')) {
      context.handle(
        _minQuantityMeta,
        minQuantity.isAcceptableOrUnknown(
          data['min_quantity']!,
          _minQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minQuantityMeta);
    }
    if (data.containsKey('max_quantity')) {
      context.handle(
        _maxQuantityMeta,
        maxQuantity.isAcceptableOrUnknown(
          data['max_quantity']!,
          _maxQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxQuantityMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AddonLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AddonLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      parentProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_product_id'],
      )!,
      parentVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_variant_id'],
      ),
      addonVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}addon_variant_id'],
      )!,
      required: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}required'],
      )!,
      chargePer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}charge_per'],
      )!,
      defaultQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_quantity'],
      )!,
      minQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_quantity'],
      )!,
      maxQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_quantity'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $AddonLinksTable createAlias(String alias) {
    return $AddonLinksTable(attachedDatabase, alias);
  }
}

class AddonLink extends DataClass implements Insertable<AddonLink> {
  final String id;
  final String storeId;
  final String parentProductId;
  final String? parentVariantId;
  final String addonVariantId;
  final bool required;

  /// `unit` (per parent unit sold) or `line` (once per cart line).
  final String chargePer;
  final int defaultQuantity;
  final int minQuantity;
  final int maxQuantity;
  final int sortOrder;
  final bool active;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const AddonLink({
    required this.id,
    required this.storeId,
    required this.parentProductId,
    this.parentVariantId,
    required this.addonVariantId,
    required this.required,
    required this.chargePer,
    required this.defaultQuantity,
    required this.minQuantity,
    required this.maxQuantity,
    required this.sortOrder,
    required this.active,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['parent_product_id'] = Variable<String>(parentProductId);
    if (!nullToAbsent || parentVariantId != null) {
      map['parent_variant_id'] = Variable<String>(parentVariantId);
    }
    map['addon_variant_id'] = Variable<String>(addonVariantId);
    map['required'] = Variable<bool>(required);
    map['charge_per'] = Variable<String>(chargePer);
    map['default_quantity'] = Variable<int>(defaultQuantity);
    map['min_quantity'] = Variable<int>(minQuantity);
    map['max_quantity'] = Variable<int>(maxQuantity);
    map['sort_order'] = Variable<int>(sortOrder);
    map['active'] = Variable<bool>(active);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  AddonLinksCompanion toCompanion(bool nullToAbsent) {
    return AddonLinksCompanion(
      id: Value(id),
      storeId: Value(storeId),
      parentProductId: Value(parentProductId),
      parentVariantId: parentVariantId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentVariantId),
      addonVariantId: Value(addonVariantId),
      required: Value(required),
      chargePer: Value(chargePer),
      defaultQuantity: Value(defaultQuantity),
      minQuantity: Value(minQuantity),
      maxQuantity: Value(maxQuantity),
      sortOrder: Value(sortOrder),
      active: Value(active),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory AddonLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AddonLink(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      parentProductId: serializer.fromJson<String>(json['parentProductId']),
      parentVariantId: serializer.fromJson<String?>(json['parentVariantId']),
      addonVariantId: serializer.fromJson<String>(json['addonVariantId']),
      required: serializer.fromJson<bool>(json['required']),
      chargePer: serializer.fromJson<String>(json['chargePer']),
      defaultQuantity: serializer.fromJson<int>(json['defaultQuantity']),
      minQuantity: serializer.fromJson<int>(json['minQuantity']),
      maxQuantity: serializer.fromJson<int>(json['maxQuantity']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      active: serializer.fromJson<bool>(json['active']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'parentProductId': serializer.toJson<String>(parentProductId),
      'parentVariantId': serializer.toJson<String?>(parentVariantId),
      'addonVariantId': serializer.toJson<String>(addonVariantId),
      'required': serializer.toJson<bool>(required),
      'chargePer': serializer.toJson<String>(chargePer),
      'defaultQuantity': serializer.toJson<int>(defaultQuantity),
      'minQuantity': serializer.toJson<int>(minQuantity),
      'maxQuantity': serializer.toJson<int>(maxQuantity),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'active': serializer.toJson<bool>(active),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  AddonLink copyWith({
    String? id,
    String? storeId,
    String? parentProductId,
    Value<String?> parentVariantId = const Value.absent(),
    String? addonVariantId,
    bool? required,
    String? chargePer,
    int? defaultQuantity,
    int? minQuantity,
    int? maxQuantity,
    int? sortOrder,
    bool? active,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => AddonLink(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    parentProductId: parentProductId ?? this.parentProductId,
    parentVariantId: parentVariantId.present
        ? parentVariantId.value
        : this.parentVariantId,
    addonVariantId: addonVariantId ?? this.addonVariantId,
    required: required ?? this.required,
    chargePer: chargePer ?? this.chargePer,
    defaultQuantity: defaultQuantity ?? this.defaultQuantity,
    minQuantity: minQuantity ?? this.minQuantity,
    maxQuantity: maxQuantity ?? this.maxQuantity,
    sortOrder: sortOrder ?? this.sortOrder,
    active: active ?? this.active,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  AddonLink copyWithCompanion(AddonLinksCompanion data) {
    return AddonLink(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      parentProductId: data.parentProductId.present
          ? data.parentProductId.value
          : this.parentProductId,
      parentVariantId: data.parentVariantId.present
          ? data.parentVariantId.value
          : this.parentVariantId,
      addonVariantId: data.addonVariantId.present
          ? data.addonVariantId.value
          : this.addonVariantId,
      required: data.required.present ? data.required.value : this.required,
      chargePer: data.chargePer.present ? data.chargePer.value : this.chargePer,
      defaultQuantity: data.defaultQuantity.present
          ? data.defaultQuantity.value
          : this.defaultQuantity,
      minQuantity: data.minQuantity.present
          ? data.minQuantity.value
          : this.minQuantity,
      maxQuantity: data.maxQuantity.present
          ? data.maxQuantity.value
          : this.maxQuantity,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      active: data.active.present ? data.active.value : this.active,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AddonLink(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('parentProductId: $parentProductId, ')
          ..write('parentVariantId: $parentVariantId, ')
          ..write('addonVariantId: $addonVariantId, ')
          ..write('required: $required, ')
          ..write('chargePer: $chargePer, ')
          ..write('defaultQuantity: $defaultQuantity, ')
          ..write('minQuantity: $minQuantity, ')
          ..write('maxQuantity: $maxQuantity, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    parentProductId,
    parentVariantId,
    addonVariantId,
    required,
    chargePer,
    defaultQuantity,
    minQuantity,
    maxQuantity,
    sortOrder,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AddonLink &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.parentProductId == this.parentProductId &&
          other.parentVariantId == this.parentVariantId &&
          other.addonVariantId == this.addonVariantId &&
          other.required == this.required &&
          other.chargePer == this.chargePer &&
          other.defaultQuantity == this.defaultQuantity &&
          other.minQuantity == this.minQuantity &&
          other.maxQuantity == this.maxQuantity &&
          other.sortOrder == this.sortOrder &&
          other.active == this.active &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class AddonLinksCompanion extends UpdateCompanion<AddonLink> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> parentProductId;
  final Value<String?> parentVariantId;
  final Value<String> addonVariantId;
  final Value<bool> required;
  final Value<String> chargePer;
  final Value<int> defaultQuantity;
  final Value<int> minQuantity;
  final Value<int> maxQuantity;
  final Value<int> sortOrder;
  final Value<bool> active;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const AddonLinksCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.parentProductId = const Value.absent(),
    this.parentVariantId = const Value.absent(),
    this.addonVariantId = const Value.absent(),
    this.required = const Value.absent(),
    this.chargePer = const Value.absent(),
    this.defaultQuantity = const Value.absent(),
    this.minQuantity = const Value.absent(),
    this.maxQuantity = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AddonLinksCompanion.insert({
    required String id,
    required String storeId,
    required String parentProductId,
    this.parentVariantId = const Value.absent(),
    required String addonVariantId,
    this.required = const Value.absent(),
    required String chargePer,
    required int defaultQuantity,
    required int minQuantity,
    required int maxQuantity,
    this.sortOrder = const Value.absent(),
    this.active = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       parentProductId = Value(parentProductId),
       addonVariantId = Value(addonVariantId),
       chargePer = Value(chargePer),
       defaultQuantity = Value(defaultQuantity),
       minQuantity = Value(minQuantity),
       maxQuantity = Value(maxQuantity),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<AddonLink> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? parentProductId,
    Expression<String>? parentVariantId,
    Expression<String>? addonVariantId,
    Expression<bool>? required,
    Expression<String>? chargePer,
    Expression<int>? defaultQuantity,
    Expression<int>? minQuantity,
    Expression<int>? maxQuantity,
    Expression<int>? sortOrder,
    Expression<bool>? active,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (parentProductId != null) 'parent_product_id': parentProductId,
      if (parentVariantId != null) 'parent_variant_id': parentVariantId,
      if (addonVariantId != null) 'addon_variant_id': addonVariantId,
      if (required != null) 'required': required,
      if (chargePer != null) 'charge_per': chargePer,
      if (defaultQuantity != null) 'default_quantity': defaultQuantity,
      if (minQuantity != null) 'min_quantity': minQuantity,
      if (maxQuantity != null) 'max_quantity': maxQuantity,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (active != null) 'active': active,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AddonLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? parentProductId,
    Value<String?>? parentVariantId,
    Value<String>? addonVariantId,
    Value<bool>? required,
    Value<String>? chargePer,
    Value<int>? defaultQuantity,
    Value<int>? minQuantity,
    Value<int>? maxQuantity,
    Value<int>? sortOrder,
    Value<bool>? active,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return AddonLinksCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      parentProductId: parentProductId ?? this.parentProductId,
      parentVariantId: parentVariantId ?? this.parentVariantId,
      addonVariantId: addonVariantId ?? this.addonVariantId,
      required: required ?? this.required,
      chargePer: chargePer ?? this.chargePer,
      defaultQuantity: defaultQuantity ?? this.defaultQuantity,
      minQuantity: minQuantity ?? this.minQuantity,
      maxQuantity: maxQuantity ?? this.maxQuantity,
      sortOrder: sortOrder ?? this.sortOrder,
      active: active ?? this.active,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (parentProductId.present) {
      map['parent_product_id'] = Variable<String>(parentProductId.value);
    }
    if (parentVariantId.present) {
      map['parent_variant_id'] = Variable<String>(parentVariantId.value);
    }
    if (addonVariantId.present) {
      map['addon_variant_id'] = Variable<String>(addonVariantId.value);
    }
    if (required.present) {
      map['required'] = Variable<bool>(required.value);
    }
    if (chargePer.present) {
      map['charge_per'] = Variable<String>(chargePer.value);
    }
    if (defaultQuantity.present) {
      map['default_quantity'] = Variable<int>(defaultQuantity.value);
    }
    if (minQuantity.present) {
      map['min_quantity'] = Variable<int>(minQuantity.value);
    }
    if (maxQuantity.present) {
      map['max_quantity'] = Variable<int>(maxQuantity.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AddonLinksCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('parentProductId: $parentProductId, ')
          ..write('parentVariantId: $parentVariantId, ')
          ..write('addonVariantId: $addonVariantId, ')
          ..write('required: $required, ')
          ..write('chargePer: $chargePer, ')
          ..write('defaultQuantity: $defaultQuantity, ')
          ..write('minQuantity: $minQuantity, ')
          ..write('maxQuantity: $maxQuantity, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DepositRulesTable extends DepositRules
    with TableInfo<$DepositRulesTable, DepositRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepositRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _containerLabelMeta = const VerificationMeta(
    'containerLabel',
  );
  @override
  late final GeneratedColumn<String> containerLabel = GeneratedColumn<String>(
    'container_label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depositCentavosMeta = const VerificationMeta(
    'depositCentavos',
  );
  @override
  late final GeneratedColumn<int> depositCentavos = GeneratedColumn<int>(
    'deposit_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(depositCentavos).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _containersPerUnitMeta = const VerificationMeta(
    'containersPerUnit',
  );
  @override
  late final GeneratedColumn<int> containersPerUnit = GeneratedColumn<int>(
    'containers_per_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(containersPerUnit).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    variantId,
    containerLabel,
    depositCentavos,
    containersPerUnit,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deposit_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<DepositRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('container_label')) {
      context.handle(
        _containerLabelMeta,
        containerLabel.isAcceptableOrUnknown(
          data['container_label']!,
          _containerLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containerLabelMeta);
    }
    if (data.containsKey('deposit_centavos')) {
      context.handle(
        _depositCentavosMeta,
        depositCentavos.isAcceptableOrUnknown(
          data['deposit_centavos']!,
          _depositCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_depositCentavosMeta);
    }
    if (data.containsKey('containers_per_unit')) {
      context.handle(
        _containersPerUnitMeta,
        containersPerUnit.isAcceptableOrUnknown(
          data['containers_per_unit']!,
          _containersPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containersPerUnitMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DepositRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DepositRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      containerLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_label'],
      )!,
      depositCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deposit_centavos'],
      )!,
      containersPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}containers_per_unit'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $DepositRulesTable createAlias(String alias) {
    return $DepositRulesTable(attachedDatabase, alias);
  }
}

class DepositRuleRow extends DataClass implements Insertable<DepositRuleRow> {
  final String id;
  final String storeId;
  final String variantId;
  final String containerLabel;
  final int depositCentavos;
  final int containersPerUnit;
  final bool active;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const DepositRuleRow({
    required this.id,
    required this.storeId,
    required this.variantId,
    required this.containerLabel,
    required this.depositCentavos,
    required this.containersPerUnit,
    required this.active,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['variant_id'] = Variable<String>(variantId);
    map['container_label'] = Variable<String>(containerLabel);
    map['deposit_centavos'] = Variable<int>(depositCentavos);
    map['containers_per_unit'] = Variable<int>(containersPerUnit);
    map['active'] = Variable<bool>(active);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  DepositRulesCompanion toCompanion(bool nullToAbsent) {
    return DepositRulesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      variantId: Value(variantId),
      containerLabel: Value(containerLabel),
      depositCentavos: Value(depositCentavos),
      containersPerUnit: Value(containersPerUnit),
      active: Value(active),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory DepositRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DepositRuleRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      containerLabel: serializer.fromJson<String>(json['containerLabel']),
      depositCentavos: serializer.fromJson<int>(json['depositCentavos']),
      containersPerUnit: serializer.fromJson<int>(json['containersPerUnit']),
      active: serializer.fromJson<bool>(json['active']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'variantId': serializer.toJson<String>(variantId),
      'containerLabel': serializer.toJson<String>(containerLabel),
      'depositCentavos': serializer.toJson<int>(depositCentavos),
      'containersPerUnit': serializer.toJson<int>(containersPerUnit),
      'active': serializer.toJson<bool>(active),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  DepositRuleRow copyWith({
    String? id,
    String? storeId,
    String? variantId,
    String? containerLabel,
    int? depositCentavos,
    int? containersPerUnit,
    bool? active,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => DepositRuleRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    variantId: variantId ?? this.variantId,
    containerLabel: containerLabel ?? this.containerLabel,
    depositCentavos: depositCentavos ?? this.depositCentavos,
    containersPerUnit: containersPerUnit ?? this.containersPerUnit,
    active: active ?? this.active,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  DepositRuleRow copyWithCompanion(DepositRulesCompanion data) {
    return DepositRuleRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      containerLabel: data.containerLabel.present
          ? data.containerLabel.value
          : this.containerLabel,
      depositCentavos: data.depositCentavos.present
          ? data.depositCentavos.value
          : this.depositCentavos,
      containersPerUnit: data.containersPerUnit.present
          ? data.containersPerUnit.value
          : this.containersPerUnit,
      active: data.active.present ? data.active.value : this.active,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DepositRuleRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('containerLabel: $containerLabel, ')
          ..write('depositCentavos: $depositCentavos, ')
          ..write('containersPerUnit: $containersPerUnit, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    variantId,
    containerLabel,
    depositCentavos,
    containersPerUnit,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DepositRuleRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.variantId == this.variantId &&
          other.containerLabel == this.containerLabel &&
          other.depositCentavos == this.depositCentavos &&
          other.containersPerUnit == this.containersPerUnit &&
          other.active == this.active &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class DepositRulesCompanion extends UpdateCompanion<DepositRuleRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> variantId;
  final Value<String> containerLabel;
  final Value<int> depositCentavos;
  final Value<int> containersPerUnit;
  final Value<bool> active;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const DepositRulesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.containerLabel = const Value.absent(),
    this.depositCentavos = const Value.absent(),
    this.containersPerUnit = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepositRulesCompanion.insert({
    required String id,
    required String storeId,
    required String variantId,
    required String containerLabel,
    required int depositCentavos,
    required int containersPerUnit,
    this.active = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       variantId = Value(variantId),
       containerLabel = Value(containerLabel),
       depositCentavos = Value(depositCentavos),
       containersPerUnit = Value(containersPerUnit),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<DepositRuleRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? variantId,
    Expression<String>? containerLabel,
    Expression<int>? depositCentavos,
    Expression<int>? containersPerUnit,
    Expression<bool>? active,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (variantId != null) 'variant_id': variantId,
      if (containerLabel != null) 'container_label': containerLabel,
      if (depositCentavos != null) 'deposit_centavos': depositCentavos,
      if (containersPerUnit != null) 'containers_per_unit': containersPerUnit,
      if (active != null) 'active': active,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepositRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? variantId,
    Value<String>? containerLabel,
    Value<int>? depositCentavos,
    Value<int>? containersPerUnit,
    Value<bool>? active,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return DepositRulesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      variantId: variantId ?? this.variantId,
      containerLabel: containerLabel ?? this.containerLabel,
      depositCentavos: depositCentavos ?? this.depositCentavos,
      containersPerUnit: containersPerUnit ?? this.containersPerUnit,
      active: active ?? this.active,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (containerLabel.present) {
      map['container_label'] = Variable<String>(containerLabel.value);
    }
    if (depositCentavos.present) {
      map['deposit_centavos'] = Variable<int>(depositCentavos.value);
    }
    if (containersPerUnit.present) {
      map['containers_per_unit'] = Variable<int>(containersPerUnit.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepositRulesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('containerLabel: $containerLabel, ')
          ..write('depositCentavos: $depositCentavos, ')
          ..write('containersPerUnit: $containersPerUnit, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    variantId,
    sortOrder,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final String id;
  final String storeId;
  final String variantId;
  final int sortOrder;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const Favorite({
    required this.id,
    required this.storeId,
    required this.variantId,
    required this.sortOrder,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['variant_id'] = Variable<String>(variantId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      variantId: Value(variantId),
      sortOrder: Value(sortOrder),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'variantId': serializer.toJson<String>(variantId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  Favorite copyWith({
    String? id,
    String? storeId,
    String? variantId,
    int? sortOrder,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => Favorite(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    variantId: variantId ?? this.variantId,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    variantId,
    sortOrder,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.variantId == this.variantId &&
          other.sortOrder == this.sortOrder &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> variantId;
  final Value<int> sortOrder;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String id,
    required String storeId,
    required String variantId,
    required int sortOrder,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       variantId = Value(variantId),
       sortOrder = Value(sortOrder),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<Favorite> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? variantId,
    Expression<int>? sortOrder,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (variantId != null) 'variant_id': variantId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? variantId,
    Value<int>? sortOrder,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      variantId: variantId ?? this.variantId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinancialServicesTable extends FinancialServices
    with TableInfo<$FinancialServicesTable, FinancialService> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialServicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _providerLabelMeta = const VerificationMeta(
    'providerLabel',
  );
  @override
  late final GeneratedColumn<String> providerLabel = GeneratedColumn<String>(
    'provider_label',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    check: () => direction.isIn(const ['cash_in', 'cash_out']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeCollectionMeta = const VerificationMeta(
    'feeCollection',
  );
  @override
  late final GeneratedColumn<String> feeCollection = GeneratedColumn<String>(
    'fee_collection',
    aliasedName,
    false,
    check: () => feeCollection.isIn(const ['added', 'deducted', 'separate']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    check: () => currency.equals('PHP'),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    providerLabel,
    direction,
    feeCollection,
    currency,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_services';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialService> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('provider_label')) {
      context.handle(
        _providerLabelMeta,
        providerLabel.isAcceptableOrUnknown(
          data['provider_label']!,
          _providerLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerLabelMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('fee_collection')) {
      context.handle(
        _feeCollectionMeta,
        feeCollection.isAcceptableOrUnknown(
          data['fee_collection']!,
          _feeCollectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_feeCollectionMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, storeId},
  ];
  @override
  FinancialService map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialService(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      providerLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_label'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      feeCollection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fee_collection'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $FinancialServicesTable createAlias(String alias) {
    return $FinancialServicesTable(attachedDatabase, alias);
  }
}

class FinancialService extends DataClass
    implements Insertable<FinancialService> {
  final String id;
  final String storeId;
  final String providerLabel;

  /// `cash_in` or `cash_out`.
  final String direction;

  /// `added` (cash-in: customer pays principal + fee), `deducted`
  /// (cash-out: fee taken from payout) or `separate` (fee paid in cash).
  final String feeCollection;
  final String currency;
  final bool active;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const FinancialService({
    required this.id,
    required this.storeId,
    required this.providerLabel,
    required this.direction,
    required this.feeCollection,
    required this.currency,
    required this.active,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['provider_label'] = Variable<String>(providerLabel);
    map['direction'] = Variable<String>(direction);
    map['fee_collection'] = Variable<String>(feeCollection);
    map['currency'] = Variable<String>(currency);
    map['active'] = Variable<bool>(active);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  FinancialServicesCompanion toCompanion(bool nullToAbsent) {
    return FinancialServicesCompanion(
      id: Value(id),
      storeId: Value(storeId),
      providerLabel: Value(providerLabel),
      direction: Value(direction),
      feeCollection: Value(feeCollection),
      currency: Value(currency),
      active: Value(active),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory FinancialService.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialService(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      providerLabel: serializer.fromJson<String>(json['providerLabel']),
      direction: serializer.fromJson<String>(json['direction']),
      feeCollection: serializer.fromJson<String>(json['feeCollection']),
      currency: serializer.fromJson<String>(json['currency']),
      active: serializer.fromJson<bool>(json['active']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'providerLabel': serializer.toJson<String>(providerLabel),
      'direction': serializer.toJson<String>(direction),
      'feeCollection': serializer.toJson<String>(feeCollection),
      'currency': serializer.toJson<String>(currency),
      'active': serializer.toJson<bool>(active),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  FinancialService copyWith({
    String? id,
    String? storeId,
    String? providerLabel,
    String? direction,
    String? feeCollection,
    String? currency,
    bool? active,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => FinancialService(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    providerLabel: providerLabel ?? this.providerLabel,
    direction: direction ?? this.direction,
    feeCollection: feeCollection ?? this.feeCollection,
    currency: currency ?? this.currency,
    active: active ?? this.active,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  FinancialService copyWithCompanion(FinancialServicesCompanion data) {
    return FinancialService(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      providerLabel: data.providerLabel.present
          ? data.providerLabel.value
          : this.providerLabel,
      direction: data.direction.present ? data.direction.value : this.direction,
      feeCollection: data.feeCollection.present
          ? data.feeCollection.value
          : this.feeCollection,
      currency: data.currency.present ? data.currency.value : this.currency,
      active: data.active.present ? data.active.value : this.active,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialService(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('direction: $direction, ')
          ..write('feeCollection: $feeCollection, ')
          ..write('currency: $currency, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    providerLabel,
    direction,
    feeCollection,
    currency,
    active,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialService &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.providerLabel == this.providerLabel &&
          other.direction == this.direction &&
          other.feeCollection == this.feeCollection &&
          other.currency == this.currency &&
          other.active == this.active &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class FinancialServicesCompanion extends UpdateCompanion<FinancialService> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> providerLabel;
  final Value<String> direction;
  final Value<String> feeCollection;
  final Value<String> currency;
  final Value<bool> active;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const FinancialServicesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.providerLabel = const Value.absent(),
    this.direction = const Value.absent(),
    this.feeCollection = const Value.absent(),
    this.currency = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialServicesCompanion.insert({
    required String id,
    required String storeId,
    required String providerLabel,
    required String direction,
    required String feeCollection,
    this.currency = const Value.absent(),
    this.active = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       providerLabel = Value(providerLabel),
       direction = Value(direction),
       feeCollection = Value(feeCollection),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<FinancialService> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? providerLabel,
    Expression<String>? direction,
    Expression<String>? feeCollection,
    Expression<String>? currency,
    Expression<bool>? active,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (providerLabel != null) 'provider_label': providerLabel,
      if (direction != null) 'direction': direction,
      if (feeCollection != null) 'fee_collection': feeCollection,
      if (currency != null) 'currency': currency,
      if (active != null) 'active': active,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialServicesCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? providerLabel,
    Value<String>? direction,
    Value<String>? feeCollection,
    Value<String>? currency,
    Value<bool>? active,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return FinancialServicesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      providerLabel: providerLabel ?? this.providerLabel,
      direction: direction ?? this.direction,
      feeCollection: feeCollection ?? this.feeCollection,
      currency: currency ?? this.currency,
      active: active ?? this.active,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (providerLabel.present) {
      map['provider_label'] = Variable<String>(providerLabel.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (feeCollection.present) {
      map['fee_collection'] = Variable<String>(feeCollection.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialServicesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('providerLabel: $providerLabel, ')
          ..write('direction: $direction, ')
          ..write('feeCollection: $feeCollection, ')
          ..write('currency: $currency, ')
          ..write('active: $active, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeeTiersTable extends FeeTiers
    with TableInfo<$FeeTiersTable, FeeTierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeeTiersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _serviceIdMeta = const VerificationMeta(
    'serviceId',
  );
  @override
  late final GeneratedColumn<String> serviceId = GeneratedColumn<String>(
    'service_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lowerCentavosMeta = const VerificationMeta(
    'lowerCentavos',
  );
  @override
  late final GeneratedColumn<int> lowerCentavos = GeneratedColumn<int>(
    'lower_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(lowerCentavos).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upperCentavosMeta = const VerificationMeta(
    'upperCentavos',
  );
  @override
  late final GeneratedColumn<int> upperCentavos = GeneratedColumn<int>(
    'upper_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feeModeMeta = const VerificationMeta(
    'feeMode',
  );
  @override
  late final GeneratedColumn<String> feeMode = GeneratedColumn<String>(
    'fee_mode',
    aliasedName,
    false,
    check: () => feeMode.isIn(const ['fixed', 'percent']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fixedCentavosMeta = const VerificationMeta(
    'fixedCentavos',
  );
  @override
  late final GeneratedColumn<int> fixedCentavos = GeneratedColumn<int>(
    'fixed_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(fixedCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentBpsMeta = const VerificationMeta(
    'percentBps',
  );
  @override
  late final GeneratedColumn<int> percentBps = GeneratedColumn<int>(
    'percent_bps',
    aliasedName,
    true,
    check: () => ComparableExpr(percentBps).isBetweenValues(0, 10000),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minFeeCentavosMeta = const VerificationMeta(
    'minFeeCentavos',
  );
  @override
  late final GeneratedColumn<int> minFeeCentavos = GeneratedColumn<int>(
    'min_fee_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(minFeeCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxFeeCentavosMeta = const VerificationMeta(
    'maxFeeCentavos',
  );
  @override
  late final GeneratedColumn<int> maxFeeCentavos = GeneratedColumn<int>(
    'max_fee_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(maxFeeCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    serviceId,
    lowerCentavos,
    upperCentavos,
    feeMode,
    fixedCentavos,
    percentBps,
    minFeeCentavos,
    maxFeeCentavos,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fee_tiers';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeeTierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('service_id')) {
      context.handle(
        _serviceIdMeta,
        serviceId.isAcceptableOrUnknown(data['service_id']!, _serviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serviceIdMeta);
    }
    if (data.containsKey('lower_centavos')) {
      context.handle(
        _lowerCentavosMeta,
        lowerCentavos.isAcceptableOrUnknown(
          data['lower_centavos']!,
          _lowerCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lowerCentavosMeta);
    }
    if (data.containsKey('upper_centavos')) {
      context.handle(
        _upperCentavosMeta,
        upperCentavos.isAcceptableOrUnknown(
          data['upper_centavos']!,
          _upperCentavosMeta,
        ),
      );
    }
    if (data.containsKey('fee_mode')) {
      context.handle(
        _feeModeMeta,
        feeMode.isAcceptableOrUnknown(data['fee_mode']!, _feeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_feeModeMeta);
    }
    if (data.containsKey('fixed_centavos')) {
      context.handle(
        _fixedCentavosMeta,
        fixedCentavos.isAcceptableOrUnknown(
          data['fixed_centavos']!,
          _fixedCentavosMeta,
        ),
      );
    }
    if (data.containsKey('percent_bps')) {
      context.handle(
        _percentBpsMeta,
        percentBps.isAcceptableOrUnknown(data['percent_bps']!, _percentBpsMeta),
      );
    }
    if (data.containsKey('min_fee_centavos')) {
      context.handle(
        _minFeeCentavosMeta,
        minFeeCentavos.isAcceptableOrUnknown(
          data['min_fee_centavos']!,
          _minFeeCentavosMeta,
        ),
      );
    }
    if (data.containsKey('max_fee_centavos')) {
      context.handle(
        _maxFeeCentavosMeta,
        maxFeeCentavos.isAcceptableOrUnknown(
          data['max_fee_centavos']!,
          _maxFeeCentavosMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeeTierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeeTierRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      serviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_id'],
      )!,
      lowerCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lower_centavos'],
      )!,
      upperCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upper_centavos'],
      ),
      feeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fee_mode'],
      )!,
      fixedCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_centavos'],
      ),
      percentBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_bps'],
      ),
      minFeeCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_fee_centavos'],
      ),
      maxFeeCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_fee_centavos'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $FeeTiersTable createAlias(String alias) {
    return $FeeTiersTable(attachedDatabase, alias);
  }
}

class FeeTierRow extends DataClass implements Insertable<FeeTierRow> {
  final String id;
  final String storeId;
  final String serviceId;
  final int lowerCentavos;
  final int? upperCentavos;

  /// `fixed` or `percent`.
  final String feeMode;
  final int? fixedCentavos;
  final int? percentBps;
  final int? minFeeCentavos;
  final int? maxFeeCentavos;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const FeeTierRow({
    required this.id,
    required this.storeId,
    required this.serviceId,
    required this.lowerCentavos,
    this.upperCentavos,
    required this.feeMode,
    this.fixedCentavos,
    this.percentBps,
    this.minFeeCentavos,
    this.maxFeeCentavos,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['service_id'] = Variable<String>(serviceId);
    map['lower_centavos'] = Variable<int>(lowerCentavos);
    if (!nullToAbsent || upperCentavos != null) {
      map['upper_centavos'] = Variable<int>(upperCentavos);
    }
    map['fee_mode'] = Variable<String>(feeMode);
    if (!nullToAbsent || fixedCentavos != null) {
      map['fixed_centavos'] = Variable<int>(fixedCentavos);
    }
    if (!nullToAbsent || percentBps != null) {
      map['percent_bps'] = Variable<int>(percentBps);
    }
    if (!nullToAbsent || minFeeCentavos != null) {
      map['min_fee_centavos'] = Variable<int>(minFeeCentavos);
    }
    if (!nullToAbsent || maxFeeCentavos != null) {
      map['max_fee_centavos'] = Variable<int>(maxFeeCentavos);
    }
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  FeeTiersCompanion toCompanion(bool nullToAbsent) {
    return FeeTiersCompanion(
      id: Value(id),
      storeId: Value(storeId),
      serviceId: Value(serviceId),
      lowerCentavos: Value(lowerCentavos),
      upperCentavos: upperCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(upperCentavos),
      feeMode: Value(feeMode),
      fixedCentavos: fixedCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedCentavos),
      percentBps: percentBps == null && nullToAbsent
          ? const Value.absent()
          : Value(percentBps),
      minFeeCentavos: minFeeCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(minFeeCentavos),
      maxFeeCentavos: maxFeeCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(maxFeeCentavos),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory FeeTierRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeeTierRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      serviceId: serializer.fromJson<String>(json['serviceId']),
      lowerCentavos: serializer.fromJson<int>(json['lowerCentavos']),
      upperCentavos: serializer.fromJson<int?>(json['upperCentavos']),
      feeMode: serializer.fromJson<String>(json['feeMode']),
      fixedCentavos: serializer.fromJson<int?>(json['fixedCentavos']),
      percentBps: serializer.fromJson<int?>(json['percentBps']),
      minFeeCentavos: serializer.fromJson<int?>(json['minFeeCentavos']),
      maxFeeCentavos: serializer.fromJson<int?>(json['maxFeeCentavos']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'serviceId': serializer.toJson<String>(serviceId),
      'lowerCentavos': serializer.toJson<int>(lowerCentavos),
      'upperCentavos': serializer.toJson<int?>(upperCentavos),
      'feeMode': serializer.toJson<String>(feeMode),
      'fixedCentavos': serializer.toJson<int?>(fixedCentavos),
      'percentBps': serializer.toJson<int?>(percentBps),
      'minFeeCentavos': serializer.toJson<int?>(minFeeCentavos),
      'maxFeeCentavos': serializer.toJson<int?>(maxFeeCentavos),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  FeeTierRow copyWith({
    String? id,
    String? storeId,
    String? serviceId,
    int? lowerCentavos,
    Value<int?> upperCentavos = const Value.absent(),
    String? feeMode,
    Value<int?> fixedCentavos = const Value.absent(),
    Value<int?> percentBps = const Value.absent(),
    Value<int?> minFeeCentavos = const Value.absent(),
    Value<int?> maxFeeCentavos = const Value.absent(),
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => FeeTierRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    serviceId: serviceId ?? this.serviceId,
    lowerCentavos: lowerCentavos ?? this.lowerCentavos,
    upperCentavos: upperCentavos.present
        ? upperCentavos.value
        : this.upperCentavos,
    feeMode: feeMode ?? this.feeMode,
    fixedCentavos: fixedCentavos.present
        ? fixedCentavos.value
        : this.fixedCentavos,
    percentBps: percentBps.present ? percentBps.value : this.percentBps,
    minFeeCentavos: minFeeCentavos.present
        ? minFeeCentavos.value
        : this.minFeeCentavos,
    maxFeeCentavos: maxFeeCentavos.present
        ? maxFeeCentavos.value
        : this.maxFeeCentavos,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  FeeTierRow copyWithCompanion(FeeTiersCompanion data) {
    return FeeTierRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      serviceId: data.serviceId.present ? data.serviceId.value : this.serviceId,
      lowerCentavos: data.lowerCentavos.present
          ? data.lowerCentavos.value
          : this.lowerCentavos,
      upperCentavos: data.upperCentavos.present
          ? data.upperCentavos.value
          : this.upperCentavos,
      feeMode: data.feeMode.present ? data.feeMode.value : this.feeMode,
      fixedCentavos: data.fixedCentavos.present
          ? data.fixedCentavos.value
          : this.fixedCentavos,
      percentBps: data.percentBps.present
          ? data.percentBps.value
          : this.percentBps,
      minFeeCentavos: data.minFeeCentavos.present
          ? data.minFeeCentavos.value
          : this.minFeeCentavos,
      maxFeeCentavos: data.maxFeeCentavos.present
          ? data.maxFeeCentavos.value
          : this.maxFeeCentavos,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeeTierRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('serviceId: $serviceId, ')
          ..write('lowerCentavos: $lowerCentavos, ')
          ..write('upperCentavos: $upperCentavos, ')
          ..write('feeMode: $feeMode, ')
          ..write('fixedCentavos: $fixedCentavos, ')
          ..write('percentBps: $percentBps, ')
          ..write('minFeeCentavos: $minFeeCentavos, ')
          ..write('maxFeeCentavos: $maxFeeCentavos, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    serviceId,
    lowerCentavos,
    upperCentavos,
    feeMode,
    fixedCentavos,
    percentBps,
    minFeeCentavos,
    maxFeeCentavos,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeeTierRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.serviceId == this.serviceId &&
          other.lowerCentavos == this.lowerCentavos &&
          other.upperCentavos == this.upperCentavos &&
          other.feeMode == this.feeMode &&
          other.fixedCentavos == this.fixedCentavos &&
          other.percentBps == this.percentBps &&
          other.minFeeCentavos == this.minFeeCentavos &&
          other.maxFeeCentavos == this.maxFeeCentavos &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class FeeTiersCompanion extends UpdateCompanion<FeeTierRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> serviceId;
  final Value<int> lowerCentavos;
  final Value<int?> upperCentavos;
  final Value<String> feeMode;
  final Value<int?> fixedCentavos;
  final Value<int?> percentBps;
  final Value<int?> minFeeCentavos;
  final Value<int?> maxFeeCentavos;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const FeeTiersCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.lowerCentavos = const Value.absent(),
    this.upperCentavos = const Value.absent(),
    this.feeMode = const Value.absent(),
    this.fixedCentavos = const Value.absent(),
    this.percentBps = const Value.absent(),
    this.minFeeCentavos = const Value.absent(),
    this.maxFeeCentavos = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeeTiersCompanion.insert({
    required String id,
    required String storeId,
    required String serviceId,
    required int lowerCentavos,
    this.upperCentavos = const Value.absent(),
    required String feeMode,
    this.fixedCentavos = const Value.absent(),
    this.percentBps = const Value.absent(),
    this.minFeeCentavos = const Value.absent(),
    this.maxFeeCentavos = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       serviceId = Value(serviceId),
       lowerCentavos = Value(lowerCentavos),
       feeMode = Value(feeMode),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<FeeTierRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? serviceId,
    Expression<int>? lowerCentavos,
    Expression<int>? upperCentavos,
    Expression<String>? feeMode,
    Expression<int>? fixedCentavos,
    Expression<int>? percentBps,
    Expression<int>? minFeeCentavos,
    Expression<int>? maxFeeCentavos,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (serviceId != null) 'service_id': serviceId,
      if (lowerCentavos != null) 'lower_centavos': lowerCentavos,
      if (upperCentavos != null) 'upper_centavos': upperCentavos,
      if (feeMode != null) 'fee_mode': feeMode,
      if (fixedCentavos != null) 'fixed_centavos': fixedCentavos,
      if (percentBps != null) 'percent_bps': percentBps,
      if (minFeeCentavos != null) 'min_fee_centavos': minFeeCentavos,
      if (maxFeeCentavos != null) 'max_fee_centavos': maxFeeCentavos,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeeTiersCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? serviceId,
    Value<int>? lowerCentavos,
    Value<int?>? upperCentavos,
    Value<String>? feeMode,
    Value<int?>? fixedCentavos,
    Value<int?>? percentBps,
    Value<int?>? minFeeCentavos,
    Value<int?>? maxFeeCentavos,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return FeeTiersCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      serviceId: serviceId ?? this.serviceId,
      lowerCentavos: lowerCentavos ?? this.lowerCentavos,
      upperCentavos: upperCentavos ?? this.upperCentavos,
      feeMode: feeMode ?? this.feeMode,
      fixedCentavos: fixedCentavos ?? this.fixedCentavos,
      percentBps: percentBps ?? this.percentBps,
      minFeeCentavos: minFeeCentavos ?? this.minFeeCentavos,
      maxFeeCentavos: maxFeeCentavos ?? this.maxFeeCentavos,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (serviceId.present) {
      map['service_id'] = Variable<String>(serviceId.value);
    }
    if (lowerCentavos.present) {
      map['lower_centavos'] = Variable<int>(lowerCentavos.value);
    }
    if (upperCentavos.present) {
      map['upper_centavos'] = Variable<int>(upperCentavos.value);
    }
    if (feeMode.present) {
      map['fee_mode'] = Variable<String>(feeMode.value);
    }
    if (fixedCentavos.present) {
      map['fixed_centavos'] = Variable<int>(fixedCentavos.value);
    }
    if (percentBps.present) {
      map['percent_bps'] = Variable<int>(percentBps.value);
    }
    if (minFeeCentavos.present) {
      map['min_fee_centavos'] = Variable<int>(minFeeCentavos.value);
    }
    if (maxFeeCentavos.present) {
      map['max_fee_centavos'] = Variable<int>(maxFeeCentavos.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeeTiersCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('serviceId: $serviceId, ')
          ..write('lowerCentavos: $lowerCentavos, ')
          ..write('upperCentavos: $upperCentavos, ')
          ..write('feeMode: $feeMode, ')
          ..write('fixedCentavos: $fixedCentavos, ')
          ..write('percentBps: $percentBps, ')
          ..write('minFeeCentavos: $minFeeCentavos, ')
          ..write('maxFeeCentavos: $maxFeeCentavos, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryItemsTable extends InventoryItems
    with TableInfo<$InventoryItemsTable, InventoryItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _itemKindMeta = const VerificationMeta(
    'itemKind',
  );
  @override
  late final GeneratedColumn<String> itemKind = GeneratedColumn<String>(
    'item_kind',
    aliasedName,
    false,
    check: () =>
        itemKind.isIn(const ['product', 'finished', 'supply', 'container']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dimensionMeta = const VerificationMeta(
    'dimension',
  );
  @override
  late final GeneratedColumn<String> dimension = GeneratedColumn<String>(
    'dimension',
    aliasedName,
    false,
    check: () => dimension.isIn(const ['count', 'mass', 'volume']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reorderThresholdMeta = const VerificationMeta(
    'reorderThreshold',
  );
  @override
  late final GeneratedColumn<int> reorderThreshold = GeneratedColumn<int>(
    'reorder_threshold',
    aliasedName,
    false,
    check: () => ComparableExpr(reorderThreshold).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _initializedAtUtcMeta = const VerificationMeta(
    'initializedAtUtc',
  );
  @override
  late final GeneratedColumn<int> initializedAtUtc = GeneratedColumn<int>(
    'initialized_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    itemKind,
    productId,
    label,
    dimension,
    reorderThreshold,
    active,
    initializedAtUtc,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('item_kind')) {
      context.handle(
        _itemKindMeta,
        itemKind.isAcceptableOrUnknown(data['item_kind']!, _itemKindMeta),
      );
    } else if (isInserting) {
      context.missing(_itemKindMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('dimension')) {
      context.handle(
        _dimensionMeta,
        dimension.isAcceptableOrUnknown(data['dimension']!, _dimensionMeta),
      );
    } else if (isInserting) {
      context.missing(_dimensionMeta);
    }
    if (data.containsKey('reorder_threshold')) {
      context.handle(
        _reorderThresholdMeta,
        reorderThreshold.isAcceptableOrUnknown(
          data['reorder_threshold']!,
          _reorderThresholdMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('initialized_at_utc')) {
      context.handle(
        _initializedAtUtcMeta,
        initializedAtUtc.isAcceptableOrUnknown(
          data['initialized_at_utc']!,
          _initializedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, storeId},
  ];
  @override
  InventoryItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      itemKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_kind'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      dimension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimension'],
      )!,
      reorderThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reorder_threshold'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      initializedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initialized_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $InventoryItemsTable createAlias(String alias) {
    return $InventoryItemsTable(attachedDatabase, alias);
  }
}

class InventoryItemRow extends DataClass
    implements Insertable<InventoryItemRow> {
  final String id;
  final String storeId;

  /// `product` (stock of a product as bought), `finished` (repacked or
  /// portioned stock of a product), `supply` or `container` (empties).
  final String itemKind;
  final String? productId;

  /// Required for supplies/containers; optional extra name for a product
  /// pool (e.g. "bulk" or "repacked 250 mL").
  final String? label;

  /// `count`, `mass` or `volume`.
  final String dimension;

  /// Low-stock threshold in base units; 0 disables the low alert.
  final int reorderThreshold;
  final bool active;

  /// Set by the opening document. NULL = not yet initialized (unknown
  /// stock), which is different from an initialized zero.
  final int? initializedAtUtc;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const InventoryItemRow({
    required this.id,
    required this.storeId,
    required this.itemKind,
    this.productId,
    this.label,
    required this.dimension,
    required this.reorderThreshold,
    required this.active,
    this.initializedAtUtc,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['item_kind'] = Variable<String>(itemKind);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['dimension'] = Variable<String>(dimension);
    map['reorder_threshold'] = Variable<int>(reorderThreshold);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || initializedAtUtc != null) {
      map['initialized_at_utc'] = Variable<int>(initializedAtUtc);
    }
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  InventoryItemsCompanion toCompanion(bool nullToAbsent) {
    return InventoryItemsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      itemKind: Value(itemKind),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      dimension: Value(dimension),
      reorderThreshold: Value(reorderThreshold),
      active: Value(active),
      initializedAtUtc: initializedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(initializedAtUtc),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory InventoryItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryItemRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      itemKind: serializer.fromJson<String>(json['itemKind']),
      productId: serializer.fromJson<String?>(json['productId']),
      label: serializer.fromJson<String?>(json['label']),
      dimension: serializer.fromJson<String>(json['dimension']),
      reorderThreshold: serializer.fromJson<int>(json['reorderThreshold']),
      active: serializer.fromJson<bool>(json['active']),
      initializedAtUtc: serializer.fromJson<int?>(json['initializedAtUtc']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'itemKind': serializer.toJson<String>(itemKind),
      'productId': serializer.toJson<String?>(productId),
      'label': serializer.toJson<String?>(label),
      'dimension': serializer.toJson<String>(dimension),
      'reorderThreshold': serializer.toJson<int>(reorderThreshold),
      'active': serializer.toJson<bool>(active),
      'initializedAtUtc': serializer.toJson<int?>(initializedAtUtc),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  InventoryItemRow copyWith({
    String? id,
    String? storeId,
    String? itemKind,
    Value<String?> productId = const Value.absent(),
    Value<String?> label = const Value.absent(),
    String? dimension,
    int? reorderThreshold,
    bool? active,
    Value<int?> initializedAtUtc = const Value.absent(),
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => InventoryItemRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    itemKind: itemKind ?? this.itemKind,
    productId: productId.present ? productId.value : this.productId,
    label: label.present ? label.value : this.label,
    dimension: dimension ?? this.dimension,
    reorderThreshold: reorderThreshold ?? this.reorderThreshold,
    active: active ?? this.active,
    initializedAtUtc: initializedAtUtc.present
        ? initializedAtUtc.value
        : this.initializedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  InventoryItemRow copyWithCompanion(InventoryItemsCompanion data) {
    return InventoryItemRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      itemKind: data.itemKind.present ? data.itemKind.value : this.itemKind,
      productId: data.productId.present ? data.productId.value : this.productId,
      label: data.label.present ? data.label.value : this.label,
      dimension: data.dimension.present ? data.dimension.value : this.dimension,
      reorderThreshold: data.reorderThreshold.present
          ? data.reorderThreshold.value
          : this.reorderThreshold,
      active: data.active.present ? data.active.value : this.active,
      initializedAtUtc: data.initializedAtUtc.present
          ? data.initializedAtUtc.value
          : this.initializedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItemRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('itemKind: $itemKind, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('dimension: $dimension, ')
          ..write('reorderThreshold: $reorderThreshold, ')
          ..write('active: $active, ')
          ..write('initializedAtUtc: $initializedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    itemKind,
    productId,
    label,
    dimension,
    reorderThreshold,
    active,
    initializedAtUtc,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryItemRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.itemKind == this.itemKind &&
          other.productId == this.productId &&
          other.label == this.label &&
          other.dimension == this.dimension &&
          other.reorderThreshold == this.reorderThreshold &&
          other.active == this.active &&
          other.initializedAtUtc == this.initializedAtUtc &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class InventoryItemsCompanion extends UpdateCompanion<InventoryItemRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> itemKind;
  final Value<String?> productId;
  final Value<String?> label;
  final Value<String> dimension;
  final Value<int> reorderThreshold;
  final Value<bool> active;
  final Value<int?> initializedAtUtc;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const InventoryItemsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.itemKind = const Value.absent(),
    this.productId = const Value.absent(),
    this.label = const Value.absent(),
    this.dimension = const Value.absent(),
    this.reorderThreshold = const Value.absent(),
    this.active = const Value.absent(),
    this.initializedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryItemsCompanion.insert({
    required String id,
    required String storeId,
    required String itemKind,
    this.productId = const Value.absent(),
    this.label = const Value.absent(),
    required String dimension,
    this.reorderThreshold = const Value.absent(),
    this.active = const Value.absent(),
    this.initializedAtUtc = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       itemKind = Value(itemKind),
       dimension = Value(dimension),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<InventoryItemRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? itemKind,
    Expression<String>? productId,
    Expression<String>? label,
    Expression<String>? dimension,
    Expression<int>? reorderThreshold,
    Expression<bool>? active,
    Expression<int>? initializedAtUtc,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (itemKind != null) 'item_kind': itemKind,
      if (productId != null) 'product_id': productId,
      if (label != null) 'label': label,
      if (dimension != null) 'dimension': dimension,
      if (reorderThreshold != null) 'reorder_threshold': reorderThreshold,
      if (active != null) 'active': active,
      if (initializedAtUtc != null) 'initialized_at_utc': initializedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? itemKind,
    Value<String?>? productId,
    Value<String?>? label,
    Value<String>? dimension,
    Value<int>? reorderThreshold,
    Value<bool>? active,
    Value<int?>? initializedAtUtc,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return InventoryItemsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      itemKind: itemKind ?? this.itemKind,
      productId: productId ?? this.productId,
      label: label ?? this.label,
      dimension: dimension ?? this.dimension,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
      active: active ?? this.active,
      initializedAtUtc: initializedAtUtc ?? this.initializedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (itemKind.present) {
      map['item_kind'] = Variable<String>(itemKind.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (dimension.present) {
      map['dimension'] = Variable<String>(dimension.value);
    }
    if (reorderThreshold.present) {
      map['reorder_threshold'] = Variable<int>(reorderThreshold.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (initializedAtUtc.present) {
      map['initialized_at_utc'] = Variable<int>(initializedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('itemKind: $itemKind, ')
          ..write('productId: $productId, ')
          ..write('label: $label, ')
          ..write('dimension: $dimension, ')
          ..write('reorderThreshold: $reorderThreshold, ')
          ..write('active: $active, ')
          ..write('initializedAtUtc: $initializedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryVariantMapsTable extends InventoryVariantMaps
    with TableInfo<$InventoryVariantMapsTable, InventoryVariantMapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryVariantMapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityPerUnitMeta = const VerificationMeta(
    'quantityPerUnit',
  );
  @override
  late final GeneratedColumn<int> quantityPerUnit = GeneratedColumn<int>(
    'quantity_per_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(quantityPerUnit).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    variantId,
    itemId,
    quantityPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_variant_maps';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryVariantMapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('quantity_per_unit')) {
      context.handle(
        _quantityPerUnitMeta,
        quantityPerUnit.isAcceptableOrUnknown(
          data['quantity_per_unit']!,
          _quantityPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityPerUnitMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryVariantMapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryVariantMapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      quantityPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_per_unit'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $InventoryVariantMapsTable createAlias(String alias) {
    return $InventoryVariantMapsTable(attachedDatabase, alias);
  }
}

class InventoryVariantMapRow extends DataClass
    implements Insertable<InventoryVariantMapRow> {
  final String id;
  final String storeId;
  final String variantId;
  final String itemId;
  final int quantityPerUnit;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const InventoryVariantMapRow({
    required this.id,
    required this.storeId,
    required this.variantId,
    required this.itemId,
    required this.quantityPerUnit,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['variant_id'] = Variable<String>(variantId);
    map['item_id'] = Variable<String>(itemId);
    map['quantity_per_unit'] = Variable<int>(quantityPerUnit);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  InventoryVariantMapsCompanion toCompanion(bool nullToAbsent) {
    return InventoryVariantMapsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      variantId: Value(variantId),
      itemId: Value(itemId),
      quantityPerUnit: Value(quantityPerUnit),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory InventoryVariantMapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryVariantMapRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      quantityPerUnit: serializer.fromJson<int>(json['quantityPerUnit']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'variantId': serializer.toJson<String>(variantId),
      'itemId': serializer.toJson<String>(itemId),
      'quantityPerUnit': serializer.toJson<int>(quantityPerUnit),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  InventoryVariantMapRow copyWith({
    String? id,
    String? storeId,
    String? variantId,
    String? itemId,
    int? quantityPerUnit,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => InventoryVariantMapRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    variantId: variantId ?? this.variantId,
    itemId: itemId ?? this.itemId,
    quantityPerUnit: quantityPerUnit ?? this.quantityPerUnit,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  InventoryVariantMapRow copyWithCompanion(InventoryVariantMapsCompanion data) {
    return InventoryVariantMapRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      quantityPerUnit: data.quantityPerUnit.present
          ? data.quantityPerUnit.value
          : this.quantityPerUnit,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryVariantMapRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('itemId: $itemId, ')
          ..write('quantityPerUnit: $quantityPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    variantId,
    itemId,
    quantityPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryVariantMapRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.variantId == this.variantId &&
          other.itemId == this.itemId &&
          other.quantityPerUnit == this.quantityPerUnit &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class InventoryVariantMapsCompanion
    extends UpdateCompanion<InventoryVariantMapRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> variantId;
  final Value<String> itemId;
  final Value<int> quantityPerUnit;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const InventoryVariantMapsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.quantityPerUnit = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryVariantMapsCompanion.insert({
    required String id,
    required String storeId,
    required String variantId,
    required String itemId,
    required int quantityPerUnit,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       variantId = Value(variantId),
       itemId = Value(itemId),
       quantityPerUnit = Value(quantityPerUnit),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<InventoryVariantMapRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? variantId,
    Expression<String>? itemId,
    Expression<int>? quantityPerUnit,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (variantId != null) 'variant_id': variantId,
      if (itemId != null) 'item_id': itemId,
      if (quantityPerUnit != null) 'quantity_per_unit': quantityPerUnit,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryVariantMapsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? variantId,
    Value<String>? itemId,
    Value<int>? quantityPerUnit,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return InventoryVariantMapsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      variantId: variantId ?? this.variantId,
      itemId: itemId ?? this.itemId,
      quantityPerUnit: quantityPerUnit ?? this.quantityPerUnit,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (quantityPerUnit.present) {
      map['quantity_per_unit'] = Variable<int>(quantityPerUnit.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryVariantMapsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('itemId: $itemId, ')
          ..write('quantityPerUnit: $quantityPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryBalancesTable extends InventoryBalances
    with TableInfo<$InventoryBalancesTable, InventoryBalanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(quantity).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unknownCostQuantityMeta =
      const VerificationMeta('unknownCostQuantity');
  @override
  late final GeneratedColumn<int> unknownCostQuantity = GeneratedColumn<int>(
    'unknown_cost_quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(unknownCostQuantity).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueCentavosMeta = const VerificationMeta(
    'valueCentavos',
  );
  @override
  late final GeneratedColumn<int> valueCentavos = GeneratedColumn<int>(
    'value_centavos',
    aliasedName,
    false,
    check: () => ComparableExpr(valueCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    storeId,
    quantity,
    unknownCostQuantity,
    valueCentavos,
    lastSequence,
    updatedAtUtc,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryBalanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unknown_cost_quantity')) {
      context.handle(
        _unknownCostQuantityMeta,
        unknownCostQuantity.isAcceptableOrUnknown(
          data['unknown_cost_quantity']!,
          _unknownCostQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unknownCostQuantityMeta);
    }
    if (data.containsKey('value_centavos')) {
      context.handle(
        _valueCentavosMeta,
        valueCentavos.isAcceptableOrUnknown(
          data['value_centavos']!,
          _valueCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_valueCentavosMeta);
    }
    if (data.containsKey('last_sequence')) {
      context.handle(
        _lastSequenceMeta,
        lastSequence.isAcceptableOrUnknown(
          data['last_sequence']!,
          _lastSequenceMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  InventoryBalanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryBalanceRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      unknownCostQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unknown_cost_quantity'],
      )!,
      valueCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_centavos'],
      )!,
      lastSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sequence'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $InventoryBalancesTable createAlias(String alias) {
    return $InventoryBalancesTable(attachedDatabase, alias);
  }
}

class InventoryBalanceRow extends DataClass
    implements Insertable<InventoryBalanceRow> {
  final String itemId;
  final String storeId;
  final int quantity;
  final int unknownCostQuantity;
  final int valueCentavos;

  /// Sequence of the last movement applied.
  final int lastSequence;
  final int updatedAtUtc;
  final int version;
  const InventoryBalanceRow({
    required this.itemId,
    required this.storeId,
    required this.quantity,
    required this.unknownCostQuantity,
    required this.valueCentavos,
    required this.lastSequence,
    required this.updatedAtUtc,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['store_id'] = Variable<String>(storeId);
    map['quantity'] = Variable<int>(quantity);
    map['unknown_cost_quantity'] = Variable<int>(unknownCostQuantity);
    map['value_centavos'] = Variable<int>(valueCentavos);
    map['last_sequence'] = Variable<int>(lastSequence);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    return map;
  }

  InventoryBalancesCompanion toCompanion(bool nullToAbsent) {
    return InventoryBalancesCompanion(
      itemId: Value(itemId),
      storeId: Value(storeId),
      quantity: Value(quantity),
      unknownCostQuantity: Value(unknownCostQuantity),
      valueCentavos: Value(valueCentavos),
      lastSequence: Value(lastSequence),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
    );
  }

  factory InventoryBalanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryBalanceRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      storeId: serializer.fromJson<String>(json['storeId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unknownCostQuantity: serializer.fromJson<int>(
        json['unknownCostQuantity'],
      ),
      valueCentavos: serializer.fromJson<int>(json['valueCentavos']),
      lastSequence: serializer.fromJson<int>(json['lastSequence']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'storeId': serializer.toJson<String>(storeId),
      'quantity': serializer.toJson<int>(quantity),
      'unknownCostQuantity': serializer.toJson<int>(unknownCostQuantity),
      'valueCentavos': serializer.toJson<int>(valueCentavos),
      'lastSequence': serializer.toJson<int>(lastSequence),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
    };
  }

  InventoryBalanceRow copyWith({
    String? itemId,
    String? storeId,
    int? quantity,
    int? unknownCostQuantity,
    int? valueCentavos,
    int? lastSequence,
    int? updatedAtUtc,
    int? version,
  }) => InventoryBalanceRow(
    itemId: itemId ?? this.itemId,
    storeId: storeId ?? this.storeId,
    quantity: quantity ?? this.quantity,
    unknownCostQuantity: unknownCostQuantity ?? this.unknownCostQuantity,
    valueCentavos: valueCentavos ?? this.valueCentavos,
    lastSequence: lastSequence ?? this.lastSequence,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
  );
  InventoryBalanceRow copyWithCompanion(InventoryBalancesCompanion data) {
    return InventoryBalanceRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unknownCostQuantity: data.unknownCostQuantity.present
          ? data.unknownCostQuantity.value
          : this.unknownCostQuantity,
      valueCentavos: data.valueCentavos.present
          ? data.valueCentavos.value
          : this.valueCentavos,
      lastSequence: data.lastSequence.present
          ? data.lastSequence.value
          : this.lastSequence,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryBalanceRow(')
          ..write('itemId: $itemId, ')
          ..write('storeId: $storeId, ')
          ..write('quantity: $quantity, ')
          ..write('unknownCostQuantity: $unknownCostQuantity, ')
          ..write('valueCentavos: $valueCentavos, ')
          ..write('lastSequence: $lastSequence, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemId,
    storeId,
    quantity,
    unknownCostQuantity,
    valueCentavos,
    lastSequence,
    updatedAtUtc,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryBalanceRow &&
          other.itemId == this.itemId &&
          other.storeId == this.storeId &&
          other.quantity == this.quantity &&
          other.unknownCostQuantity == this.unknownCostQuantity &&
          other.valueCentavos == this.valueCentavos &&
          other.lastSequence == this.lastSequence &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version);
}

class InventoryBalancesCompanion extends UpdateCompanion<InventoryBalanceRow> {
  final Value<String> itemId;
  final Value<String> storeId;
  final Value<int> quantity;
  final Value<int> unknownCostQuantity;
  final Value<int> valueCentavos;
  final Value<int> lastSequence;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int> rowid;
  const InventoryBalancesCompanion({
    this.itemId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unknownCostQuantity = const Value.absent(),
    this.valueCentavos = const Value.absent(),
    this.lastSequence = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryBalancesCompanion.insert({
    required String itemId,
    required String storeId,
    required int quantity,
    required int unknownCostQuantity,
    required int valueCentavos,
    this.lastSequence = const Value.absent(),
    required int updatedAtUtc,
    required int version,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       storeId = Value(storeId),
       quantity = Value(quantity),
       unknownCostQuantity = Value(unknownCostQuantity),
       valueCentavos = Value(valueCentavos),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<InventoryBalanceRow> custom({
    Expression<String>? itemId,
    Expression<String>? storeId,
    Expression<int>? quantity,
    Expression<int>? unknownCostQuantity,
    Expression<int>? valueCentavos,
    Expression<int>? lastSequence,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (storeId != null) 'store_id': storeId,
      if (quantity != null) 'quantity': quantity,
      if (unknownCostQuantity != null)
        'unknown_cost_quantity': unknownCostQuantity,
      if (valueCentavos != null) 'value_centavos': valueCentavos,
      if (lastSequence != null) 'last_sequence': lastSequence,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryBalancesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? storeId,
    Value<int>? quantity,
    Value<int>? unknownCostQuantity,
    Value<int>? valueCentavos,
    Value<int>? lastSequence,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return InventoryBalancesCompanion(
      itemId: itemId ?? this.itemId,
      storeId: storeId ?? this.storeId,
      quantity: quantity ?? this.quantity,
      unknownCostQuantity: unknownCostQuantity ?? this.unknownCostQuantity,
      valueCentavos: valueCentavos ?? this.valueCentavos,
      lastSequence: lastSequence ?? this.lastSequence,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unknownCostQuantity.present) {
      map['unknown_cost_quantity'] = Variable<int>(unknownCostQuantity.value);
    }
    if (valueCentavos.present) {
      map['value_centavos'] = Variable<int>(valueCentavos.value);
    }
    if (lastSequence.present) {
      map['last_sequence'] = Variable<int>(lastSequence.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryBalancesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('storeId: $storeId, ')
          ..write('quantity: $quantity, ')
          ..write('unknownCostQuantity: $unknownCostQuantity, ')
          ..write('valueCentavos: $valueCentavos, ')
          ..write('lastSequence: $lastSequence, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryDocumentsTable extends InventoryDocuments
    with TableInfo<$InventoryDocumentsTable, InventoryDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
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
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  @override
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _docTypeMeta = const VerificationMeta(
    'docType',
  );
  @override
  late final GeneratedColumn<String> docType = GeneratedColumn<String>(
    'doc_type',
    aliasedName,
    false,
    check: () => docType.isIn(const [
      'opening',
      'receipt',
      'adjustment',
      'count',
      'repack',
      'container_exchange',
      'cost_correction',
      'reversal',
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _businessDateMeta = const VerificationMeta(
    'businessDate',
  );
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
    'business_date',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasteQuantityMeta = const VerificationMeta(
    'wasteQuantity',
  );
  @override
  late final GeneratedColumn<int> wasteQuantity = GeneratedColumn<int>(
    'waste_quantity',
    aliasedName,
    true,
    check: () => ComparableExpr(wasteQuantity).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasteValueCentavosMeta =
      const VerificationMeta('wasteValueCentavos');
  @override
  late final GeneratedColumn<int> wasteValueCentavos = GeneratedColumn<int>(
    'waste_value_centavos',
    aliasedName,
    true,
    check: () => ComparableExpr(wasteValueCentavos).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesDocumentIdMeta =
      const VerificationMeta('reversesDocumentId');
  @override
  late final GeneratedColumn<String> reversesDocumentId =
      GeneratedColumn<String>(
        'reverses_document_id',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<int> postedAtUtc = GeneratedColumn<int>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    deviceId,
    operationId,
    payloadHash,
    docType,
    reason,
    reference,
    notes,
    businessDate,
    wasteQuantity,
    wasteValueCentavos,
    reversesDocumentId,
    sequence,
    postedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryDocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('doc_type')) {
      context.handle(
        _docTypeMeta,
        docType.isAcceptableOrUnknown(data['doc_type']!, _docTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_docTypeMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('business_date')) {
      context.handle(
        _businessDateMeta,
        businessDate.isAcceptableOrUnknown(
          data['business_date']!,
          _businessDateMeta,
        ),
      );
    }
    if (data.containsKey('waste_quantity')) {
      context.handle(
        _wasteQuantityMeta,
        wasteQuantity.isAcceptableOrUnknown(
          data['waste_quantity']!,
          _wasteQuantityMeta,
        ),
      );
    }
    if (data.containsKey('waste_value_centavos')) {
      context.handle(
        _wasteValueCentavosMeta,
        wasteValueCentavos.isAcceptableOrUnknown(
          data['waste_value_centavos']!,
          _wasteValueCentavosMeta,
        ),
      );
    }
    if (data.containsKey('reverses_document_id')) {
      context.handle(
        _reversesDocumentIdMeta,
        reversesDocumentId.isAcceptableOrUnknown(
          data['reverses_document_id']!,
          _reversesDocumentIdMeta,
        ),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, storeId},
  ];
  @override
  InventoryDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryDocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      docType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_type'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      businessDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_date'],
      ),
      wasteQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waste_quantity'],
      ),
      wasteValueCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waste_value_centavos'],
      ),
      reversesDocumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_document_id'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posted_at_utc'],
      )!,
    );
  }

  @override
  $InventoryDocumentsTable createAlias(String alias) {
    return $InventoryDocumentsTable(attachedDatabase, alias);
  }
}

class InventoryDocumentRow extends DataClass
    implements Insertable<InventoryDocumentRow> {
  final String id;
  final String storeId;
  final String deviceId;

  /// Idempotency key chosen by the caller (one per intended posting).
  final String operationId;

  /// SHA-256 of the canonical command; a retry with the same operation id
  /// must carry the same payload.
  final String payloadHash;
  final String docType;

  /// Adjustment reason: count, damage, expiry, loss, supplier_return,
  /// found, other.
  final String? reason;
  final String? reference;
  final String? notes;

  /// Optional local business date, `YYYY-MM-DD`.
  final String? businessDate;

  /// Repack: base units of source written off as waste, and the carrying
  /// value removed with it (kept for the Day 7 expense report).
  final int? wasteQuantity;
  final int? wasteValueCentavos;
  final String? reversesDocumentId;
  final int sequence;
  final int postedAtUtc;
  const InventoryDocumentRow({
    required this.id,
    required this.storeId,
    required this.deviceId,
    required this.operationId,
    required this.payloadHash,
    required this.docType,
    this.reason,
    this.reference,
    this.notes,
    this.businessDate,
    this.wasteQuantity,
    this.wasteValueCentavos,
    this.reversesDocumentId,
    required this.sequence,
    required this.postedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['device_id'] = Variable<String>(deviceId);
    map['operation_id'] = Variable<String>(operationId);
    map['payload_hash'] = Variable<String>(payloadHash);
    map['doc_type'] = Variable<String>(docType);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || businessDate != null) {
      map['business_date'] = Variable<String>(businessDate);
    }
    if (!nullToAbsent || wasteQuantity != null) {
      map['waste_quantity'] = Variable<int>(wasteQuantity);
    }
    if (!nullToAbsent || wasteValueCentavos != null) {
      map['waste_value_centavos'] = Variable<int>(wasteValueCentavos);
    }
    if (!nullToAbsent || reversesDocumentId != null) {
      map['reverses_document_id'] = Variable<String>(reversesDocumentId);
    }
    map['sequence'] = Variable<int>(sequence);
    map['posted_at_utc'] = Variable<int>(postedAtUtc);
    return map;
  }

  InventoryDocumentsCompanion toCompanion(bool nullToAbsent) {
    return InventoryDocumentsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      deviceId: Value(deviceId),
      operationId: Value(operationId),
      payloadHash: Value(payloadHash),
      docType: Value(docType),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      businessDate: businessDate == null && nullToAbsent
          ? const Value.absent()
          : Value(businessDate),
      wasteQuantity: wasteQuantity == null && nullToAbsent
          ? const Value.absent()
          : Value(wasteQuantity),
      wasteValueCentavos: wasteValueCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(wasteValueCentavos),
      reversesDocumentId: reversesDocumentId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesDocumentId),
      sequence: Value(sequence),
      postedAtUtc: Value(postedAtUtc),
    );
  }

  factory InventoryDocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryDocumentRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      operationId: serializer.fromJson<String>(json['operationId']),
      payloadHash: serializer.fromJson<String>(json['payloadHash']),
      docType: serializer.fromJson<String>(json['docType']),
      reason: serializer.fromJson<String?>(json['reason']),
      reference: serializer.fromJson<String?>(json['reference']),
      notes: serializer.fromJson<String?>(json['notes']),
      businessDate: serializer.fromJson<String?>(json['businessDate']),
      wasteQuantity: serializer.fromJson<int?>(json['wasteQuantity']),
      wasteValueCentavos: serializer.fromJson<int?>(json['wasteValueCentavos']),
      reversesDocumentId: serializer.fromJson<String?>(
        json['reversesDocumentId'],
      ),
      sequence: serializer.fromJson<int>(json['sequence']),
      postedAtUtc: serializer.fromJson<int>(json['postedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'deviceId': serializer.toJson<String>(deviceId),
      'operationId': serializer.toJson<String>(operationId),
      'payloadHash': serializer.toJson<String>(payloadHash),
      'docType': serializer.toJson<String>(docType),
      'reason': serializer.toJson<String?>(reason),
      'reference': serializer.toJson<String?>(reference),
      'notes': serializer.toJson<String?>(notes),
      'businessDate': serializer.toJson<String?>(businessDate),
      'wasteQuantity': serializer.toJson<int?>(wasteQuantity),
      'wasteValueCentavos': serializer.toJson<int?>(wasteValueCentavos),
      'reversesDocumentId': serializer.toJson<String?>(reversesDocumentId),
      'sequence': serializer.toJson<int>(sequence),
      'postedAtUtc': serializer.toJson<int>(postedAtUtc),
    };
  }

  InventoryDocumentRow copyWith({
    String? id,
    String? storeId,
    String? deviceId,
    String? operationId,
    String? payloadHash,
    String? docType,
    Value<String?> reason = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> businessDate = const Value.absent(),
    Value<int?> wasteQuantity = const Value.absent(),
    Value<int?> wasteValueCentavos = const Value.absent(),
    Value<String?> reversesDocumentId = const Value.absent(),
    int? sequence,
    int? postedAtUtc,
  }) => InventoryDocumentRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    deviceId: deviceId ?? this.deviceId,
    operationId: operationId ?? this.operationId,
    payloadHash: payloadHash ?? this.payloadHash,
    docType: docType ?? this.docType,
    reason: reason.present ? reason.value : this.reason,
    reference: reference.present ? reference.value : this.reference,
    notes: notes.present ? notes.value : this.notes,
    businessDate: businessDate.present ? businessDate.value : this.businessDate,
    wasteQuantity: wasteQuantity.present
        ? wasteQuantity.value
        : this.wasteQuantity,
    wasteValueCentavos: wasteValueCentavos.present
        ? wasteValueCentavos.value
        : this.wasteValueCentavos,
    reversesDocumentId: reversesDocumentId.present
        ? reversesDocumentId.value
        : this.reversesDocumentId,
    sequence: sequence ?? this.sequence,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
  );
  InventoryDocumentRow copyWithCompanion(InventoryDocumentsCompanion data) {
    return InventoryDocumentRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      docType: data.docType.present ? data.docType.value : this.docType,
      reason: data.reason.present ? data.reason.value : this.reason,
      reference: data.reference.present ? data.reference.value : this.reference,
      notes: data.notes.present ? data.notes.value : this.notes,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      wasteQuantity: data.wasteQuantity.present
          ? data.wasteQuantity.value
          : this.wasteQuantity,
      wasteValueCentavos: data.wasteValueCentavos.present
          ? data.wasteValueCentavos.value
          : this.wasteValueCentavos,
      reversesDocumentId: data.reversesDocumentId.present
          ? data.reversesDocumentId.value
          : this.reversesDocumentId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryDocumentRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('deviceId: $deviceId, ')
          ..write('operationId: $operationId, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('docType: $docType, ')
          ..write('reason: $reason, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('businessDate: $businessDate, ')
          ..write('wasteQuantity: $wasteQuantity, ')
          ..write('wasteValueCentavos: $wasteValueCentavos, ')
          ..write('reversesDocumentId: $reversesDocumentId, ')
          ..write('sequence: $sequence, ')
          ..write('postedAtUtc: $postedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    deviceId,
    operationId,
    payloadHash,
    docType,
    reason,
    reference,
    notes,
    businessDate,
    wasteQuantity,
    wasteValueCentavos,
    reversesDocumentId,
    sequence,
    postedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryDocumentRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.deviceId == this.deviceId &&
          other.operationId == this.operationId &&
          other.payloadHash == this.payloadHash &&
          other.docType == this.docType &&
          other.reason == this.reason &&
          other.reference == this.reference &&
          other.notes == this.notes &&
          other.businessDate == this.businessDate &&
          other.wasteQuantity == this.wasteQuantity &&
          other.wasteValueCentavos == this.wasteValueCentavos &&
          other.reversesDocumentId == this.reversesDocumentId &&
          other.sequence == this.sequence &&
          other.postedAtUtc == this.postedAtUtc);
}

class InventoryDocumentsCompanion
    extends UpdateCompanion<InventoryDocumentRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> deviceId;
  final Value<String> operationId;
  final Value<String> payloadHash;
  final Value<String> docType;
  final Value<String?> reason;
  final Value<String?> reference;
  final Value<String?> notes;
  final Value<String?> businessDate;
  final Value<int?> wasteQuantity;
  final Value<int?> wasteValueCentavos;
  final Value<String?> reversesDocumentId;
  final Value<int> sequence;
  final Value<int> postedAtUtc;
  final Value<int> rowid;
  const InventoryDocumentsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.operationId = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.docType = const Value.absent(),
    this.reason = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.wasteQuantity = const Value.absent(),
    this.wasteValueCentavos = const Value.absent(),
    this.reversesDocumentId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryDocumentsCompanion.insert({
    required String id,
    required String storeId,
    required String deviceId,
    required String operationId,
    required String payloadHash,
    required String docType,
    this.reason = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.wasteQuantity = const Value.absent(),
    this.wasteValueCentavos = const Value.absent(),
    this.reversesDocumentId = const Value.absent(),
    required int sequence,
    required int postedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       deviceId = Value(deviceId),
       operationId = Value(operationId),
       payloadHash = Value(payloadHash),
       docType = Value(docType),
       sequence = Value(sequence),
       postedAtUtc = Value(postedAtUtc);
  static Insertable<InventoryDocumentRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? deviceId,
    Expression<String>? operationId,
    Expression<String>? payloadHash,
    Expression<String>? docType,
    Expression<String>? reason,
    Expression<String>? reference,
    Expression<String>? notes,
    Expression<String>? businessDate,
    Expression<int>? wasteQuantity,
    Expression<int>? wasteValueCentavos,
    Expression<String>? reversesDocumentId,
    Expression<int>? sequence,
    Expression<int>? postedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (deviceId != null) 'device_id': deviceId,
      if (operationId != null) 'operation_id': operationId,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (docType != null) 'doc_type': docType,
      if (reason != null) 'reason': reason,
      if (reference != null) 'reference': reference,
      if (notes != null) 'notes': notes,
      if (businessDate != null) 'business_date': businessDate,
      if (wasteQuantity != null) 'waste_quantity': wasteQuantity,
      if (wasteValueCentavos != null)
        'waste_value_centavos': wasteValueCentavos,
      if (reversesDocumentId != null)
        'reverses_document_id': reversesDocumentId,
      if (sequence != null) 'sequence': sequence,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryDocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? deviceId,
    Value<String>? operationId,
    Value<String>? payloadHash,
    Value<String>? docType,
    Value<String?>? reason,
    Value<String?>? reference,
    Value<String?>? notes,
    Value<String?>? businessDate,
    Value<int?>? wasteQuantity,
    Value<int?>? wasteValueCentavos,
    Value<String?>? reversesDocumentId,
    Value<int>? sequence,
    Value<int>? postedAtUtc,
    Value<int>? rowid,
  }) {
    return InventoryDocumentsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      deviceId: deviceId ?? this.deviceId,
      operationId: operationId ?? this.operationId,
      payloadHash: payloadHash ?? this.payloadHash,
      docType: docType ?? this.docType,
      reason: reason ?? this.reason,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      businessDate: businessDate ?? this.businessDate,
      wasteQuantity: wasteQuantity ?? this.wasteQuantity,
      wasteValueCentavos: wasteValueCentavos ?? this.wasteValueCentavos,
      reversesDocumentId: reversesDocumentId ?? this.reversesDocumentId,
      sequence: sequence ?? this.sequence,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (docType.present) {
      map['doc_type'] = Variable<String>(docType.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (wasteQuantity.present) {
      map['waste_quantity'] = Variable<int>(wasteQuantity.value);
    }
    if (wasteValueCentavos.present) {
      map['waste_value_centavos'] = Variable<int>(wasteValueCentavos.value);
    }
    if (reversesDocumentId.present) {
      map['reverses_document_id'] = Variable<String>(reversesDocumentId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<int>(postedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('deviceId: $deviceId, ')
          ..write('operationId: $operationId, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('docType: $docType, ')
          ..write('reason: $reason, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('businessDate: $businessDate, ')
          ..write('wasteQuantity: $wasteQuantity, ')
          ..write('wasteValueCentavos: $wasteValueCentavos, ')
          ..write('reversesDocumentId: $reversesDocumentId, ')
          ..write('sequence: $sequence, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryMovementsTable extends InventoryMovements
    with TableInfo<$InventoryMovementsTable, InventoryMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  @override
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityDeltaMeta = const VerificationMeta(
    'quantityDelta',
  );
  @override
  late final GeneratedColumn<int> quantityDelta = GeneratedColumn<int>(
    'quantity_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unknownCostDeltaMeta = const VerificationMeta(
    'unknownCostDelta',
  );
  @override
  late final GeneratedColumn<int> unknownCostDelta = GeneratedColumn<int>(
    'unknown_cost_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueDeltaMeta = const VerificationMeta(
    'valueDelta',
  );
  @override
  late final GeneratedColumn<int> valueDelta = GeneratedColumn<int>(
    'value_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourcePerUnitMeta = const VerificationMeta(
    'sourcePerUnit',
  );
  @override
  late final GeneratedColumn<int> sourcePerUnit = GeneratedColumn<int>(
    'source_per_unit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityAfterMeta = const VerificationMeta(
    'quantityAfter',
  );
  @override
  late final GeneratedColumn<int> quantityAfter = GeneratedColumn<int>(
    'quantity_after',
    aliasedName,
    false,
    check: () => ComparableExpr(quantityAfter).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unknownAfterMeta = const VerificationMeta(
    'unknownAfter',
  );
  @override
  late final GeneratedColumn<int> unknownAfter = GeneratedColumn<int>(
    'unknown_after',
    aliasedName,
    false,
    check: () => ComparableExpr(unknownAfter).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueAfterMeta = const VerificationMeta(
    'valueAfter',
  );
  @override
  late final GeneratedColumn<int> valueAfter = GeneratedColumn<int>(
    'value_after',
    aliasedName,
    false,
    check: () => ComparableExpr(valueAfter).isBiggerOrEqualValue(0),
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
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<int> postedAtUtc = GeneratedColumn<int>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    documentId,
    itemId,
    lineNo,
    quantityDelta,
    unknownCostDelta,
    valueDelta,
    variantId,
    sourcePerUnit,
    quantityAfter,
    unknownAfter,
    valueAfter,
    sequence,
    postedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('quantity_delta')) {
      context.handle(
        _quantityDeltaMeta,
        quantityDelta.isAcceptableOrUnknown(
          data['quantity_delta']!,
          _quantityDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityDeltaMeta);
    }
    if (data.containsKey('unknown_cost_delta')) {
      context.handle(
        _unknownCostDeltaMeta,
        unknownCostDelta.isAcceptableOrUnknown(
          data['unknown_cost_delta']!,
          _unknownCostDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unknownCostDeltaMeta);
    }
    if (data.containsKey('value_delta')) {
      context.handle(
        _valueDeltaMeta,
        valueDelta.isAcceptableOrUnknown(data['value_delta']!, _valueDeltaMeta),
      );
    } else if (isInserting) {
      context.missing(_valueDeltaMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    }
    if (data.containsKey('source_per_unit')) {
      context.handle(
        _sourcePerUnitMeta,
        sourcePerUnit.isAcceptableOrUnknown(
          data['source_per_unit']!,
          _sourcePerUnitMeta,
        ),
      );
    }
    if (data.containsKey('quantity_after')) {
      context.handle(
        _quantityAfterMeta,
        quantityAfter.isAcceptableOrUnknown(
          data['quantity_after']!,
          _quantityAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityAfterMeta);
    }
    if (data.containsKey('unknown_after')) {
      context.handle(
        _unknownAfterMeta,
        unknownAfter.isAcceptableOrUnknown(
          data['unknown_after']!,
          _unknownAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unknownAfterMeta);
    }
    if (data.containsKey('value_after')) {
      context.handle(
        _valueAfterMeta,
        valueAfter.isAcceptableOrUnknown(data['value_after']!, _valueAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_valueAfterMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryMovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      quantityDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_delta'],
      )!,
      unknownCostDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unknown_cost_delta'],
      )!,
      valueDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_delta'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      ),
      sourcePerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_per_unit'],
      ),
      quantityAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_after'],
      )!,
      unknownAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unknown_after'],
      )!,
      valueAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_after'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posted_at_utc'],
      )!,
    );
  }

  @override
  $InventoryMovementsTable createAlias(String alias) {
    return $InventoryMovementsTable(attachedDatabase, alias);
  }
}

class InventoryMovementRow extends DataClass
    implements Insertable<InventoryMovementRow> {
  final String id;
  final String storeId;
  final String documentId;
  final String itemId;
  final int lineNo;
  final int quantityDelta;
  final int unknownCostDelta;
  final int valueDelta;

  /// Size that caused the movement, when relevant (scan, repack output).
  final String? variantId;

  /// Repack: source base units per output base unit.
  final int? sourcePerUnit;
  final int quantityAfter;
  final int unknownAfter;
  final int valueAfter;
  final int sequence;
  final int postedAtUtc;
  const InventoryMovementRow({
    required this.id,
    required this.storeId,
    required this.documentId,
    required this.itemId,
    required this.lineNo,
    required this.quantityDelta,
    required this.unknownCostDelta,
    required this.valueDelta,
    this.variantId,
    this.sourcePerUnit,
    required this.quantityAfter,
    required this.unknownAfter,
    required this.valueAfter,
    required this.sequence,
    required this.postedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['document_id'] = Variable<String>(documentId);
    map['item_id'] = Variable<String>(itemId);
    map['line_no'] = Variable<int>(lineNo);
    map['quantity_delta'] = Variable<int>(quantityDelta);
    map['unknown_cost_delta'] = Variable<int>(unknownCostDelta);
    map['value_delta'] = Variable<int>(valueDelta);
    if (!nullToAbsent || variantId != null) {
      map['variant_id'] = Variable<String>(variantId);
    }
    if (!nullToAbsent || sourcePerUnit != null) {
      map['source_per_unit'] = Variable<int>(sourcePerUnit);
    }
    map['quantity_after'] = Variable<int>(quantityAfter);
    map['unknown_after'] = Variable<int>(unknownAfter);
    map['value_after'] = Variable<int>(valueAfter);
    map['sequence'] = Variable<int>(sequence);
    map['posted_at_utc'] = Variable<int>(postedAtUtc);
    return map;
  }

  InventoryMovementsCompanion toCompanion(bool nullToAbsent) {
    return InventoryMovementsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      documentId: Value(documentId),
      itemId: Value(itemId),
      lineNo: Value(lineNo),
      quantityDelta: Value(quantityDelta),
      unknownCostDelta: Value(unknownCostDelta),
      valueDelta: Value(valueDelta),
      variantId: variantId == null && nullToAbsent
          ? const Value.absent()
          : Value(variantId),
      sourcePerUnit: sourcePerUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePerUnit),
      quantityAfter: Value(quantityAfter),
      unknownAfter: Value(unknownAfter),
      valueAfter: Value(valueAfter),
      sequence: Value(sequence),
      postedAtUtc: Value(postedAtUtc),
    );
  }

  factory InventoryMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryMovementRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      documentId: serializer.fromJson<String>(json['documentId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      lineNo: serializer.fromJson<int>(json['lineNo']),
      quantityDelta: serializer.fromJson<int>(json['quantityDelta']),
      unknownCostDelta: serializer.fromJson<int>(json['unknownCostDelta']),
      valueDelta: serializer.fromJson<int>(json['valueDelta']),
      variantId: serializer.fromJson<String?>(json['variantId']),
      sourcePerUnit: serializer.fromJson<int?>(json['sourcePerUnit']),
      quantityAfter: serializer.fromJson<int>(json['quantityAfter']),
      unknownAfter: serializer.fromJson<int>(json['unknownAfter']),
      valueAfter: serializer.fromJson<int>(json['valueAfter']),
      sequence: serializer.fromJson<int>(json['sequence']),
      postedAtUtc: serializer.fromJson<int>(json['postedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'documentId': serializer.toJson<String>(documentId),
      'itemId': serializer.toJson<String>(itemId),
      'lineNo': serializer.toJson<int>(lineNo),
      'quantityDelta': serializer.toJson<int>(quantityDelta),
      'unknownCostDelta': serializer.toJson<int>(unknownCostDelta),
      'valueDelta': serializer.toJson<int>(valueDelta),
      'variantId': serializer.toJson<String?>(variantId),
      'sourcePerUnit': serializer.toJson<int?>(sourcePerUnit),
      'quantityAfter': serializer.toJson<int>(quantityAfter),
      'unknownAfter': serializer.toJson<int>(unknownAfter),
      'valueAfter': serializer.toJson<int>(valueAfter),
      'sequence': serializer.toJson<int>(sequence),
      'postedAtUtc': serializer.toJson<int>(postedAtUtc),
    };
  }

  InventoryMovementRow copyWith({
    String? id,
    String? storeId,
    String? documentId,
    String? itemId,
    int? lineNo,
    int? quantityDelta,
    int? unknownCostDelta,
    int? valueDelta,
    Value<String?> variantId = const Value.absent(),
    Value<int?> sourcePerUnit = const Value.absent(),
    int? quantityAfter,
    int? unknownAfter,
    int? valueAfter,
    int? sequence,
    int? postedAtUtc,
  }) => InventoryMovementRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    documentId: documentId ?? this.documentId,
    itemId: itemId ?? this.itemId,
    lineNo: lineNo ?? this.lineNo,
    quantityDelta: quantityDelta ?? this.quantityDelta,
    unknownCostDelta: unknownCostDelta ?? this.unknownCostDelta,
    valueDelta: valueDelta ?? this.valueDelta,
    variantId: variantId.present ? variantId.value : this.variantId,
    sourcePerUnit: sourcePerUnit.present
        ? sourcePerUnit.value
        : this.sourcePerUnit,
    quantityAfter: quantityAfter ?? this.quantityAfter,
    unknownAfter: unknownAfter ?? this.unknownAfter,
    valueAfter: valueAfter ?? this.valueAfter,
    sequence: sequence ?? this.sequence,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
  );
  InventoryMovementRow copyWithCompanion(InventoryMovementsCompanion data) {
    return InventoryMovementRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      quantityDelta: data.quantityDelta.present
          ? data.quantityDelta.value
          : this.quantityDelta,
      unknownCostDelta: data.unknownCostDelta.present
          ? data.unknownCostDelta.value
          : this.unknownCostDelta,
      valueDelta: data.valueDelta.present
          ? data.valueDelta.value
          : this.valueDelta,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      sourcePerUnit: data.sourcePerUnit.present
          ? data.sourcePerUnit.value
          : this.sourcePerUnit,
      quantityAfter: data.quantityAfter.present
          ? data.quantityAfter.value
          : this.quantityAfter,
      unknownAfter: data.unknownAfter.present
          ? data.unknownAfter.value
          : this.unknownAfter,
      valueAfter: data.valueAfter.present
          ? data.valueAfter.value
          : this.valueAfter,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovementRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('documentId: $documentId, ')
          ..write('itemId: $itemId, ')
          ..write('lineNo: $lineNo, ')
          ..write('quantityDelta: $quantityDelta, ')
          ..write('unknownCostDelta: $unknownCostDelta, ')
          ..write('valueDelta: $valueDelta, ')
          ..write('variantId: $variantId, ')
          ..write('sourcePerUnit: $sourcePerUnit, ')
          ..write('quantityAfter: $quantityAfter, ')
          ..write('unknownAfter: $unknownAfter, ')
          ..write('valueAfter: $valueAfter, ')
          ..write('sequence: $sequence, ')
          ..write('postedAtUtc: $postedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    documentId,
    itemId,
    lineNo,
    quantityDelta,
    unknownCostDelta,
    valueDelta,
    variantId,
    sourcePerUnit,
    quantityAfter,
    unknownAfter,
    valueAfter,
    sequence,
    postedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryMovementRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.documentId == this.documentId &&
          other.itemId == this.itemId &&
          other.lineNo == this.lineNo &&
          other.quantityDelta == this.quantityDelta &&
          other.unknownCostDelta == this.unknownCostDelta &&
          other.valueDelta == this.valueDelta &&
          other.variantId == this.variantId &&
          other.sourcePerUnit == this.sourcePerUnit &&
          other.quantityAfter == this.quantityAfter &&
          other.unknownAfter == this.unknownAfter &&
          other.valueAfter == this.valueAfter &&
          other.sequence == this.sequence &&
          other.postedAtUtc == this.postedAtUtc);
}

class InventoryMovementsCompanion
    extends UpdateCompanion<InventoryMovementRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> documentId;
  final Value<String> itemId;
  final Value<int> lineNo;
  final Value<int> quantityDelta;
  final Value<int> unknownCostDelta;
  final Value<int> valueDelta;
  final Value<String?> variantId;
  final Value<int?> sourcePerUnit;
  final Value<int> quantityAfter;
  final Value<int> unknownAfter;
  final Value<int> valueAfter;
  final Value<int> sequence;
  final Value<int> postedAtUtc;
  final Value<int> rowid;
  const InventoryMovementsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.documentId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.quantityDelta = const Value.absent(),
    this.unknownCostDelta = const Value.absent(),
    this.valueDelta = const Value.absent(),
    this.variantId = const Value.absent(),
    this.sourcePerUnit = const Value.absent(),
    this.quantityAfter = const Value.absent(),
    this.unknownAfter = const Value.absent(),
    this.valueAfter = const Value.absent(),
    this.sequence = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryMovementsCompanion.insert({
    required String id,
    required String storeId,
    required String documentId,
    required String itemId,
    required int lineNo,
    required int quantityDelta,
    required int unknownCostDelta,
    required int valueDelta,
    this.variantId = const Value.absent(),
    this.sourcePerUnit = const Value.absent(),
    required int quantityAfter,
    required int unknownAfter,
    required int valueAfter,
    required int sequence,
    required int postedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       documentId = Value(documentId),
       itemId = Value(itemId),
       lineNo = Value(lineNo),
       quantityDelta = Value(quantityDelta),
       unknownCostDelta = Value(unknownCostDelta),
       valueDelta = Value(valueDelta),
       quantityAfter = Value(quantityAfter),
       unknownAfter = Value(unknownAfter),
       valueAfter = Value(valueAfter),
       sequence = Value(sequence),
       postedAtUtc = Value(postedAtUtc);
  static Insertable<InventoryMovementRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? documentId,
    Expression<String>? itemId,
    Expression<int>? lineNo,
    Expression<int>? quantityDelta,
    Expression<int>? unknownCostDelta,
    Expression<int>? valueDelta,
    Expression<String>? variantId,
    Expression<int>? sourcePerUnit,
    Expression<int>? quantityAfter,
    Expression<int>? unknownAfter,
    Expression<int>? valueAfter,
    Expression<int>? sequence,
    Expression<int>? postedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (documentId != null) 'document_id': documentId,
      if (itemId != null) 'item_id': itemId,
      if (lineNo != null) 'line_no': lineNo,
      if (quantityDelta != null) 'quantity_delta': quantityDelta,
      if (unknownCostDelta != null) 'unknown_cost_delta': unknownCostDelta,
      if (valueDelta != null) 'value_delta': valueDelta,
      if (variantId != null) 'variant_id': variantId,
      if (sourcePerUnit != null) 'source_per_unit': sourcePerUnit,
      if (quantityAfter != null) 'quantity_after': quantityAfter,
      if (unknownAfter != null) 'unknown_after': unknownAfter,
      if (valueAfter != null) 'value_after': valueAfter,
      if (sequence != null) 'sequence': sequence,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? documentId,
    Value<String>? itemId,
    Value<int>? lineNo,
    Value<int>? quantityDelta,
    Value<int>? unknownCostDelta,
    Value<int>? valueDelta,
    Value<String?>? variantId,
    Value<int?>? sourcePerUnit,
    Value<int>? quantityAfter,
    Value<int>? unknownAfter,
    Value<int>? valueAfter,
    Value<int>? sequence,
    Value<int>? postedAtUtc,
    Value<int>? rowid,
  }) {
    return InventoryMovementsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      documentId: documentId ?? this.documentId,
      itemId: itemId ?? this.itemId,
      lineNo: lineNo ?? this.lineNo,
      quantityDelta: quantityDelta ?? this.quantityDelta,
      unknownCostDelta: unknownCostDelta ?? this.unknownCostDelta,
      valueDelta: valueDelta ?? this.valueDelta,
      variantId: variantId ?? this.variantId,
      sourcePerUnit: sourcePerUnit ?? this.sourcePerUnit,
      quantityAfter: quantityAfter ?? this.quantityAfter,
      unknownAfter: unknownAfter ?? this.unknownAfter,
      valueAfter: valueAfter ?? this.valueAfter,
      sequence: sequence ?? this.sequence,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (quantityDelta.present) {
      map['quantity_delta'] = Variable<int>(quantityDelta.value);
    }
    if (unknownCostDelta.present) {
      map['unknown_cost_delta'] = Variable<int>(unknownCostDelta.value);
    }
    if (valueDelta.present) {
      map['value_delta'] = Variable<int>(valueDelta.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (sourcePerUnit.present) {
      map['source_per_unit'] = Variable<int>(sourcePerUnit.value);
    }
    if (quantityAfter.present) {
      map['quantity_after'] = Variable<int>(quantityAfter.value);
    }
    if (unknownAfter.present) {
      map['unknown_after'] = Variable<int>(unknownAfter.value);
    }
    if (valueAfter.present) {
      map['value_after'] = Variable<int>(valueAfter.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<int>(postedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryMovementsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('documentId: $documentId, ')
          ..write('itemId: $itemId, ')
          ..write('lineNo: $lineNo, ')
          ..write('quantityDelta: $quantityDelta, ')
          ..write('unknownCostDelta: $unknownCostDelta, ')
          ..write('valueDelta: $valueDelta, ')
          ..write('variantId: $variantId, ')
          ..write('sourcePerUnit: $sourcePerUnit, ')
          ..write('quantityAfter: $quantityAfter, ')
          ..write('unknownAfter: $unknownAfter, ')
          ..write('valueAfter: $valueAfter, ')
          ..write('sequence: $sequence, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventoryContainerLinksTable extends InventoryContainerLinks
    with TableInfo<$InventoryContainerLinksTable, InventoryContainerLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventoryContainerLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _containerItemIdMeta = const VerificationMeta(
    'containerItemId',
  );
  @override
  late final GeneratedColumn<String> containerItemId = GeneratedColumn<String>(
    'container_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _containersPerUnitMeta = const VerificationMeta(
    'containersPerUnit',
  );
  @override
  late final GeneratedColumn<int> containersPerUnit = GeneratedColumn<int>(
    'containers_per_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(containersPerUnit).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    containerItemId,
    variantId,
    containersPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_container_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryContainerLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('container_item_id')) {
      context.handle(
        _containerItemIdMeta,
        containerItemId.isAcceptableOrUnknown(
          data['container_item_id']!,
          _containerItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containerItemIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('containers_per_unit')) {
      context.handle(
        _containersPerUnitMeta,
        containersPerUnit.isAcceptableOrUnknown(
          data['containers_per_unit']!,
          _containersPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containersPerUnitMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryContainerLinkRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryContainerLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      containerItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_item_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      containersPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}containers_per_unit'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $InventoryContainerLinksTable createAlias(String alias) {
    return $InventoryContainerLinksTable(attachedDatabase, alias);
  }
}

class InventoryContainerLinkRow extends DataClass
    implements Insertable<InventoryContainerLinkRow> {
  final String id;
  final String storeId;
  final String containerItemId;
  final String variantId;
  final int containersPerUnit;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const InventoryContainerLinkRow({
    required this.id,
    required this.storeId,
    required this.containerItemId,
    required this.variantId,
    required this.containersPerUnit,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['container_item_id'] = Variable<String>(containerItemId);
    map['variant_id'] = Variable<String>(variantId);
    map['containers_per_unit'] = Variable<int>(containersPerUnit);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  InventoryContainerLinksCompanion toCompanion(bool nullToAbsent) {
    return InventoryContainerLinksCompanion(
      id: Value(id),
      storeId: Value(storeId),
      containerItemId: Value(containerItemId),
      variantId: Value(variantId),
      containersPerUnit: Value(containersPerUnit),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory InventoryContainerLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryContainerLinkRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      containerItemId: serializer.fromJson<String>(json['containerItemId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      containersPerUnit: serializer.fromJson<int>(json['containersPerUnit']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'containerItemId': serializer.toJson<String>(containerItemId),
      'variantId': serializer.toJson<String>(variantId),
      'containersPerUnit': serializer.toJson<int>(containersPerUnit),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  InventoryContainerLinkRow copyWith({
    String? id,
    String? storeId,
    String? containerItemId,
    String? variantId,
    int? containersPerUnit,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => InventoryContainerLinkRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    containerItemId: containerItemId ?? this.containerItemId,
    variantId: variantId ?? this.variantId,
    containersPerUnit: containersPerUnit ?? this.containersPerUnit,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  InventoryContainerLinkRow copyWithCompanion(
    InventoryContainerLinksCompanion data,
  ) {
    return InventoryContainerLinkRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      containerItemId: data.containerItemId.present
          ? data.containerItemId.value
          : this.containerItemId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      containersPerUnit: data.containersPerUnit.present
          ? data.containersPerUnit.value
          : this.containersPerUnit,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryContainerLinkRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('containerItemId: $containerItemId, ')
          ..write('variantId: $variantId, ')
          ..write('containersPerUnit: $containersPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    containerItemId,
    variantId,
    containersPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryContainerLinkRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.containerItemId == this.containerItemId &&
          other.variantId == this.variantId &&
          other.containersPerUnit == this.containersPerUnit &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class InventoryContainerLinksCompanion
    extends UpdateCompanion<InventoryContainerLinkRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> containerItemId;
  final Value<String> variantId;
  final Value<int> containersPerUnit;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const InventoryContainerLinksCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.containerItemId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.containersPerUnit = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventoryContainerLinksCompanion.insert({
    required String id,
    required String storeId,
    required String containerItemId,
    required String variantId,
    required int containersPerUnit,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       containerItemId = Value(containerItemId),
       variantId = Value(variantId),
       containersPerUnit = Value(containersPerUnit),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<InventoryContainerLinkRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? containerItemId,
    Expression<String>? variantId,
    Expression<int>? containersPerUnit,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (containerItemId != null) 'container_item_id': containerItemId,
      if (variantId != null) 'variant_id': variantId,
      if (containersPerUnit != null) 'containers_per_unit': containersPerUnit,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventoryContainerLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? containerItemId,
    Value<String>? variantId,
    Value<int>? containersPerUnit,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return InventoryContainerLinksCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      containerItemId: containerItemId ?? this.containerItemId,
      variantId: variantId ?? this.variantId,
      containersPerUnit: containersPerUnit ?? this.containersPerUnit,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (containerItemId.present) {
      map['container_item_id'] = Variable<String>(containerItemId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (containersPerUnit.present) {
      map['containers_per_unit'] = Variable<int>(containersPerUnit.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventoryContainerLinksCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('containerItemId: $containerItemId, ')
          ..write('variantId: $variantId, ')
          ..write('containersPerUnit: $containersPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InventorySupplyLinksTable extends InventorySupplyLinks
    with TableInfo<$InventorySupplyLinksTable, InventorySupplyLinkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InventorySupplyLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stores (id)',
    ),
  );
  static const VerificationMeta _variantIdMeta = const VerificationMeta(
    'variantId',
  );
  @override
  late final GeneratedColumn<String> variantId = GeneratedColumn<String>(
    'variant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityPerUnitMeta = const VerificationMeta(
    'quantityPerUnit',
  );
  @override
  late final GeneratedColumn<int> quantityPerUnit = GeneratedColumn<int>(
    'quantity_per_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(quantityPerUnit).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    check: () => ComparableExpr(version).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    variantId,
    itemId,
    quantityPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inventory_supply_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventorySupplyLinkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('variant_id')) {
      context.handle(
        _variantIdMeta,
        variantId.isAcceptableOrUnknown(data['variant_id']!, _variantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_variantIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('quantity_per_unit')) {
      context.handle(
        _quantityPerUnitMeta,
        quantityPerUnit.isAcceptableOrUnknown(
          data['quantity_per_unit']!,
          _quantityPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityPerUnitMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventorySupplyLinkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventorySupplyLinkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      variantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      quantityPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_per_unit'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $InventorySupplyLinksTable createAlias(String alias) {
    return $InventorySupplyLinksTable(attachedDatabase, alias);
  }
}

class InventorySupplyLinkRow extends DataClass
    implements Insertable<InventorySupplyLinkRow> {
  final String id;
  final String storeId;
  final String variantId;
  final String itemId;
  final int quantityPerUnit;
  final int createdAtUtc;
  final int updatedAtUtc;
  final int version;
  final int? deletedAtUtc;
  const InventorySupplyLinkRow({
    required this.id,
    required this.storeId,
    required this.variantId,
    required this.itemId,
    required this.quantityPerUnit,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.version,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['variant_id'] = Variable<String>(variantId);
    map['item_id'] = Variable<String>(itemId);
    map['quantity_per_unit'] = Variable<int>(quantityPerUnit);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  InventorySupplyLinksCompanion toCompanion(bool nullToAbsent) {
    return InventorySupplyLinksCompanion(
      id: Value(id),
      storeId: Value(storeId),
      variantId: Value(variantId),
      itemId: Value(itemId),
      quantityPerUnit: Value(quantityPerUnit),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      version: Value(version),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory InventorySupplyLinkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventorySupplyLinkRow(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      variantId: serializer.fromJson<String>(json['variantId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      quantityPerUnit: serializer.fromJson<int>(json['quantityPerUnit']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'variantId': serializer.toJson<String>(variantId),
      'itemId': serializer.toJson<String>(itemId),
      'quantityPerUnit': serializer.toJson<int>(quantityPerUnit),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'version': serializer.toJson<int>(version),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  InventorySupplyLinkRow copyWith({
    String? id,
    String? storeId,
    String? variantId,
    String? itemId,
    int? quantityPerUnit,
    int? createdAtUtc,
    int? updatedAtUtc,
    int? version,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => InventorySupplyLinkRow(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    variantId: variantId ?? this.variantId,
    itemId: itemId ?? this.itemId,
    quantityPerUnit: quantityPerUnit ?? this.quantityPerUnit,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    version: version ?? this.version,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  InventorySupplyLinkRow copyWithCompanion(InventorySupplyLinksCompanion data) {
    return InventorySupplyLinkRow(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      variantId: data.variantId.present ? data.variantId.value : this.variantId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      quantityPerUnit: data.quantityPerUnit.present
          ? data.quantityPerUnit.value
          : this.quantityPerUnit,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventorySupplyLinkRow(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('itemId: $itemId, ')
          ..write('quantityPerUnit: $quantityPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    variantId,
    itemId,
    quantityPerUnit,
    createdAtUtc,
    updatedAtUtc,
    version,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventorySupplyLinkRow &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.variantId == this.variantId &&
          other.itemId == this.itemId &&
          other.quantityPerUnit == this.quantityPerUnit &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.version == this.version &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class InventorySupplyLinksCompanion
    extends UpdateCompanion<InventorySupplyLinkRow> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> variantId;
  final Value<String> itemId;
  final Value<int> quantityPerUnit;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> version;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const InventorySupplyLinksCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.variantId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.quantityPerUnit = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InventorySupplyLinksCompanion.insert({
    required String id,
    required String storeId,
    required String variantId,
    required String itemId,
    required int quantityPerUnit,
    required int createdAtUtc,
    required int updatedAtUtc,
    required int version,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       variantId = Value(variantId),
       itemId = Value(itemId),
       quantityPerUnit = Value(quantityPerUnit),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       version = Value(version);
  static Insertable<InventorySupplyLinkRow> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? variantId,
    Expression<String>? itemId,
    Expression<int>? quantityPerUnit,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? version,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (variantId != null) 'variant_id': variantId,
      if (itemId != null) 'item_id': itemId,
      if (quantityPerUnit != null) 'quantity_per_unit': quantityPerUnit,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (version != null) 'version': version,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InventorySupplyLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? variantId,
    Value<String>? itemId,
    Value<int>? quantityPerUnit,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? version,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return InventorySupplyLinksCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      variantId: variantId ?? this.variantId,
      itemId: itemId ?? this.itemId,
      quantityPerUnit: quantityPerUnit ?? this.quantityPerUnit,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      version: version ?? this.version,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (variantId.present) {
      map['variant_id'] = Variable<String>(variantId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (quantityPerUnit.present) {
      map['quantity_per_unit'] = Variable<int>(quantityPerUnit.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InventorySupplyLinksCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('variantId: $variantId, ')
          ..write('itemId: $itemId, ')
          ..write('quantityPerUnit: $quantityPerUnit, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('version: $version, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductVariantsTable productVariants = $ProductVariantsTable(
    this,
  );
  late final $ProductPhotosTable productPhotos = $ProductPhotosTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $UnitDefinitionsTable unitDefinitions = $UnitDefinitionsTable(
    this,
  );
  late final $ServicePricingTable servicePricing = $ServicePricingTable(this);
  late final $AddonLinksTable addonLinks = $AddonLinksTable(this);
  late final $DepositRulesTable depositRules = $DepositRulesTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $FinancialServicesTable financialServices =
      $FinancialServicesTable(this);
  late final $FeeTiersTable feeTiers = $FeeTiersTable(this);
  late final $InventoryItemsTable inventoryItems = $InventoryItemsTable(this);
  late final $InventoryVariantMapsTable inventoryVariantMaps =
      $InventoryVariantMapsTable(this);
  late final $InventoryBalancesTable inventoryBalances =
      $InventoryBalancesTable(this);
  late final $InventoryDocumentsTable inventoryDocuments =
      $InventoryDocumentsTable(this);
  late final $InventoryMovementsTable inventoryMovements =
      $InventoryMovementsTable(this);
  late final $InventoryContainerLinksTable inventoryContainerLinks =
      $InventoryContainerLinksTable(this);
  late final $InventorySupplyLinksTable inventorySupplyLinks =
      $InventorySupplyLinksTable(this);
  late final Index ixDevicesStore = Index(
    'ix_devices_store',
    'CREATE INDEX ix_devices_store ON devices (store_id)',
  );
  late final Index ixCategoriesStore = Index(
    'ix_categories_store',
    'CREATE INDEX ix_categories_store ON categories (store_id)',
  );
  late final Index uxCategoriesStoreName = Index(
    'ux_categories_store_name',
    'CREATE UNIQUE INDEX ux_categories_store_name ON categories (store_id, normalized_name) WHERE deleted_at_utc IS NULL',
  );
  late final Index ixProductsStore = Index(
    'ix_products_store',
    'CREATE INDEX ix_products_store ON products (store_id)',
  );
  late final Index ixProductsStoreName = Index(
    'ix_products_store_name',
    'CREATE INDEX ix_products_store_name ON products (store_id, name)',
  );
  late final Index ixProductsStoreCategory = Index(
    'ix_products_store_category',
    'CREATE INDEX ix_products_store_category ON products (store_id, category_id)',
  );
  late final Index ixVariantsProduct = Index(
    'ix_variants_product',
    'CREATE INDEX ix_variants_product ON product_variants (product_id)',
  );
  late final Index ixVariantsStore = Index(
    'ix_variants_store',
    'CREATE INDEX ix_variants_store ON product_variants (store_id)',
  );
  late final Index uxVariantsIdStore = Index(
    'ux_variants_id_store',
    'CREATE UNIQUE INDEX ux_variants_id_store ON product_variants (id, store_id)',
  );
  late final Index uxVariantsStoreBarcode = Index(
    'ux_variants_store_barcode',
    'CREATE UNIQUE INDEX ux_variants_store_barcode ON product_variants (store_id, barcode) WHERE barcode IS NOT NULL',
  );
  late final Index ixPhotosProduct = Index(
    'ix_photos_product',
    'CREATE INDEX ix_photos_product ON product_photos (product_id)',
  );
  late final Index uxPhotosActiveProduct = Index(
    'ux_photos_active_product',
    'CREATE UNIQUE INDEX ux_photos_active_product ON product_photos (product_id) WHERE status = \'active\'',
  );
  late final Index ixOutboxStatusCreated = Index(
    'ix_outbox_status_created',
    'CREATE INDEX ix_outbox_status_created ON sync_outbox (status, created_at_utc)',
  );
  late final Index uxOutboxSequence = Index(
    'ux_outbox_sequence',
    'CREATE UNIQUE INDEX ux_outbox_sequence ON sync_outbox (sequence)',
  );
  late final Index ixUnitsStore = Index(
    'ix_units_store',
    'CREATE INDEX ix_units_store ON unit_definitions (store_id)',
  );
  late final Index uxUnitsStoreCode = Index(
    'ux_units_store_code',
    'CREATE UNIQUE INDEX ux_units_store_code ON unit_definitions (store_id, code) WHERE code IS NOT NULL',
  );
  late final Index uxUnitsStoreLabel = Index(
    'ux_units_store_label',
    'CREATE UNIQUE INDEX ux_units_store_label ON unit_definitions (store_id, normalized_label) WHERE normalized_label IS NOT NULL AND deleted_at_utc IS NULL',
  );
  late final Index ixServicePricingUnit = Index(
    'ix_service_pricing_unit',
    'CREATE INDEX ix_service_pricing_unit ON service_pricing (unit_id)',
  );
  late final Index ixAddonsParent = Index(
    'ix_addons_parent',
    'CREATE INDEX ix_addons_parent ON addon_links (parent_product_id)',
  );
  late final Index ixAddonsTarget = Index(
    'ix_addons_target',
    'CREATE INDEX ix_addons_target ON addon_links (addon_variant_id)',
  );
  late final Index uxAddonsActive = Index(
    'ux_addons_active',
    'CREATE UNIQUE INDEX ux_addons_active ON addon_links (parent_product_id, COALESCE(parent_variant_id, \'\'), addon_variant_id) WHERE deleted_at_utc IS NULL',
  );
  late final Index uxDepositsActiveVariant = Index(
    'ux_deposits_active_variant',
    'CREATE UNIQUE INDEX ux_deposits_active_variant ON deposit_rules (variant_id) WHERE deleted_at_utc IS NULL',
  );
  late final Index ixFavoritesStoreOrder = Index(
    'ix_favorites_store_order',
    'CREATE INDEX ix_favorites_store_order ON favorites (store_id, sort_order)',
  );
  late final Index uxFavoritesActiveVariant = Index(
    'ux_favorites_active_variant',
    'CREATE UNIQUE INDEX ux_favorites_active_variant ON favorites (store_id, variant_id) WHERE deleted_at_utc IS NULL',
  );
  late final Index ixFinServicesStore = Index(
    'ix_fin_services_store',
    'CREATE INDEX ix_fin_services_store ON financial_services (store_id)',
  );
  late final Index ixFeeTiersService = Index(
    'ix_fee_tiers_service',
    'CREATE INDEX ix_fee_tiers_service ON fee_tiers (service_id)',
  );
  late final Index ixInvItemsStore = Index(
    'ix_inv_items_store',
    'CREATE INDEX ix_inv_items_store ON inventory_items (store_id, item_kind)',
  );
  late final Index ixInvItemsProduct = Index(
    'ix_inv_items_product',
    'CREATE INDEX ix_inv_items_product ON inventory_items (product_id)',
  );
  late final Index ixInvMapsItem = Index(
    'ix_inv_maps_item',
    'CREATE INDEX ix_inv_maps_item ON inventory_variant_maps (item_id)',
  );
  late final Index uxInvMapsVariant = Index(
    'ux_inv_maps_variant',
    'CREATE UNIQUE INDEX ux_inv_maps_variant ON inventory_variant_maps (variant_id) WHERE deleted_at_utc IS NULL',
  );
  late final Index ixInvDocsStorePosted = Index(
    'ix_inv_docs_store_posted',
    'CREATE INDEX ix_inv_docs_store_posted ON inventory_documents (store_id, posted_at_utc)',
  );
  late final Index uxInvDocsOperation = Index(
    'ux_inv_docs_operation',
    'CREATE UNIQUE INDEX ux_inv_docs_operation ON inventory_documents (store_id, operation_id)',
  );
  late final Index uxInvDocsReverses = Index(
    'ux_inv_docs_reverses',
    'CREATE UNIQUE INDEX ux_inv_docs_reverses ON inventory_documents (reverses_document_id) WHERE reverses_document_id IS NOT NULL',
  );
  late final Index ixInvMovesItemSeq = Index(
    'ix_inv_moves_item_seq',
    'CREATE INDEX ix_inv_moves_item_seq ON inventory_movements (item_id, sequence)',
  );
  late final Index ixInvMovesDocument = Index(
    'ix_inv_moves_document',
    'CREATE INDEX ix_inv_moves_document ON inventory_movements (document_id)',
  );
  late final Index ixInvMovesStoreSeq = Index(
    'ix_inv_moves_store_seq',
    'CREATE INDEX ix_inv_moves_store_seq ON inventory_movements (store_id, sequence)',
  );
  late final Index uxInvMovesSequence = Index(
    'ux_inv_moves_sequence',
    'CREATE UNIQUE INDEX ux_inv_moves_sequence ON inventory_movements (store_id, sequence)',
  );
  late final Index ixInvContainersItem = Index(
    'ix_inv_containers_item',
    'CREATE INDEX ix_inv_containers_item ON inventory_container_links (container_item_id)',
  );
  late final Index uxInvContainersVariant = Index(
    'ux_inv_containers_variant',
    'CREATE UNIQUE INDEX ux_inv_containers_variant ON inventory_container_links (variant_id) WHERE deleted_at_utc IS NULL',
  );
  late final Index ixInvSuppliesItem = Index(
    'ix_inv_supplies_item',
    'CREATE INDEX ix_inv_supplies_item ON inventory_supply_links (item_id)',
  );
  late final Index uxInvSuppliesVariantItem = Index(
    'ux_inv_supplies_variant_item',
    'CREATE UNIQUE INDEX ux_inv_supplies_variant_item ON inventory_supply_links (variant_id, item_id) WHERE deleted_at_utc IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stores,
    devices,
    appSettings,
    categories,
    products,
    productVariants,
    productPhotos,
    syncOutbox,
    unitDefinitions,
    servicePricing,
    addonLinks,
    depositRules,
    favorites,
    financialServices,
    feeTiers,
    inventoryItems,
    inventoryVariantMaps,
    inventoryBalances,
    inventoryDocuments,
    inventoryMovements,
    inventoryContainerLinks,
    inventorySupplyLinks,
    ixDevicesStore,
    ixCategoriesStore,
    uxCategoriesStoreName,
    ixProductsStore,
    ixProductsStoreName,
    ixProductsStoreCategory,
    ixVariantsProduct,
    ixVariantsStore,
    uxVariantsIdStore,
    uxVariantsStoreBarcode,
    ixPhotosProduct,
    uxPhotosActiveProduct,
    ixOutboxStatusCreated,
    uxOutboxSequence,
    ixUnitsStore,
    uxUnitsStoreCode,
    uxUnitsStoreLabel,
    ixServicePricingUnit,
    ixAddonsParent,
    ixAddonsTarget,
    uxAddonsActive,
    uxDepositsActiveVariant,
    ixFavoritesStoreOrder,
    uxFavoritesActiveVariant,
    ixFinServicesStore,
    ixFeeTiersService,
    ixInvItemsStore,
    ixInvItemsProduct,
    ixInvMapsItem,
    uxInvMapsVariant,
    ixInvDocsStorePosted,
    uxInvDocsOperation,
    uxInvDocsReverses,
    ixInvMovesItemSeq,
    ixInvMovesDocument,
    ixInvMovesStoreSeq,
    uxInvMovesSequence,
    ixInvContainersItem,
    uxInvContainersVariant,
    ixInvSuppliesItem,
    uxInvSuppliesVariantItem,
  ];
}

typedef $$StoresTableCreateCompanionBuilder = StoresCompanion Function({
  required String id,
  required String name,
  Value<bool> isDemo,
  required int createdAtUtc,
  Value<int> version,
  Value<int?> updatedAtUtc,
  Value<int?> setupCompletedAtUtc,
  Value<int> rowid,
});
typedef $$StoresTableUpdateCompanionBuilder = StoresCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<bool> isDemo,
  Value<int> createdAtUtc,
  Value<int> version,
  Value<int?> updatedAtUtc,
  Value<int?> setupCompletedAtUtc,
  Value<int> rowid,
});

final class $$StoresTableReferences
    extends BaseReferences<_$AppDatabase, $StoresTable, Store> {
  $$StoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DevicesTable, List<Device>> _devicesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.devices,
    aliasName: 'stores__id__devices__store_id',
  );

  $$DevicesTableProcessedTableManager get devicesRefs {
    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_devicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTable, List<AppSettingsRow>>
  _appSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettings,
    aliasName: 'stores__id__app_settings__store_id',
  );

  $$AppSettingsTableProcessedTableManager get appSettingsRefs {
    final manager = $$AppSettingsTableTableManager(
      $_db,
      $_db.appSettings,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_appSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CategoriesTable, List<Category>>
  _categoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.categories,
    aliasName: 'stores__id__categories__store_id',
  );

  $$CategoriesTableProcessedTableManager get categoriesRefs {
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_categoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductsTable, List<Product>> _productsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.products,
    aliasName: 'stores__id__products__store_id',
  );

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductVariantsTable, List<ProductVariant>>
  _productVariantsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productVariants,
    aliasName: 'stores__id__product_variants__store_id',
  );

  $$ProductVariantsTableProcessedTableManager get productVariantsRefs {
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productVariantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductPhotosTable, List<ProductPhoto>>
  _productPhotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productPhotos,
    aliasName: 'stores__id__product_photos__store_id',
  );

  $$ProductPhotosTableProcessedTableManager get productPhotosRefs {
    final manager = $$ProductPhotosTableTableManager(
      $_db,
      $_db.productPhotos,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SyncOutboxTable, List<OutboxEntry>>
  _syncOutboxRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syncOutbox,
    aliasName: 'stores__id__sync_outbox__store_id',
  );

  $$SyncOutboxTableProcessedTableManager get syncOutboxRefs {
    final manager = $$SyncOutboxTableTableManager(
      $_db,
      $_db.syncOutbox,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncOutboxRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UnitDefinitionsTable, List<UnitDefinition>>
  _unitDefinitionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.unitDefinitions,
    aliasName: 'stores__id__unit_definitions__store_id',
  );

  $$UnitDefinitionsTableProcessedTableManager get unitDefinitionsRefs {
    final manager = $$UnitDefinitionsTableTableManager(
      $_db,
      $_db.unitDefinitions,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _unitDefinitionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ServicePricingTable, List<ServicePricingRow>>
  _servicePricingRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.servicePricing,
    aliasName: 'stores__id__service_pricing__store_id',
  );

  $$ServicePricingTableProcessedTableManager get servicePricingRefs {
    final manager = $$ServicePricingTableTableManager(
      $_db,
      $_db.servicePricing,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_servicePricingRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AddonLinksTable, List<AddonLink>>
  _addonLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.addonLinks,
    aliasName: 'stores__id__addon_links__store_id',
  );

  $$AddonLinksTableProcessedTableManager get addonLinksRefs {
    final manager = $$AddonLinksTableTableManager(
      $_db,
      $_db.addonLinks,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_addonLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DepositRulesTable, List<DepositRuleRow>>
  _depositRulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.depositRules,
    aliasName: 'stores__id__deposit_rules__store_id',
  );

  $$DepositRulesTableProcessedTableManager get depositRulesRefs {
    final manager = $$DepositRulesTableTableManager(
      $_db,
      $_db.depositRules,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_depositRulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoritesTable, List<Favorite>>
  _favoritesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favorites,
    aliasName: 'stores__id__favorites__store_id',
  );

  $$FavoritesTableProcessedTableManager get favoritesRefs {
    final manager = $$FavoritesTableTableManager(
      $_db,
      $_db.favorites,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_favoritesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FinancialServicesTable, List<FinancialService>>
  _financialServicesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.financialServices,
        aliasName: 'stores__id__financial_services__store_id',
      );

  $$FinancialServicesTableProcessedTableManager get financialServicesRefs {
    final manager = $$FinancialServicesTableTableManager(
      $_db,
      $_db.financialServices,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _financialServicesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FeeTiersTable, List<FeeTierRow>>
  _feeTiersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.feeTiers,
    aliasName: 'stores__id__fee_tiers__store_id',
  );

  $$FeeTiersTableProcessedTableManager get feeTiersRefs {
    final manager = $$FeeTiersTableTableManager(
      $_db,
      $_db.feeTiers,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_feeTiersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InventoryItemsTable, List<InventoryItemRow>>
  _inventoryItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.inventoryItems,
    aliasName: 'stores__id__inventory_items__store_id',
  );

  $$InventoryItemsTableProcessedTableManager get inventoryItemsRefs {
    final manager = $$InventoryItemsTableTableManager(
      $_db,
      $_db.inventoryItems,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_inventoryItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InventoryVariantMapsTable,
    List<InventoryVariantMapRow>
  >
  _inventoryVariantMapsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryVariantMaps,
        aliasName: 'stores__id__inventory_variant_maps__store_id',
      );

  $$InventoryVariantMapsTableProcessedTableManager
  get inventoryVariantMapsRefs {
    final manager = $$InventoryVariantMapsTableTableManager(
      $_db,
      $_db.inventoryVariantMaps,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryVariantMapsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InventoryBalancesTable, List<InventoryBalanceRow>>
  _inventoryBalancesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryBalances,
        aliasName: 'stores__id__inventory_balances__store_id',
      );

  $$InventoryBalancesTableProcessedTableManager get inventoryBalancesRefs {
    final manager = $$InventoryBalancesTableTableManager(
      $_db,
      $_db.inventoryBalances,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryBalancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InventoryDocumentsTable,
    List<InventoryDocumentRow>
  >
  _inventoryDocumentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryDocuments,
        aliasName: 'stores__id__inventory_documents__store_id',
      );

  $$InventoryDocumentsTableProcessedTableManager get inventoryDocumentsRefs {
    final manager = $$InventoryDocumentsTableTableManager(
      $_db,
      $_db.inventoryDocuments,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryDocumentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InventoryMovementsTable,
    List<InventoryMovementRow>
  >
  _inventoryMovementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryMovements,
        aliasName: 'stores__id__inventory_movements__store_id',
      );

  $$InventoryMovementsTableProcessedTableManager get inventoryMovementsRefs {
    final manager = $$InventoryMovementsTableTableManager(
      $_db,
      $_db.inventoryMovements,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InventoryContainerLinksTable,
    List<InventoryContainerLinkRow>
  >
  _inventoryContainerLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventoryContainerLinks,
        aliasName: 'stores__id__inventory_container_links__store_id',
      );

  $$InventoryContainerLinksTableProcessedTableManager
  get inventoryContainerLinksRefs {
    final manager = $$InventoryContainerLinksTableTableManager(
      $_db,
      $_db.inventoryContainerLinks,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventoryContainerLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InventorySupplyLinksTable,
    List<InventorySupplyLinkRow>
  >
  _inventorySupplyLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inventorySupplyLinks,
        aliasName: 'stores__id__inventory_supply_links__store_id',
      );

  $$InventorySupplyLinksTableProcessedTableManager
  get inventorySupplyLinksRefs {
    final manager = $$InventorySupplyLinksTableTableManager(
      $_db,
      $_db.inventorySupplyLinks,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inventorySupplyLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StoresTableFilterComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableFilterComposer({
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

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setupCompletedAtUtc => $composableBuilder(
    column: $table.setupCompletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> devicesRefs(
    Expression<bool> Function($$DevicesTableFilterComposer f) f,
  ) {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appSettingsRefs(
    Expression<bool> Function($$AppSettingsTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableFilterComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoriesRefs(
    Expression<bool> Function($$CategoriesTableFilterComposer f) f,
  ) {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productsRefs(
    Expression<bool> Function($$ProductsTableFilterComposer f) f,
  ) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productVariantsRefs(
    Expression<bool> Function($$ProductVariantsTableFilterComposer f) f,
  ) {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productPhotosRefs(
    Expression<bool> Function($$ProductPhotosTableFilterComposer f) f,
  ) {
    final $$ProductPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPhotos,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPhotosTableFilterComposer(
            $db: $db,
            $table: $db.productPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> syncOutboxRefs(
    Expression<bool> Function($$SyncOutboxTableFilterComposer f) f,
  ) {
    final $$SyncOutboxTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncOutbox,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncOutboxTableFilterComposer(
            $db: $db,
            $table: $db.syncOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> unitDefinitionsRefs(
    Expression<bool> Function($$UnitDefinitionsTableFilterComposer f) f,
  ) {
    final $$UnitDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.unitDefinitions,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.unitDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> servicePricingRefs(
    Expression<bool> Function($$ServicePricingTableFilterComposer f) f,
  ) {
    final $$ServicePricingTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servicePricing,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePricingTableFilterComposer(
            $db: $db,
            $table: $db.servicePricing,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> addonLinksRefs(
    Expression<bool> Function($$AddonLinksTableFilterComposer f) f,
  ) {
    final $$AddonLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addonLinks,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddonLinksTableFilterComposer(
            $db: $db,
            $table: $db.addonLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> depositRulesRefs(
    Expression<bool> Function($$DepositRulesTableFilterComposer f) f,
  ) {
    final $$DepositRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.depositRules,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DepositRulesTableFilterComposer(
            $db: $db,
            $table: $db.depositRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoritesRefs(
    Expression<bool> Function($$FavoritesTableFilterComposer f) f,
  ) {
    final $$FavoritesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableFilterComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> financialServicesRefs(
    Expression<bool> Function($$FinancialServicesTableFilterComposer f) f,
  ) {
    final $$FinancialServicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.financialServices,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialServicesTableFilterComposer(
            $db: $db,
            $table: $db.financialServices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> feeTiersRefs(
    Expression<bool> Function($$FeeTiersTableFilterComposer f) f,
  ) {
    final $$FeeTiersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feeTiers,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeeTiersTableFilterComposer(
            $db: $db,
            $table: $db.feeTiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryItemsRefs(
    Expression<bool> Function($$InventoryItemsTableFilterComposer f) f,
  ) {
    final $$InventoryItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryVariantMapsRefs(
    Expression<bool> Function($$InventoryVariantMapsTableFilterComposer f) f,
  ) {
    final $$InventoryVariantMapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryVariantMaps,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryVariantMapsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryVariantMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryBalancesRefs(
    Expression<bool> Function($$InventoryBalancesTableFilterComposer f) f,
  ) {
    final $$InventoryBalancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryBalances,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryBalancesTableFilterComposer(
            $db: $db,
            $table: $db.inventoryBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryDocumentsRefs(
    Expression<bool> Function($$InventoryDocumentsTableFilterComposer f) f,
  ) {
    final $$InventoryDocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryDocuments,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryDocumentsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryMovementsRefs(
    Expression<bool> Function($$InventoryMovementsTableFilterComposer f) f,
  ) {
    final $$InventoryMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryMovements,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryMovementsTableFilterComposer(
            $db: $db,
            $table: $db.inventoryMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inventoryContainerLinksRefs(
    Expression<bool> Function($$InventoryContainerLinksTableFilterComposer f) f,
  ) {
    final $$InventoryContainerLinksTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryContainerLinks,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryContainerLinksTableFilterComposer(
                $db: $db,
                $table: $db.inventoryContainerLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> inventorySupplyLinksRefs(
    Expression<bool> Function($$InventorySupplyLinksTableFilterComposer f) f,
  ) {
    final $$InventorySupplyLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventorySupplyLinks,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventorySupplyLinksTableFilterComposer(
            $db: $db,
            $table: $db.inventorySupplyLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoresTableOrderingComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableOrderingComposer({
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

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setupCompletedAtUtc => $composableBuilder(
    column: $table.setupCompletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableAnnotationComposer({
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

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get setupCompletedAtUtc => $composableBuilder(
    column: $table.setupCompletedAtUtc,
    builder: (column) => column,
  );

  Expression<T> devicesRefs<T extends Object>(
    Expression<T> Function($$DevicesTableAnnotationComposer a) f,
  ) {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appSettingsRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettings,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoriesRefs<T extends Object>(
    Expression<T> Function($$CategoriesTableAnnotationComposer a) f,
  ) {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productsRefs<T extends Object>(
    Expression<T> Function($$ProductsTableAnnotationComposer a) f,
  ) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productVariantsRefs<T extends Object>(
    Expression<T> Function($$ProductVariantsTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productPhotosRefs<T extends Object>(
    Expression<T> Function($$ProductPhotosTableAnnotationComposer a) f,
  ) {
    final $$ProductPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPhotos,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.productPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> syncOutboxRefs<T extends Object>(
    Expression<T> Function($$SyncOutboxTableAnnotationComposer a) f,
  ) {
    final $$SyncOutboxTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncOutbox,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncOutboxTableAnnotationComposer(
            $db: $db,
            $table: $db.syncOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> unitDefinitionsRefs<T extends Object>(
    Expression<T> Function($$UnitDefinitionsTableAnnotationComposer a) f,
  ) {
    final $$UnitDefinitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.unitDefinitions,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnitDefinitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.unitDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> servicePricingRefs<T extends Object>(
    Expression<T> Function($$ServicePricingTableAnnotationComposer a) f,
  ) {
    final $$ServicePricingTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.servicePricing,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServicePricingTableAnnotationComposer(
            $db: $db,
            $table: $db.servicePricing,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> addonLinksRefs<T extends Object>(
    Expression<T> Function($$AddonLinksTableAnnotationComposer a) f,
  ) {
    final $$AddonLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.addonLinks,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddonLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.addonLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> depositRulesRefs<T extends Object>(
    Expression<T> Function($$DepositRulesTableAnnotationComposer a) f,
  ) {
    final $$DepositRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.depositRules,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DepositRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.depositRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> favoritesRefs<T extends Object>(
    Expression<T> Function($$FavoritesTableAnnotationComposer a) f,
  ) {
    final $$FavoritesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favorites,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoritesTableAnnotationComposer(
            $db: $db,
            $table: $db.favorites,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> financialServicesRefs<T extends Object>(
    Expression<T> Function($$FinancialServicesTableAnnotationComposer a) f,
  ) {
    final $$FinancialServicesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.financialServices,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialServicesTableAnnotationComposer(
                $db: $db,
                $table: $db.financialServices,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> feeTiersRefs<T extends Object>(
    Expression<T> Function($$FeeTiersTableAnnotationComposer a) f,
  ) {
    final $$FeeTiersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.feeTiers,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FeeTiersTableAnnotationComposer(
            $db: $db,
            $table: $db.feeTiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inventoryItemsRefs<T extends Object>(
    Expression<T> Function($$InventoryItemsTableAnnotationComposer a) f,
  ) {
    final $$InventoryItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inventoryItems,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InventoryItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inventoryItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inventoryVariantMapsRefs<T extends Object>(
    Expression<T> Function($$InventoryVariantMapsTableAnnotationComposer a) f,
  ) {
    final $$InventoryVariantMapsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryVariantMaps,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryVariantMapsTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryVariantMaps,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventoryBalancesRefs<T extends Object>(
    Expression<T> Function($$InventoryBalancesTableAnnotationComposer a) f,
  ) {
    final $$InventoryBalancesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryBalances,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryBalancesTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryBalances,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventoryDocumentsRefs<T extends Object>(
    Expression<T> Function($$InventoryDocumentsTableAnnotationComposer a) f,
  ) {
    final $$InventoryDocumentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryDocuments,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryDocumentsTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryDocuments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventoryMovementsRefs<T extends Object>(
    Expression<T> Function($$InventoryMovementsTableAnnotationComposer a) f,
  ) {
    final $$InventoryMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryMovements,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventoryContainerLinksRefs<T extends Object>(
    Expression<T> Function($$InventoryContainerLinksTableAnnotationComposer a)
    f,
  ) {
    final $$InventoryContainerLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventoryContainerLinks,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventoryContainerLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.inventoryContainerLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> inventorySupplyLinksRefs<T extends Object>(
    Expression<T> Function($$InventorySupplyLinksTableAnnotationComposer a) f,
  ) {
    final $$InventorySupplyLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inventorySupplyLinks,
          getReferencedColumn: (t) => t.storeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InventorySupplyLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.inventorySupplyLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoresTable,
          Store,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (Store, $$StoresTableReferences),
          Store,
          PrefetchHooks Function({
            bool devicesRefs,
            bool appSettingsRefs,
            bool categoriesRefs,
            bool productsRefs,
            bool productVariantsRefs,
            bool productPhotosRefs,
            bool syncOutboxRefs,
            bool unitDefinitionsRefs,
            bool servicePricingRefs,
            bool addonLinksRefs,
            bool depositRulesRefs,
            bool favoritesRefs,
            bool financialServicesRefs,
            bool feeTiersRefs,
            bool inventoryItemsRefs,
            bool inventoryVariantMapsRefs,
            bool inventoryBalancesRefs,
            bool inventoryDocumentsRefs,
            bool inventoryMovementsRefs,
            bool inventoryContainerLinksRefs,
            bool inventorySupplyLinksRefs,
          })
        > {
  $$StoresTableTableManager(_$AppDatabase db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> updatedAtUtc = const Value.absent(),
                Value<int?> setupCompletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                name: name,
                isDemo: isDemo,
                createdAtUtc: createdAtUtc,
                version: version,
                updatedAtUtc: updatedAtUtc,
                setupCompletedAtUtc: setupCompletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isDemo = const Value.absent(),
                required int createdAtUtc,
                Value<int> version = const Value.absent(),
                Value<int?> updatedAtUtc = const Value.absent(),
                Value<int?> setupCompletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                name: name,
                isDemo: isDemo,
                createdAtUtc: createdAtUtc,
                version: version,
                updatedAtUtc: updatedAtUtc,
                setupCompletedAtUtc: setupCompletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoresTable, Store>(table),
                  $$StoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                devicesRefs = false,
                appSettingsRefs = false,
                categoriesRefs = false,
                productsRefs = false,
                productVariantsRefs = false,
                productPhotosRefs = false,
                syncOutboxRefs = false,
                unitDefinitionsRefs = false,
                servicePricingRefs = false,
                addonLinksRefs = false,
                depositRulesRefs = false,
                favoritesRefs = false,
                financialServicesRefs = false,
                feeTiersRefs = false,
                inventoryItemsRefs = false,
                inventoryVariantMapsRefs = false,
                inventoryBalancesRefs = false,
                inventoryDocumentsRefs = false,
                inventoryMovementsRefs = false,
                inventoryContainerLinksRefs = false,
                inventorySupplyLinksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (devicesRefs) db.devices,
                    if (appSettingsRefs) db.appSettings,
                    if (categoriesRefs) db.categories,
                    if (productsRefs) db.products,
                    if (productVariantsRefs) db.productVariants,
                    if (productPhotosRefs) db.productPhotos,
                    if (syncOutboxRefs) db.syncOutbox,
                    if (unitDefinitionsRefs) db.unitDefinitions,
                    if (servicePricingRefs) db.servicePricing,
                    if (addonLinksRefs) db.addonLinks,
                    if (depositRulesRefs) db.depositRules,
                    if (favoritesRefs) db.favorites,
                    if (financialServicesRefs) db.financialServices,
                    if (feeTiersRefs) db.feeTiers,
                    if (inventoryItemsRefs) db.inventoryItems,
                    if (inventoryVariantMapsRefs) db.inventoryVariantMaps,
                    if (inventoryBalancesRefs) db.inventoryBalances,
                    if (inventoryDocumentsRefs) db.inventoryDocuments,
                    if (inventoryMovementsRefs) db.inventoryMovements,
                    if (inventoryContainerLinksRefs) db.inventoryContainerLinks,
                    if (inventorySupplyLinksRefs) db.inventorySupplyLinks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (devicesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          Device,
                          $DevicesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._devicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).devicesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (appSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          AppSettingsRow,
                          $AppSettingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._appSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (categoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          Category,
                          $CategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._categoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).categoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (productsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          Product,
                          $ProductsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._productsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).productsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (productVariantsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          ProductVariant,
                          $ProductVariantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._productVariantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (productPhotosRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          ProductPhoto,
                          $ProductPhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._productPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).productPhotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (syncOutboxRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          OutboxEntry,
                          $SyncOutboxTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._syncOutboxRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).syncOutboxRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (unitDefinitionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          UnitDefinition,
                          $UnitDefinitionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._unitDefinitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).unitDefinitionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (servicePricingRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          ServicePricingRow,
                          $ServicePricingTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._servicePricingRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).servicePricingRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (addonLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          AddonLink,
                          $AddonLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._addonLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).addonLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (depositRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          DepositRuleRow,
                          $DepositRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._depositRulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).depositRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (favoritesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          Favorite,
                          $FavoritesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._favoritesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).favoritesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (financialServicesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          FinancialService,
                          $FinancialServicesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._financialServicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).financialServicesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (feeTiersRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          FeeTierRow,
                          $FeeTiersTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._feeTiersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).feeTiersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryItemRow,
                          $InventoryItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryVariantMapsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryVariantMapRow,
                          $InventoryVariantMapsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryVariantMapsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryVariantMapsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryBalancesRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryBalanceRow,
                          $InventoryBalancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryBalancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryBalancesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryDocumentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryDocumentRow,
                          $InventoryDocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryDocumentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryDocumentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryMovementRow,
                          $InventoryMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventoryContainerLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventoryContainerLinkRow,
                          $InventoryContainerLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventoryContainerLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventoryContainerLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (inventorySupplyLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Store,
                          $StoresTable,
                          InventorySupplyLinkRow,
                          $InventorySupplyLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._inventorySupplyLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).inventorySupplyLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoresTable,
      Store,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (Store, $$StoresTableReferences),
      Store,
      PrefetchHooks Function({
        bool devicesRefs,
        bool appSettingsRefs,
        bool categoriesRefs,
        bool productsRefs,
        bool productVariantsRefs,
        bool productPhotosRefs,
        bool syncOutboxRefs,
        bool unitDefinitionsRefs,
        bool servicePricingRefs,
        bool addonLinksRefs,
        bool depositRulesRefs,
        bool favoritesRefs,
        bool financialServicesRefs,
        bool feeTiersRefs,
        bool inventoryItemsRefs,
        bool inventoryVariantMapsRefs,
        bool inventoryBalancesRefs,
        bool inventoryDocumentsRefs,
        bool inventoryMovementsRefs,
        bool inventoryContainerLinksRefs,
        bool inventorySupplyLinksRefs,
      })
    >;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  required String id,
  required String storeId,
  required int createdAtUtc,
  Value<int> rowid,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<int> createdAtUtc,
  Value<int> rowid,
});

final class $$DevicesTableReferences
    extends BaseReferences<_$AppDatabase, $DevicesTable, Device> {
  $$DevicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('devices__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SyncOutboxTable, List<OutboxEntry>>
  _syncOutboxRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.syncOutbox,
    aliasName: 'devices__id__sync_outbox__device_id',
  );

  $$SyncOutboxTableProcessedTableManager get syncOutboxRefs {
    final manager = $$SyncOutboxTableTableManager(
      $_db,
      $_db.syncOutbox,
    ).filter((f) => f.deviceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_syncOutboxRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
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

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> syncOutboxRefs(
    Expression<bool> Function($$SyncOutboxTableFilterComposer f) f,
  ) {
    final $$SyncOutboxTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncOutbox,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncOutboxTableFilterComposer(
            $db: $db,
            $table: $db.syncOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> syncOutboxRefs<T extends Object>(
    Expression<T> Function($$SyncOutboxTableAnnotationComposer a) f,
  ) {
    final $$SyncOutboxTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.syncOutbox,
      getReferencedColumn: (t) => t.deviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SyncOutboxTableAnnotationComposer(
            $db: $db,
            $table: $db.syncOutbox,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          Device,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (Device, $$DevicesTableReferences),
          Device,
          PrefetchHooks Function({bool storeId, bool syncOutboxRefs})
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                storeId: storeId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required int createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                storeId: storeId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevicesTable, Device>(table),
                  $$DevicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false, syncOutboxRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (syncOutboxRefs) db.syncOutbox],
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$DevicesTableReferences._storeIdTable(
                          db,
                        ),
                        referencedColumn: $$DevicesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (syncOutboxRefs)
                    await $_getPrefetchedDataByColumns<
                      Device,
                      $DevicesTable,
                      OutboxEntry,
                      $SyncOutboxTable
                    >(
                      currentTable: table,
                      referencedTable: $$DevicesTableReferences
                          ._syncOutboxRefsTable(db),
                      managerFromTypedResult: (p0) => $$DevicesTableReferences(
                        db,
                        table,
                        p0,
                      ).syncOutboxRefs,
                      currentColumn: 'id',
                      referencedColumn: 'device_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      Device,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (Device, $$DevicesTableReferences),
      Device,
      PrefetchHooks Function({bool storeId, bool syncOutboxRefs})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String storeId,
      Value<String> locale,
      Value<String> textSizePreference,
      Value<String> selectedMode,
      Value<int?> lastBackupAtUtc,
      Value<String?> lastBackupFileName,
      Value<bool> scanSoundEnabled,
      Value<int> scanVolume,
      Value<bool> scanVibrationEnabled,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> storeId,
      Value<String> locale,
      Value<String> textSizePreference,
      Value<String> selectedMode,
      Value<int?> lastBackupAtUtc,
      Value<String?> lastBackupFileName,
      Value<bool> scanSoundEnabled,
      Value<int> scanVolume,
      Value<bool> scanVibrationEnabled,
      Value<int> rowid,
    });

final class $$AppSettingsTableReferences
    extends BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow> {
  $$AppSettingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('app_settings__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textSizePreference => $composableBuilder(
    column: $table.textSizePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedMode => $composableBuilder(
    column: $table.selectedMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastBackupAtUtc => $composableBuilder(
    column: $table.lastBackupAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastBackupFileName => $composableBuilder(
    column: $table.lastBackupFileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scanSoundEnabled => $composableBuilder(
    column: $table.scanSoundEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scanVolume => $composableBuilder(
    column: $table.scanVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scanVibrationEnabled => $composableBuilder(
    column: $table.scanVibrationEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textSizePreference => $composableBuilder(
    column: $table.textSizePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedMode => $composableBuilder(
    column: $table.selectedMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastBackupAtUtc => $composableBuilder(
    column: $table.lastBackupAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastBackupFileName => $composableBuilder(
    column: $table.lastBackupFileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scanSoundEnabled => $composableBuilder(
    column: $table.scanSoundEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scanVolume => $composableBuilder(
    column: $table.scanVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scanVibrationEnabled => $composableBuilder(
    column: $table.scanVibrationEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get textSizePreference => $composableBuilder(
    column: $table.textSizePreference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedMode => $composableBuilder(
    column: $table.selectedMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastBackupAtUtc => $composableBuilder(
    column: $table.lastBackupAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastBackupFileName => $composableBuilder(
    column: $table.lastBackupFileName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scanSoundEnabled => $composableBuilder(
    column: $table.scanSoundEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scanVolume => $composableBuilder(
    column: $table.scanVolume,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scanVibrationEnabled => $composableBuilder(
    column: $table.scanVibrationEnabled,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (AppSettingsRow, $$AppSettingsTableReferences),
          AppSettingsRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> storeId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> textSizePreference = const Value.absent(),
                Value<String> selectedMode = const Value.absent(),
                Value<int?> lastBackupAtUtc = const Value.absent(),
                Value<String?> lastBackupFileName = const Value.absent(),
                Value<bool> scanSoundEnabled = const Value.absent(),
                Value<int> scanVolume = const Value.absent(),
                Value<bool> scanVibrationEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                storeId: storeId,
                locale: locale,
                textSizePreference: textSizePreference,
                selectedMode: selectedMode,
                lastBackupAtUtc: lastBackupAtUtc,
                lastBackupFileName: lastBackupFileName,
                scanSoundEnabled: scanSoundEnabled,
                scanVolume: scanVolume,
                scanVibrationEnabled: scanVibrationEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String storeId,
                Value<String> locale = const Value.absent(),
                Value<String> textSizePreference = const Value.absent(),
                Value<String> selectedMode = const Value.absent(),
                Value<int?> lastBackupAtUtc = const Value.absent(),
                Value<String?> lastBackupFileName = const Value.absent(),
                Value<bool> scanSoundEnabled = const Value.absent(),
                Value<int> scanVolume = const Value.absent(),
                Value<bool> scanVibrationEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                storeId: storeId,
                locale: locale,
                textSizePreference: textSizePreference,
                selectedMode: selectedMode,
                lastBackupAtUtc: lastBackupAtUtc,
                lastBackupFileName: lastBackupFileName,
                scanSoundEnabled: scanSoundEnabled,
                scanVolume: scanVolume,
                scanVibrationEnabled: scanVibrationEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  $$AppSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$AppSettingsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$AppSettingsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (AppSettingsRow, $$AppSettingsTableReferences),
      AppSettingsRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String storeId,
  required String name,
  required String normalizedName,
  required int createdAtUtc,
  required int updatedAtUtc,
  required int version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> name,
  Value<String> normalizedName,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('categories__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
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

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({bool storeId})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                storeId: storeId,
                name: name,
                normalizedName: normalizedName,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String name,
                required String normalizedName,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                storeId: storeId,
                name: name,
                normalizedName: normalizedName,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$CategoriesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$CategoriesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required String storeId,
  required String name,
  Value<String?> alias,
  required String sku,
  Value<String?> category,
  required String baseUnit,
  required int createdAtUtc,
  required int updatedAtUtc,
  required int version,
  Value<int?> deletedAtUtc,
  Value<String?> categoryId,
  Value<String> searchText,
  Value<String> kind,
  Value<String> stockPolicy,
  Value<String?> chargeClass,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> name,
  Value<String?> alias,
  Value<String> sku,
  Value<String?> category,
  Value<String> baseUnit,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> version,
  Value<int?> deletedAtUtc,
  Value<String?> categoryId,
  Value<String> searchText,
  Value<String> kind,
  Value<String> stockPolicy,
  Value<String?> chargeClass,
  Value<int> rowid,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('products__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProductVariantsTable, List<ProductVariant>>
  _productVariantsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productVariants,
    aliasName: 'products__id__product_variants__product_id',
  );

  $$ProductVariantsTableProcessedTableManager get productVariantsRefs {
    final manager = $$ProductVariantsTableTableManager(
      $_db,
      $_db.productVariants,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productVariantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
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

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stockPolicy => $composableBuilder(
    column: $table.stockPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chargeClass => $composableBuilder(
    column: $table.chargeClass,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productVariantsRefs(
    Expression<bool> Function($$ProductVariantsTableFilterComposer f) f,
  ) {
    final $$ProductVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableFilterComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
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

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUnit => $composableBuilder(
    column: $table.baseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stockPolicy => $composableBuilder(
    column: $table.stockPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chargeClass => $composableBuilder(
    column: $table.chargeClass,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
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

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get baseUnit =>
      $composableBuilder(column: $table.baseUnit, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get stockPolicy => $composableBuilder(
    column: $table.stockPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chargeClass => $composableBuilder(
    column: $table.chargeClass,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productVariantsRefs<T extends Object>(
    Expression<T> Function($$ProductVariantsTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariants,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.productVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({bool storeId, bool productVariantsRefs})
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> alias = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> baseUnit = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> stockPolicy = const Value.absent(),
                Value<String?> chargeClass = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                storeId: storeId,
                name: name,
                alias: alias,
                sku: sku,
                category: category,
                baseUnit: baseUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                categoryId: categoryId,
                searchText: searchText,
                kind: kind,
                stockPolicy: stockPolicy,
                chargeClass: chargeClass,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String name,
                Value<String?> alias = const Value.absent(),
                required String sku,
                Value<String?> category = const Value.absent(),
                required String baseUnit,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> stockPolicy = const Value.absent(),
                Value<String?> chargeClass = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                storeId: storeId,
                name: name,
                alias: alias,
                sku: sku,
                category: category,
                baseUnit: baseUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                categoryId: categoryId,
                searchText: searchText,
                kind: kind,
                stockPolicy: stockPolicy,
                chargeClass: chargeClass,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({storeId = false, productVariantsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productVariantsRefs) db.productVariants,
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
                        if (storeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.storeId,
                            referencedTable: $$ProductsTableReferences
                                ._storeIdTable(db),
                            referencedColumn: $$ProductsTableReferences
                                ._storeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productVariantsRefs)
                        await $_getPrefetchedDataByColumns<
                          Product,
                          $ProductsTable,
                          ProductVariant,
                          $ProductVariantsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productVariantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({bool storeId, bool productVariantsRefs})
    >;
typedef $$ProductVariantsTableCreateCompanionBuilder =
    ProductVariantsCompanion Function({
      required String id,
      required String storeId,
      required String productId,
      required String label,
      required int baseQuantity,
      required int sellingPriceCentavos,
      Value<String?> barcode,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<String?> costMode,
      Value<int?> unitCostCentavos,
      Value<int?> bulkCostCentavos,
      Value<int?> bulkQuantity,
      Value<int?> packagingCostCentavos,
      Value<int> rowid,
    });
typedef $$ProductVariantsTableUpdateCompanionBuilder =
    ProductVariantsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> productId,
      Value<String> label,
      Value<int> baseQuantity,
      Value<int> sellingPriceCentavos,
      Value<String?> barcode,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<String?> costMode,
      Value<int?> unitCostCentavos,
      Value<int?> bulkCostCentavos,
      Value<int?> bulkQuantity,
      Value<int?> packagingCostCentavos,
      Value<int> rowid,
    });

final class $$ProductVariantsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ProductVariantsTable, ProductVariant> {
  $$ProductVariantsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('product_variants__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_variants__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductVariantsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseQuantity => $composableBuilder(
    column: $table.baseQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get costMode => $composableBuilder(
    column: $table.costMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bulkCostCentavos => $composableBuilder(
    column: $table.bulkCostCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bulkQuantity => $composableBuilder(
    column: $table.bulkQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packagingCostCentavos => $composableBuilder(
    column: $table.packagingCostCentavos,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductVariantsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseQuantity => $composableBuilder(
    column: $table.baseQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costMode => $composableBuilder(
    column: $table.costMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bulkCostCentavos => $composableBuilder(
    column: $table.bulkCostCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bulkQuantity => $composableBuilder(
    column: $table.bulkQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packagingCostCentavos => $composableBuilder(
    column: $table.packagingCostCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductVariantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductVariantsTable> {
  $$ProductVariantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get baseQuantity => $composableBuilder(
    column: $table.baseQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sellingPriceCentavos => $composableBuilder(
    column: $table.sellingPriceCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get costMode =>
      $composableBuilder(column: $table.costMode, builder: (column) => column);

  GeneratedColumn<int> get unitCostCentavos => $composableBuilder(
    column: $table.unitCostCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bulkCostCentavos => $composableBuilder(
    column: $table.bulkCostCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bulkQuantity => $composableBuilder(
    column: $table.bulkQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packagingCostCentavos => $composableBuilder(
    column: $table.packagingCostCentavos,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductVariantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductVariantsTable,
          ProductVariant,
          $$ProductVariantsTableFilterComposer,
          $$ProductVariantsTableOrderingComposer,
          $$ProductVariantsTableAnnotationComposer,
          $$ProductVariantsTableCreateCompanionBuilder,
          $$ProductVariantsTableUpdateCompanionBuilder,
          (ProductVariant, $$ProductVariantsTableReferences),
          ProductVariant,
          PrefetchHooks Function({bool storeId, bool productId})
        > {
  $$ProductVariantsTableTableManager(
    _$AppDatabase db,
    $ProductVariantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductVariantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductVariantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductVariantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> baseQuantity = const Value.absent(),
                Value<int> sellingPriceCentavos = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<String?> costMode = const Value.absent(),
                Value<int?> unitCostCentavos = const Value.absent(),
                Value<int?> bulkCostCentavos = const Value.absent(),
                Value<int?> bulkQuantity = const Value.absent(),
                Value<int?> packagingCostCentavos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantsCompanion(
                id: id,
                storeId: storeId,
                productId: productId,
                label: label,
                baseQuantity: baseQuantity,
                sellingPriceCentavos: sellingPriceCentavos,
                barcode: barcode,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                costMode: costMode,
                unitCostCentavos: unitCostCentavos,
                bulkCostCentavos: bulkCostCentavos,
                bulkQuantity: bulkQuantity,
                packagingCostCentavos: packagingCostCentavos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String productId,
                required String label,
                required int baseQuantity,
                required int sellingPriceCentavos,
                Value<String?> barcode = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<String?> costMode = const Value.absent(),
                Value<int?> unitCostCentavos = const Value.absent(),
                Value<int?> bulkCostCentavos = const Value.absent(),
                Value<int?> bulkQuantity = const Value.absent(),
                Value<int?> packagingCostCentavos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductVariantsCompanion.insert(
                id: id,
                storeId: storeId,
                productId: productId,
                label: label,
                baseQuantity: baseQuantity,
                sellingPriceCentavos: sellingPriceCentavos,
                barcode: barcode,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                costMode: costMode,
                unitCostCentavos: unitCostCentavos,
                bulkCostCentavos: bulkCostCentavos,
                bulkQuantity: bulkQuantity,
                packagingCostCentavos: packagingCostCentavos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductVariantsTable, ProductVariant>(table),
                  $$ProductVariantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false, productId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$ProductVariantsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$ProductVariantsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productId,
                        referencedTable: $$ProductVariantsTableReferences
                            ._productIdTable(db),
                        referencedColumn: $$ProductVariantsTableReferences
                            ._productIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ProductVariantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductVariantsTable,
      ProductVariant,
      $$ProductVariantsTableFilterComposer,
      $$ProductVariantsTableOrderingComposer,
      $$ProductVariantsTableAnnotationComposer,
      $$ProductVariantsTableCreateCompanionBuilder,
      $$ProductVariantsTableUpdateCompanionBuilder,
      (ProductVariant, $$ProductVariantsTableReferences),
      ProductVariant,
      PrefetchHooks Function({bool storeId, bool productId})
    >;
typedef $$ProductPhotosTableCreateCompanionBuilder =
    ProductPhotosCompanion Function({
      required String id,
      required String storeId,
      required String productId,
      required String relativePath,
      required String mimeType,
      required int sizeBytes,
      required String sha256,
      required String status,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$ProductPhotosTableUpdateCompanionBuilder =
    ProductPhotosCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> productId,
      Value<String> relativePath,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String> sha256,
      Value<String> status,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$ProductPhotosTableReferences
    extends BaseReferences<_$AppDatabase, $ProductPhotosTable, ProductPhoto> {
  $$ProductPhotosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('product_photos__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ProductPhotosTable> {
  $$ProductPhotosTableFilterComposer({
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

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductPhotosTable> {
  $$ProductPhotosTableOrderingComposer({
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

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductPhotosTable> {
  $$ProductPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductPhotosTable,
          ProductPhoto,
          $$ProductPhotosTableFilterComposer,
          $$ProductPhotosTableOrderingComposer,
          $$ProductPhotosTableAnnotationComposer,
          $$ProductPhotosTableCreateCompanionBuilder,
          $$ProductPhotosTableUpdateCompanionBuilder,
          (ProductPhoto, $$ProductPhotosTableReferences),
          ProductPhoto,
          PrefetchHooks Function({bool storeId})
        > {
  $$ProductPhotosTableTableManager(_$AppDatabase db, $ProductPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductPhotosCompanion(
                id: id,
                storeId: storeId,
                productId: productId,
                relativePath: relativePath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                status: status,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String productId,
                required String relativePath,
                required String mimeType,
                required int sizeBytes,
                required String sha256,
                required String status,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductPhotosCompanion.insert(
                id: id,
                storeId: storeId,
                productId: productId,
                relativePath: relativePath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                status: status,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductPhotosTable, ProductPhoto>(table),
                  $$ProductPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$ProductPhotosTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$ProductPhotosTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ProductPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductPhotosTable,
      ProductPhoto,
      $$ProductPhotosTableFilterComposer,
      $$ProductPhotosTableOrderingComposer,
      $$ProductPhotosTableAnnotationComposer,
      $$ProductPhotosTableCreateCompanionBuilder,
      $$ProductPhotosTableUpdateCompanionBuilder,
      (ProductPhoto, $$ProductPhotosTableReferences),
      ProductPhoto,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  required String operationId,
  required String storeId,
  required String deviceId,
  required String entityType,
  required String entityId,
  required String operationType,
  required String payloadJson,
  required int payloadVersion,
  required int createdAtUtc,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<int> sequence,
  Value<int> rowid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<String> operationId,
  Value<String> storeId,
  Value<String> deviceId,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operationType,
  Value<String> payloadJson,
  Value<int> payloadVersion,
  Value<int> createdAtUtc,
  Value<String> status,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<int> sequence,
  Value<int> rowid,
});

final class $$SyncOutboxTableReferences
    extends BaseReferences<_$AppDatabase, $SyncOutboxTable, OutboxEntry> {
  $$SyncOutboxTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('sync_outbox__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DevicesTable _deviceIdTable(_$AppDatabase db) =>
      db.devices.createAlias('sync_outbox__device_id__devices__id');

  $$DevicesTableProcessedTableManager get deviceId {
    final $_column = $_itemColumn<String>('device_id')!;

    final manager = $$DevicesTableTableManager(
      $_db,
      $_db.devices,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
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

  ColumnFilters<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payloadVersion => $composableBuilder(
    column: $table.payloadVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableFilterComposer get deviceId {
    final $$DevicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableFilterComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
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

  ColumnOrderings<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payloadVersion => $composableBuilder(
    column: $table.payloadVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableOrderingComposer get deviceId {
    final $$DevicesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableOrderingComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payloadVersion => $composableBuilder(
    column: $table.payloadVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DevicesTableAnnotationComposer get deviceId {
    final $$DevicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deviceId,
      referencedTable: $db.devices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DevicesTableAnnotationComposer(
            $db: $db,
            $table: $db.devices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          OutboxEntry,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (OutboxEntry, $$SyncOutboxTableReferences),
          OutboxEntry,
          PrefetchHooks Function({bool storeId, bool deviceId})
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operationType = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> payloadVersion = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                operationId: operationId,
                storeId: storeId,
                deviceId: deviceId,
                entityType: entityType,
                entityId: entityId,
                operationType: operationType,
                payloadJson: payloadJson,
                payloadVersion: payloadVersion,
                createdAtUtc: createdAtUtc,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                sequence: sequence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String storeId,
                required String deviceId,
                required String entityType,
                required String entityId,
                required String operationType,
                required String payloadJson,
                required int payloadVersion,
                required int createdAtUtc,
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                operationId: operationId,
                storeId: storeId,
                deviceId: deviceId,
                entityType: entityType,
                entityId: entityId,
                operationType: operationType,
                payloadJson: payloadJson,
                payloadVersion: payloadVersion,
                createdAtUtc: createdAtUtc,
                status: status,
                retryCount: retryCount,
                lastError: lastError,
                sequence: sequence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, OutboxEntry>(table),
                  $$SyncOutboxTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false, deviceId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$SyncOutboxTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$SyncOutboxTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (deviceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deviceId,
                        referencedTable: $$SyncOutboxTableReferences
                            ._deviceIdTable(db),
                        referencedColumn: $$SyncOutboxTableReferences
                            ._deviceIdTable(db)
                            .id,
                      ) as T;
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

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      OutboxEntry,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (OutboxEntry, $$SyncOutboxTableReferences),
      OutboxEntry,
      PrefetchHooks Function({bool storeId, bool deviceId})
    >;
typedef $$UnitDefinitionsTableCreateCompanionBuilder =
    UnitDefinitionsCompanion Function({
      required String id,
      required String storeId,
      Value<String?> code,
      Value<String?> label,
      Value<String?> normalizedLabel,
      required String dimension,
      required int factor,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$UnitDefinitionsTableUpdateCompanionBuilder =
    UnitDefinitionsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String?> code,
      Value<String?> label,
      Value<String?> normalizedLabel,
      Value<String> dimension,
      Value<int> factor,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$UnitDefinitionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $UnitDefinitionsTable, UnitDefinition> {
  $$UnitDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('unit_definitions__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UnitDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $UnitDefinitionsTable> {
  $$UnitDefinitionsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedLabel => $composableBuilder(
    column: $table.normalizedLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnitDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnitDefinitionsTable> {
  $$UnitDefinitionsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedLabel => $composableBuilder(
    column: $table.normalizedLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factor => $composableBuilder(
    column: $table.factor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnitDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnitDefinitionsTable> {
  $$UnitDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get normalizedLabel => $composableBuilder(
    column: $table.normalizedLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dimension =>
      $composableBuilder(column: $table.dimension, builder: (column) => column);

  GeneratedColumn<int> get factor =>
      $composableBuilder(column: $table.factor, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnitDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnitDefinitionsTable,
          UnitDefinition,
          $$UnitDefinitionsTableFilterComposer,
          $$UnitDefinitionsTableOrderingComposer,
          $$UnitDefinitionsTableAnnotationComposer,
          $$UnitDefinitionsTableCreateCompanionBuilder,
          $$UnitDefinitionsTableUpdateCompanionBuilder,
          (UnitDefinition, $$UnitDefinitionsTableReferences),
          UnitDefinition,
          PrefetchHooks Function({bool storeId})
        > {
  $$UnitDefinitionsTableTableManager(
    _$AppDatabase db,
    $UnitDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitDefinitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitDefinitionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> normalizedLabel = const Value.absent(),
                Value<String> dimension = const Value.absent(),
                Value<int> factor = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitDefinitionsCompanion(
                id: id,
                storeId: storeId,
                code: code,
                label: label,
                normalizedLabel: normalizedLabel,
                dimension: dimension,
                factor: factor,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> code = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> normalizedLabel = const Value.absent(),
                required String dimension,
                required int factor,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitDefinitionsCompanion.insert(
                id: id,
                storeId: storeId,
                code: code,
                label: label,
                normalizedLabel: normalizedLabel,
                dimension: dimension,
                factor: factor,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitDefinitionsTable, UnitDefinition>(table),
                  $$UnitDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$UnitDefinitionsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$UnitDefinitionsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$UnitDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnitDefinitionsTable,
      UnitDefinition,
      $$UnitDefinitionsTableFilterComposer,
      $$UnitDefinitionsTableOrderingComposer,
      $$UnitDefinitionsTableAnnotationComposer,
      $$UnitDefinitionsTableCreateCompanionBuilder,
      $$UnitDefinitionsTableUpdateCompanionBuilder,
      (UnitDefinition, $$UnitDefinitionsTableReferences),
      UnitDefinition,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$ServicePricingTableCreateCompanionBuilder =
    ServicePricingCompanion Function({
      required String variantId,
      required String storeId,
      required String mode,
      Value<String?> unitId,
      Value<int?> manualMinCentavos,
      Value<int?> manualMaxCentavos,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$ServicePricingTableUpdateCompanionBuilder =
    ServicePricingCompanion Function({
      Value<String> variantId,
      Value<String> storeId,
      Value<String> mode,
      Value<String?> unitId,
      Value<int?> manualMinCentavos,
      Value<int?> manualMaxCentavos,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$ServicePricingTableReferences
    extends
        BaseReferences<_$AppDatabase, $ServicePricingTable, ServicePricingRow> {
  $$ServicePricingTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('service_pricing__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ServicePricingTableFilterComposer
    extends Composer<_$AppDatabase, $ServicePricingTable> {
  $$ServicePricingTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualMinCentavos => $composableBuilder(
    column: $table.manualMinCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualMaxCentavos => $composableBuilder(
    column: $table.manualMaxCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServicePricingTableOrderingComposer
    extends Composer<_$AppDatabase, $ServicePricingTable> {
  $$ServicePricingTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualMinCentavos => $composableBuilder(
    column: $table.manualMinCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualMaxCentavos => $composableBuilder(
    column: $table.manualMaxCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServicePricingTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServicePricingTable> {
  $$ServicePricingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get manualMinCentavos => $composableBuilder(
    column: $table.manualMinCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get manualMaxCentavos => $composableBuilder(
    column: $table.manualMaxCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ServicePricingTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServicePricingTable,
          ServicePricingRow,
          $$ServicePricingTableFilterComposer,
          $$ServicePricingTableOrderingComposer,
          $$ServicePricingTableAnnotationComposer,
          $$ServicePricingTableCreateCompanionBuilder,
          $$ServicePricingTableUpdateCompanionBuilder,
          (ServicePricingRow, $$ServicePricingTableReferences),
          ServicePricingRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$ServicePricingTableTableManager(
    _$AppDatabase db,
    $ServicePricingTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServicePricingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServicePricingTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServicePricingTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> variantId = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<int?> manualMinCentavos = const Value.absent(),
                Value<int?> manualMaxCentavos = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicePricingCompanion(
                variantId: variantId,
                storeId: storeId,
                mode: mode,
                unitId: unitId,
                manualMinCentavos: manualMinCentavos,
                manualMaxCentavos: manualMaxCentavos,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String variantId,
                required String storeId,
                required String mode,
                Value<String?> unitId = const Value.absent(),
                Value<int?> manualMinCentavos = const Value.absent(),
                Value<int?> manualMaxCentavos = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicePricingCompanion.insert(
                variantId: variantId,
                storeId: storeId,
                mode: mode,
                unitId: unitId,
                manualMinCentavos: manualMinCentavos,
                manualMaxCentavos: manualMaxCentavos,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServicePricingTable, ServicePricingRow>(table),
                  $$ServicePricingTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$ServicePricingTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$ServicePricingTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ServicePricingTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServicePricingTable,
      ServicePricingRow,
      $$ServicePricingTableFilterComposer,
      $$ServicePricingTableOrderingComposer,
      $$ServicePricingTableAnnotationComposer,
      $$ServicePricingTableCreateCompanionBuilder,
      $$ServicePricingTableUpdateCompanionBuilder,
      (ServicePricingRow, $$ServicePricingTableReferences),
      ServicePricingRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$AddonLinksTableCreateCompanionBuilder = AddonLinksCompanion Function({
  required String id,
  required String storeId,
  required String parentProductId,
  Value<String?> parentVariantId,
  required String addonVariantId,
  Value<bool> required,
  required String chargePer,
  required int defaultQuantity,
  required int minQuantity,
  required int maxQuantity,
  Value<int> sortOrder,
  Value<bool> active,
  required int createdAtUtc,
  required int updatedAtUtc,
  required int version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$AddonLinksTableUpdateCompanionBuilder = AddonLinksCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> parentProductId,
  Value<String?> parentVariantId,
  Value<String> addonVariantId,
  Value<bool> required,
  Value<String> chargePer,
  Value<int> defaultQuantity,
  Value<int> minQuantity,
  Value<int> maxQuantity,
  Value<int> sortOrder,
  Value<bool> active,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$AddonLinksTableReferences
    extends BaseReferences<_$AppDatabase, $AddonLinksTable, AddonLink> {
  $$AddonLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('addon_links__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AddonLinksTableFilterComposer
    extends Composer<_$AppDatabase, $AddonLinksTable> {
  $$AddonLinksTableFilterComposer({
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

  ColumnFilters<String> get parentProductId => $composableBuilder(
    column: $table.parentProductId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentVariantId => $composableBuilder(
    column: $table.parentVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addonVariantId => $composableBuilder(
    column: $table.addonVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chargePer => $composableBuilder(
    column: $table.chargePer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minQuantity => $composableBuilder(
    column: $table.minQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxQuantity => $composableBuilder(
    column: $table.maxQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddonLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $AddonLinksTable> {
  $$AddonLinksTableOrderingComposer({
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

  ColumnOrderings<String> get parentProductId => $composableBuilder(
    column: $table.parentProductId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentVariantId => $composableBuilder(
    column: $table.parentVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addonVariantId => $composableBuilder(
    column: $table.addonVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chargePer => $composableBuilder(
    column: $table.chargePer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minQuantity => $composableBuilder(
    column: $table.minQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxQuantity => $composableBuilder(
    column: $table.maxQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddonLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AddonLinksTable> {
  $$AddonLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentProductId => $composableBuilder(
    column: $table.parentProductId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentVariantId => $composableBuilder(
    column: $table.parentVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addonVariantId => $composableBuilder(
    column: $table.addonVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get required =>
      $composableBuilder(column: $table.required, builder: (column) => column);

  GeneratedColumn<String> get chargePer =>
      $composableBuilder(column: $table.chargePer, builder: (column) => column);

  GeneratedColumn<int> get defaultQuantity => $composableBuilder(
    column: $table.defaultQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minQuantity => $composableBuilder(
    column: $table.minQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxQuantity => $composableBuilder(
    column: $table.maxQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddonLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AddonLinksTable,
          AddonLink,
          $$AddonLinksTableFilterComposer,
          $$AddonLinksTableOrderingComposer,
          $$AddonLinksTableAnnotationComposer,
          $$AddonLinksTableCreateCompanionBuilder,
          $$AddonLinksTableUpdateCompanionBuilder,
          (AddonLink, $$AddonLinksTableReferences),
          AddonLink,
          PrefetchHooks Function({bool storeId})
        > {
  $$AddonLinksTableTableManager(_$AppDatabase db, $AddonLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AddonLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AddonLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AddonLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> parentProductId = const Value.absent(),
                Value<String?> parentVariantId = const Value.absent(),
                Value<String> addonVariantId = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<String> chargePer = const Value.absent(),
                Value<int> defaultQuantity = const Value.absent(),
                Value<int> minQuantity = const Value.absent(),
                Value<int> maxQuantity = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddonLinksCompanion(
                id: id,
                storeId: storeId,
                parentProductId: parentProductId,
                parentVariantId: parentVariantId,
                addonVariantId: addonVariantId,
                required: required,
                chargePer: chargePer,
                defaultQuantity: defaultQuantity,
                minQuantity: minQuantity,
                maxQuantity: maxQuantity,
                sortOrder: sortOrder,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String parentProductId,
                Value<String?> parentVariantId = const Value.absent(),
                required String addonVariantId,
                Value<bool> required = const Value.absent(),
                required String chargePer,
                required int defaultQuantity,
                required int minQuantity,
                required int maxQuantity,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> active = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddonLinksCompanion.insert(
                id: id,
                storeId: storeId,
                parentProductId: parentProductId,
                parentVariantId: parentVariantId,
                addonVariantId: addonVariantId,
                required: required,
                chargePer: chargePer,
                defaultQuantity: defaultQuantity,
                minQuantity: minQuantity,
                maxQuantity: maxQuantity,
                sortOrder: sortOrder,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AddonLinksTable, AddonLink>(table),
                  $$AddonLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$AddonLinksTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$AddonLinksTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AddonLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AddonLinksTable,
      AddonLink,
      $$AddonLinksTableFilterComposer,
      $$AddonLinksTableOrderingComposer,
      $$AddonLinksTableAnnotationComposer,
      $$AddonLinksTableCreateCompanionBuilder,
      $$AddonLinksTableUpdateCompanionBuilder,
      (AddonLink, $$AddonLinksTableReferences),
      AddonLink,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$DepositRulesTableCreateCompanionBuilder =
    DepositRulesCompanion Function({
      required String id,
      required String storeId,
      required String variantId,
      required String containerLabel,
      required int depositCentavos,
      required int containersPerUnit,
      Value<bool> active,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$DepositRulesTableUpdateCompanionBuilder =
    DepositRulesCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> variantId,
      Value<String> containerLabel,
      Value<int> depositCentavos,
      Value<int> containersPerUnit,
      Value<bool> active,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$DepositRulesTableReferences
    extends BaseReferences<_$AppDatabase, $DepositRulesTable, DepositRuleRow> {
  $$DepositRulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('deposit_rules__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DepositRulesTableFilterComposer
    extends Composer<_$AppDatabase, $DepositRulesTable> {
  $$DepositRulesTableFilterComposer({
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

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get containerLabel => $composableBuilder(
    column: $table.containerLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get depositCentavos => $composableBuilder(
    column: $table.depositCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DepositRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $DepositRulesTable> {
  $$DepositRulesTableOrderingComposer({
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

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get containerLabel => $composableBuilder(
    column: $table.containerLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get depositCentavos => $composableBuilder(
    column: $table.depositCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DepositRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DepositRulesTable> {
  $$DepositRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get containerLabel => $composableBuilder(
    column: $table.containerLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get depositCentavos => $composableBuilder(
    column: $table.depositCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DepositRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DepositRulesTable,
          DepositRuleRow,
          $$DepositRulesTableFilterComposer,
          $$DepositRulesTableOrderingComposer,
          $$DepositRulesTableAnnotationComposer,
          $$DepositRulesTableCreateCompanionBuilder,
          $$DepositRulesTableUpdateCompanionBuilder,
          (DepositRuleRow, $$DepositRulesTableReferences),
          DepositRuleRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$DepositRulesTableTableManager(_$AppDatabase db, $DepositRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DepositRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DepositRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DepositRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> containerLabel = const Value.absent(),
                Value<int> depositCentavos = const Value.absent(),
                Value<int> containersPerUnit = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepositRulesCompanion(
                id: id,
                storeId: storeId,
                variantId: variantId,
                containerLabel: containerLabel,
                depositCentavos: depositCentavos,
                containersPerUnit: containersPerUnit,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String variantId,
                required String containerLabel,
                required int depositCentavos,
                required int containersPerUnit,
                Value<bool> active = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepositRulesCompanion.insert(
                id: id,
                storeId: storeId,
                variantId: variantId,
                containerLabel: containerLabel,
                depositCentavos: depositCentavos,
                containersPerUnit: containersPerUnit,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DepositRulesTable, DepositRuleRow>(table),
                  $$DepositRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$DepositRulesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$DepositRulesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$DepositRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DepositRulesTable,
      DepositRuleRow,
      $$DepositRulesTableFilterComposer,
      $$DepositRulesTableOrderingComposer,
      $$DepositRulesTableAnnotationComposer,
      $$DepositRulesTableCreateCompanionBuilder,
      $$DepositRulesTableUpdateCompanionBuilder,
      (DepositRuleRow, $$DepositRulesTableReferences),
      DepositRuleRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String id,
  required String storeId,
  required String variantId,
  required int sortOrder,
  required int createdAtUtc,
  required int updatedAtUtc,
  required int version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> variantId,
  Value<int> sortOrder,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$FavoritesTableReferences
    extends BaseReferences<_$AppDatabase, $FavoritesTable, Favorite> {
  $$FavoritesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('favorites__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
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

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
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

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, $$FavoritesTableReferences),
          Favorite,
          PrefetchHooks Function({bool storeId})
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                id: id,
                storeId: storeId,
                variantId: variantId,
                sortOrder: sortOrder,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String variantId,
                required int sortOrder,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                id: id,
                storeId: storeId,
                variantId: variantId,
                sortOrder: sortOrder,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  $$FavoritesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$FavoritesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$FavoritesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, $$FavoritesTableReferences),
      Favorite,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$FinancialServicesTableCreateCompanionBuilder =
    FinancialServicesCompanion Function({
      required String id,
      required String storeId,
      required String providerLabel,
      required String direction,
      required String feeCollection,
      Value<String> currency,
      Value<bool> active,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$FinancialServicesTableUpdateCompanionBuilder =
    FinancialServicesCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> providerLabel,
      Value<String> direction,
      Value<String> feeCollection,
      Value<String> currency,
      Value<bool> active,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$FinancialServicesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FinancialServicesTable,
          FinancialService
        > {
  $$FinancialServicesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('financial_services__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FinancialServicesTableFilterComposer
    extends Composer<_$AppDatabase, $FinancialServicesTable> {
  $$FinancialServicesTableFilterComposer({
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

  ColumnFilters<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeCollection => $composableBuilder(
    column: $table.feeCollection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialServicesTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancialServicesTable> {
  $$FinancialServicesTableOrderingComposer({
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

  ColumnOrderings<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeCollection => $composableBuilder(
    column: $table.feeCollection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialServicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancialServicesTable> {
  $$FinancialServicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get providerLabel => $composableBuilder(
    column: $table.providerLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get feeCollection => $composableBuilder(
    column: $table.feeCollection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialServicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinancialServicesTable,
          FinancialService,
          $$FinancialServicesTableFilterComposer,
          $$FinancialServicesTableOrderingComposer,
          $$FinancialServicesTableAnnotationComposer,
          $$FinancialServicesTableCreateCompanionBuilder,
          $$FinancialServicesTableUpdateCompanionBuilder,
          (FinancialService, $$FinancialServicesTableReferences),
          FinancialService,
          PrefetchHooks Function({bool storeId})
        > {
  $$FinancialServicesTableTableManager(
    _$AppDatabase db,
    $FinancialServicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialServicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialServicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialServicesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> providerLabel = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> feeCollection = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialServicesCompanion(
                id: id,
                storeId: storeId,
                providerLabel: providerLabel,
                direction: direction,
                feeCollection: feeCollection,
                currency: currency,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String providerLabel,
                required String direction,
                required String feeCollection,
                Value<String> currency = const Value.absent(),
                Value<bool> active = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialServicesCompanion.insert(
                id: id,
                storeId: storeId,
                providerLabel: providerLabel,
                direction: direction,
                feeCollection: feeCollection,
                currency: currency,
                active: active,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancialServicesTable, FinancialService>(table),
                  $$FinancialServicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$FinancialServicesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$FinancialServicesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FinancialServicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinancialServicesTable,
      FinancialService,
      $$FinancialServicesTableFilterComposer,
      $$FinancialServicesTableOrderingComposer,
      $$FinancialServicesTableAnnotationComposer,
      $$FinancialServicesTableCreateCompanionBuilder,
      $$FinancialServicesTableUpdateCompanionBuilder,
      (FinancialService, $$FinancialServicesTableReferences),
      FinancialService,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$FeeTiersTableCreateCompanionBuilder = FeeTiersCompanion Function({
  required String id,
  required String storeId,
  required String serviceId,
  required int lowerCentavos,
  Value<int?> upperCentavos,
  required String feeMode,
  Value<int?> fixedCentavos,
  Value<int?> percentBps,
  Value<int?> minFeeCentavos,
  Value<int?> maxFeeCentavos,
  required int createdAtUtc,
  required int updatedAtUtc,
  required int version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$FeeTiersTableUpdateCompanionBuilder = FeeTiersCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> serviceId,
  Value<int> lowerCentavos,
  Value<int?> upperCentavos,
  Value<String> feeMode,
  Value<int?> fixedCentavos,
  Value<int?> percentBps,
  Value<int?> minFeeCentavos,
  Value<int?> maxFeeCentavos,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> version,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$FeeTiersTableReferences
    extends BaseReferences<_$AppDatabase, $FeeTiersTable, FeeTierRow> {
  $$FeeTiersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('fee_tiers__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FeeTiersTableFilterComposer
    extends Composer<_$AppDatabase, $FeeTiersTable> {
  $$FeeTiersTableFilterComposer({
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

  ColumnFilters<String> get serviceId => $composableBuilder(
    column: $table.serviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowerCentavos => $composableBuilder(
    column: $table.lowerCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upperCentavos => $composableBuilder(
    column: $table.upperCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeMode => $composableBuilder(
    column: $table.feeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedCentavos => $composableBuilder(
    column: $table.fixedCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentBps => $composableBuilder(
    column: $table.percentBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minFeeCentavos => $composableBuilder(
    column: $table.minFeeCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxFeeCentavos => $composableBuilder(
    column: $table.maxFeeCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeeTiersTableOrderingComposer
    extends Composer<_$AppDatabase, $FeeTiersTable> {
  $$FeeTiersTableOrderingComposer({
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

  ColumnOrderings<String> get serviceId => $composableBuilder(
    column: $table.serviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowerCentavos => $composableBuilder(
    column: $table.lowerCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upperCentavos => $composableBuilder(
    column: $table.upperCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeMode => $composableBuilder(
    column: $table.feeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedCentavos => $composableBuilder(
    column: $table.fixedCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentBps => $composableBuilder(
    column: $table.percentBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minFeeCentavos => $composableBuilder(
    column: $table.minFeeCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxFeeCentavos => $composableBuilder(
    column: $table.maxFeeCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeeTiersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeeTiersTable> {
  $$FeeTiersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serviceId =>
      $composableBuilder(column: $table.serviceId, builder: (column) => column);

  GeneratedColumn<int> get lowerCentavos => $composableBuilder(
    column: $table.lowerCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get upperCentavos => $composableBuilder(
    column: $table.upperCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feeMode =>
      $composableBuilder(column: $table.feeMode, builder: (column) => column);

  GeneratedColumn<int> get fixedCentavos => $composableBuilder(
    column: $table.fixedCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get percentBps => $composableBuilder(
    column: $table.percentBps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minFeeCentavos => $composableBuilder(
    column: $table.minFeeCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxFeeCentavos => $composableBuilder(
    column: $table.maxFeeCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FeeTiersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeeTiersTable,
          FeeTierRow,
          $$FeeTiersTableFilterComposer,
          $$FeeTiersTableOrderingComposer,
          $$FeeTiersTableAnnotationComposer,
          $$FeeTiersTableCreateCompanionBuilder,
          $$FeeTiersTableUpdateCompanionBuilder,
          (FeeTierRow, $$FeeTiersTableReferences),
          FeeTierRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$FeeTiersTableTableManager(_$AppDatabase db, $FeeTiersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeeTiersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeeTiersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeeTiersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> serviceId = const Value.absent(),
                Value<int> lowerCentavos = const Value.absent(),
                Value<int?> upperCentavos = const Value.absent(),
                Value<String> feeMode = const Value.absent(),
                Value<int?> fixedCentavos = const Value.absent(),
                Value<int?> percentBps = const Value.absent(),
                Value<int?> minFeeCentavos = const Value.absent(),
                Value<int?> maxFeeCentavos = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeeTiersCompanion(
                id: id,
                storeId: storeId,
                serviceId: serviceId,
                lowerCentavos: lowerCentavos,
                upperCentavos: upperCentavos,
                feeMode: feeMode,
                fixedCentavos: fixedCentavos,
                percentBps: percentBps,
                minFeeCentavos: minFeeCentavos,
                maxFeeCentavos: maxFeeCentavos,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String serviceId,
                required int lowerCentavos,
                Value<int?> upperCentavos = const Value.absent(),
                required String feeMode,
                Value<int?> fixedCentavos = const Value.absent(),
                Value<int?> percentBps = const Value.absent(),
                Value<int?> minFeeCentavos = const Value.absent(),
                Value<int?> maxFeeCentavos = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeeTiersCompanion.insert(
                id: id,
                storeId: storeId,
                serviceId: serviceId,
                lowerCentavos: lowerCentavos,
                upperCentavos: upperCentavos,
                feeMode: feeMode,
                fixedCentavos: fixedCentavos,
                percentBps: percentBps,
                minFeeCentavos: minFeeCentavos,
                maxFeeCentavos: maxFeeCentavos,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FeeTiersTable, FeeTierRow>(table),
                  $$FeeTiersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$FeeTiersTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$FeeTiersTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$FeeTiersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeeTiersTable,
      FeeTierRow,
      $$FeeTiersTableFilterComposer,
      $$FeeTiersTableOrderingComposer,
      $$FeeTiersTableAnnotationComposer,
      $$FeeTiersTableCreateCompanionBuilder,
      $$FeeTiersTableUpdateCompanionBuilder,
      (FeeTierRow, $$FeeTiersTableReferences),
      FeeTierRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryItemsTableCreateCompanionBuilder =
    InventoryItemsCompanion Function({
      required String id,
      required String storeId,
      required String itemKind,
      Value<String?> productId,
      Value<String?> label,
      required String dimension,
      Value<int> reorderThreshold,
      Value<bool> active,
      Value<int?> initializedAtUtc,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$InventoryItemsTableUpdateCompanionBuilder =
    InventoryItemsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> itemKind,
      Value<String?> productId,
      Value<String?> label,
      Value<String> dimension,
      Value<int> reorderThreshold,
      Value<bool> active,
      Value<int?> initializedAtUtc,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$InventoryItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InventoryItemsTable, InventoryItemRow> {
  $$InventoryItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_items__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableFilterComposer({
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

  ColumnFilters<String> get itemKind => $composableBuilder(
    column: $table.itemKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reorderThreshold => $composableBuilder(
    column: $table.reorderThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initializedAtUtc => $composableBuilder(
    column: $table.initializedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableOrderingComposer({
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

  ColumnOrderings<String> get itemKind => $composableBuilder(
    column: $table.itemKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimension => $composableBuilder(
    column: $table.dimension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reorderThreshold => $composableBuilder(
    column: $table.reorderThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initializedAtUtc => $composableBuilder(
    column: $table.initializedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryItemsTable> {
  $$InventoryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemKind =>
      $composableBuilder(column: $table.itemKind, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get dimension =>
      $composableBuilder(column: $table.dimension, builder: (column) => column);

  GeneratedColumn<int> get reorderThreshold => $composableBuilder(
    column: $table.reorderThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get initializedAtUtc => $composableBuilder(
    column: $table.initializedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryItemsTable,
          InventoryItemRow,
          $$InventoryItemsTableFilterComposer,
          $$InventoryItemsTableOrderingComposer,
          $$InventoryItemsTableAnnotationComposer,
          $$InventoryItemsTableCreateCompanionBuilder,
          $$InventoryItemsTableUpdateCompanionBuilder,
          (InventoryItemRow, $$InventoryItemsTableReferences),
          InventoryItemRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryItemsTableTableManager(
    _$AppDatabase db,
    $InventoryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> itemKind = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String> dimension = const Value.absent(),
                Value<int> reorderThreshold = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int?> initializedAtUtc = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryItemsCompanion(
                id: id,
                storeId: storeId,
                itemKind: itemKind,
                productId: productId,
                label: label,
                dimension: dimension,
                reorderThreshold: reorderThreshold,
                active: active,
                initializedAtUtc: initializedAtUtc,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String itemKind,
                Value<String?> productId = const Value.absent(),
                Value<String?> label = const Value.absent(),
                required String dimension,
                Value<int> reorderThreshold = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int?> initializedAtUtc = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryItemsCompanion.insert(
                id: id,
                storeId: storeId,
                itemKind: itemKind,
                productId: productId,
                label: label,
                dimension: dimension,
                reorderThreshold: reorderThreshold,
                active: active,
                initializedAtUtc: initializedAtUtc,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryItemsTable, InventoryItemRow>(table),
                  $$InventoryItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventoryItemsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventoryItemsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryItemsTable,
      InventoryItemRow,
      $$InventoryItemsTableFilterComposer,
      $$InventoryItemsTableOrderingComposer,
      $$InventoryItemsTableAnnotationComposer,
      $$InventoryItemsTableCreateCompanionBuilder,
      $$InventoryItemsTableUpdateCompanionBuilder,
      (InventoryItemRow, $$InventoryItemsTableReferences),
      InventoryItemRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryVariantMapsTableCreateCompanionBuilder =
    InventoryVariantMapsCompanion Function({
      required String id,
      required String storeId,
      required String variantId,
      required String itemId,
      required int quantityPerUnit,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$InventoryVariantMapsTableUpdateCompanionBuilder =
    InventoryVariantMapsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> variantId,
      Value<String> itemId,
      Value<int> quantityPerUnit,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$InventoryVariantMapsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryVariantMapsTable,
          InventoryVariantMapRow
        > {
  $$InventoryVariantMapsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_variant_maps__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryVariantMapsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryVariantMapsTable> {
  $$InventoryVariantMapsTableFilterComposer({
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

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryVariantMapsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryVariantMapsTable> {
  $$InventoryVariantMapsTableOrderingComposer({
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

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryVariantMapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryVariantMapsTable> {
  $$InventoryVariantMapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryVariantMapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryVariantMapsTable,
          InventoryVariantMapRow,
          $$InventoryVariantMapsTableFilterComposer,
          $$InventoryVariantMapsTableOrderingComposer,
          $$InventoryVariantMapsTableAnnotationComposer,
          $$InventoryVariantMapsTableCreateCompanionBuilder,
          $$InventoryVariantMapsTableUpdateCompanionBuilder,
          (InventoryVariantMapRow, $$InventoryVariantMapsTableReferences),
          InventoryVariantMapRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryVariantMapsTableTableManager(
    _$AppDatabase db,
    $InventoryVariantMapsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryVariantMapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryVariantMapsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InventoryVariantMapsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> quantityPerUnit = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryVariantMapsCompanion(
                id: id,
                storeId: storeId,
                variantId: variantId,
                itemId: itemId,
                quantityPerUnit: quantityPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String variantId,
                required String itemId,
                required int quantityPerUnit,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryVariantMapsCompanion.insert(
                id: id,
                storeId: storeId,
                variantId: variantId,
                itemId: itemId,
                quantityPerUnit: quantityPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $InventoryVariantMapsTable,
                    InventoryVariantMapRow
                  >(table),
                  $$InventoryVariantMapsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventoryVariantMapsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventoryVariantMapsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventoryVariantMapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryVariantMapsTable,
      InventoryVariantMapRow,
      $$InventoryVariantMapsTableFilterComposer,
      $$InventoryVariantMapsTableOrderingComposer,
      $$InventoryVariantMapsTableAnnotationComposer,
      $$InventoryVariantMapsTableCreateCompanionBuilder,
      $$InventoryVariantMapsTableUpdateCompanionBuilder,
      (InventoryVariantMapRow, $$InventoryVariantMapsTableReferences),
      InventoryVariantMapRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryBalancesTableCreateCompanionBuilder =
    InventoryBalancesCompanion Function({
      required String itemId,
      required String storeId,
      required int quantity,
      required int unknownCostQuantity,
      required int valueCentavos,
      Value<int> lastSequence,
      required int updatedAtUtc,
      required int version,
      Value<int> rowid,
    });
typedef $$InventoryBalancesTableUpdateCompanionBuilder =
    InventoryBalancesCompanion Function({
      Value<String> itemId,
      Value<String> storeId,
      Value<int> quantity,
      Value<int> unknownCostQuantity,
      Value<int> valueCentavos,
      Value<int> lastSequence,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int> rowid,
    });

final class $$InventoryBalancesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryBalancesTable,
          InventoryBalanceRow
        > {
  $$InventoryBalancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_balances__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryBalancesTable> {
  $$InventoryBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unknownCostQuantity => $composableBuilder(
    column: $table.unknownCostQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCentavos => $composableBuilder(
    column: $table.valueCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryBalancesTable> {
  $$InventoryBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unknownCostQuantity => $composableBuilder(
    column: $table.unknownCostQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCentavos => $composableBuilder(
    column: $table.valueCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryBalancesTable> {
  $$InventoryBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get unknownCostQuantity => $composableBuilder(
    column: $table.unknownCostQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valueCentavos => $composableBuilder(
    column: $table.valueCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSequence => $composableBuilder(
    column: $table.lastSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryBalancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryBalancesTable,
          InventoryBalanceRow,
          $$InventoryBalancesTableFilterComposer,
          $$InventoryBalancesTableOrderingComposer,
          $$InventoryBalancesTableAnnotationComposer,
          $$InventoryBalancesTableCreateCompanionBuilder,
          $$InventoryBalancesTableUpdateCompanionBuilder,
          (InventoryBalanceRow, $$InventoryBalancesTableReferences),
          InventoryBalanceRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryBalancesTableTableManager(
    _$AppDatabase db,
    $InventoryBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryBalancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryBalancesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> unknownCostQuantity = const Value.absent(),
                Value<int> valueCentavos = const Value.absent(),
                Value<int> lastSequence = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryBalancesCompanion(
                itemId: itemId,
                storeId: storeId,
                quantity: quantity,
                unknownCostQuantity: unknownCostQuantity,
                valueCentavos: valueCentavos,
                lastSequence: lastSequence,
                updatedAtUtc: updatedAtUtc,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String storeId,
                required int quantity,
                required int unknownCostQuantity,
                required int valueCentavos,
                Value<int> lastSequence = const Value.absent(),
                required int updatedAtUtc,
                required int version,
                Value<int> rowid = const Value.absent(),
              }) => InventoryBalancesCompanion.insert(
                itemId: itemId,
                storeId: storeId,
                quantity: quantity,
                unknownCostQuantity: unknownCostQuantity,
                valueCentavos: valueCentavos,
                lastSequence: lastSequence,
                updatedAtUtc: updatedAtUtc,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryBalancesTable, InventoryBalanceRow>(
                    table,
                  ),
                  $$InventoryBalancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventoryBalancesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventoryBalancesTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventoryBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryBalancesTable,
      InventoryBalanceRow,
      $$InventoryBalancesTableFilterComposer,
      $$InventoryBalancesTableOrderingComposer,
      $$InventoryBalancesTableAnnotationComposer,
      $$InventoryBalancesTableCreateCompanionBuilder,
      $$InventoryBalancesTableUpdateCompanionBuilder,
      (InventoryBalanceRow, $$InventoryBalancesTableReferences),
      InventoryBalanceRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryDocumentsTableCreateCompanionBuilder =
    InventoryDocumentsCompanion Function({
      required String id,
      required String storeId,
      required String deviceId,
      required String operationId,
      required String payloadHash,
      required String docType,
      Value<String?> reason,
      Value<String?> reference,
      Value<String?> notes,
      Value<String?> businessDate,
      Value<int?> wasteQuantity,
      Value<int?> wasteValueCentavos,
      Value<String?> reversesDocumentId,
      required int sequence,
      required int postedAtUtc,
      Value<int> rowid,
    });
typedef $$InventoryDocumentsTableUpdateCompanionBuilder =
    InventoryDocumentsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> deviceId,
      Value<String> operationId,
      Value<String> payloadHash,
      Value<String> docType,
      Value<String?> reason,
      Value<String?> reference,
      Value<String?> notes,
      Value<String?> businessDate,
      Value<int?> wasteQuantity,
      Value<int?> wasteValueCentavos,
      Value<String?> reversesDocumentId,
      Value<int> sequence,
      Value<int> postedAtUtc,
      Value<int> rowid,
    });

final class $$InventoryDocumentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryDocumentsTable,
          InventoryDocumentRow
        > {
  $$InventoryDocumentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_documents__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryDocumentsTable> {
  $$InventoryDocumentsTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docType => $composableBuilder(
    column: $table.docType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wasteValueCentavos => $composableBuilder(
    column: $table.wasteValueCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversesDocumentId => $composableBuilder(
    column: $table.reversesDocumentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryDocumentsTable> {
  $$InventoryDocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docType => $composableBuilder(
    column: $table.docType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wasteValueCentavos => $composableBuilder(
    column: $table.wasteValueCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversesDocumentId => $composableBuilder(
    column: $table.reversesDocumentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryDocumentsTable> {
  $$InventoryDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get docType =>
      $composableBuilder(column: $table.docType, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
    column: $table.businessDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wasteQuantity => $composableBuilder(
    column: $table.wasteQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wasteValueCentavos => $composableBuilder(
    column: $table.wasteValueCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reversesDocumentId => $composableBuilder(
    column: $table.reversesDocumentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryDocumentsTable,
          InventoryDocumentRow,
          $$InventoryDocumentsTableFilterComposer,
          $$InventoryDocumentsTableOrderingComposer,
          $$InventoryDocumentsTableAnnotationComposer,
          $$InventoryDocumentsTableCreateCompanionBuilder,
          $$InventoryDocumentsTableUpdateCompanionBuilder,
          (InventoryDocumentRow, $$InventoryDocumentsTableReferences),
          InventoryDocumentRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryDocumentsTableTableManager(
    _$AppDatabase db,
    $InventoryDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryDocumentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<String> docType = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> businessDate = const Value.absent(),
                Value<int?> wasteQuantity = const Value.absent(),
                Value<int?> wasteValueCentavos = const Value.absent(),
                Value<String?> reversesDocumentId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> postedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryDocumentsCompanion(
                id: id,
                storeId: storeId,
                deviceId: deviceId,
                operationId: operationId,
                payloadHash: payloadHash,
                docType: docType,
                reason: reason,
                reference: reference,
                notes: notes,
                businessDate: businessDate,
                wasteQuantity: wasteQuantity,
                wasteValueCentavos: wasteValueCentavos,
                reversesDocumentId: reversesDocumentId,
                sequence: sequence,
                postedAtUtc: postedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String deviceId,
                required String operationId,
                required String payloadHash,
                required String docType,
                Value<String?> reason = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> businessDate = const Value.absent(),
                Value<int?> wasteQuantity = const Value.absent(),
                Value<int?> wasteValueCentavos = const Value.absent(),
                Value<String?> reversesDocumentId = const Value.absent(),
                required int sequence,
                required int postedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => InventoryDocumentsCompanion.insert(
                id: id,
                storeId: storeId,
                deviceId: deviceId,
                operationId: operationId,
                payloadHash: payloadHash,
                docType: docType,
                reason: reason,
                reference: reference,
                notes: notes,
                businessDate: businessDate,
                wasteQuantity: wasteQuantity,
                wasteValueCentavos: wasteValueCentavos,
                reversesDocumentId: reversesDocumentId,
                sequence: sequence,
                postedAtUtc: postedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryDocumentsTable, InventoryDocumentRow>(
                    table,
                  ),
                  $$InventoryDocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventoryDocumentsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventoryDocumentsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventoryDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryDocumentsTable,
      InventoryDocumentRow,
      $$InventoryDocumentsTableFilterComposer,
      $$InventoryDocumentsTableOrderingComposer,
      $$InventoryDocumentsTableAnnotationComposer,
      $$InventoryDocumentsTableCreateCompanionBuilder,
      $$InventoryDocumentsTableUpdateCompanionBuilder,
      (InventoryDocumentRow, $$InventoryDocumentsTableReferences),
      InventoryDocumentRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryMovementsTableCreateCompanionBuilder =
    InventoryMovementsCompanion Function({
      required String id,
      required String storeId,
      required String documentId,
      required String itemId,
      required int lineNo,
      required int quantityDelta,
      required int unknownCostDelta,
      required int valueDelta,
      Value<String?> variantId,
      Value<int?> sourcePerUnit,
      required int quantityAfter,
      required int unknownAfter,
      required int valueAfter,
      required int sequence,
      required int postedAtUtc,
      Value<int> rowid,
    });
typedef $$InventoryMovementsTableUpdateCompanionBuilder =
    InventoryMovementsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> documentId,
      Value<String> itemId,
      Value<int> lineNo,
      Value<int> quantityDelta,
      Value<int> unknownCostDelta,
      Value<int> valueDelta,
      Value<String?> variantId,
      Value<int?> sourcePerUnit,
      Value<int> quantityAfter,
      Value<int> unknownAfter,
      Value<int> valueAfter,
      Value<int> sequence,
      Value<int> postedAtUtc,
      Value<int> rowid,
    });

final class $$InventoryMovementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovementRow
        > {
  $$InventoryMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_movements__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableFilterComposer({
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

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unknownCostDelta => $composableBuilder(
    column: $table.unknownCostDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourcePerUnit => $composableBuilder(
    column: $table.sourcePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityAfter => $composableBuilder(
    column: $table.quantityAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unknownAfter => $composableBuilder(
    column: $table.unknownAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueAfter => $composableBuilder(
    column: $table.valueAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unknownCostDelta => $composableBuilder(
    column: $table.unknownCostDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourcePerUnit => $composableBuilder(
    column: $table.sourcePerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityAfter => $composableBuilder(
    column: $table.quantityAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unknownAfter => $composableBuilder(
    column: $table.unknownAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueAfter => $composableBuilder(
    column: $table.valueAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryMovementsTable> {
  $$InventoryMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unknownCostDelta => $composableBuilder(
    column: $table.unknownCostDelta,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valueDelta => $composableBuilder(
    column: $table.valueDelta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<int> get sourcePerUnit => $composableBuilder(
    column: $table.sourcePerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityAfter => $composableBuilder(
    column: $table.quantityAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unknownAfter => $composableBuilder(
    column: $table.unknownAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get valueAfter => $composableBuilder(
    column: $table.valueAfter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryMovementsTable,
          InventoryMovementRow,
          $$InventoryMovementsTableFilterComposer,
          $$InventoryMovementsTableOrderingComposer,
          $$InventoryMovementsTableAnnotationComposer,
          $$InventoryMovementsTableCreateCompanionBuilder,
          $$InventoryMovementsTableUpdateCompanionBuilder,
          (InventoryMovementRow, $$InventoryMovementsTableReferences),
          InventoryMovementRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryMovementsTableTableManager(
    _$AppDatabase db,
    $InventoryMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventoryMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InventoryMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<int> quantityDelta = const Value.absent(),
                Value<int> unknownCostDelta = const Value.absent(),
                Value<int> valueDelta = const Value.absent(),
                Value<String?> variantId = const Value.absent(),
                Value<int?> sourcePerUnit = const Value.absent(),
                Value<int> quantityAfter = const Value.absent(),
                Value<int> unknownAfter = const Value.absent(),
                Value<int> valueAfter = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int> postedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion(
                id: id,
                storeId: storeId,
                documentId: documentId,
                itemId: itemId,
                lineNo: lineNo,
                quantityDelta: quantityDelta,
                unknownCostDelta: unknownCostDelta,
                valueDelta: valueDelta,
                variantId: variantId,
                sourcePerUnit: sourcePerUnit,
                quantityAfter: quantityAfter,
                unknownAfter: unknownAfter,
                valueAfter: valueAfter,
                sequence: sequence,
                postedAtUtc: postedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String documentId,
                required String itemId,
                required int lineNo,
                required int quantityDelta,
                required int unknownCostDelta,
                required int valueDelta,
                Value<String?> variantId = const Value.absent(),
                Value<int?> sourcePerUnit = const Value.absent(),
                required int quantityAfter,
                required int unknownAfter,
                required int valueAfter,
                required int sequence,
                required int postedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => InventoryMovementsCompanion.insert(
                id: id,
                storeId: storeId,
                documentId: documentId,
                itemId: itemId,
                lineNo: lineNo,
                quantityDelta: quantityDelta,
                unknownCostDelta: unknownCostDelta,
                valueDelta: valueDelta,
                variantId: variantId,
                sourcePerUnit: sourcePerUnit,
                quantityAfter: quantityAfter,
                unknownAfter: unknownAfter,
                valueAfter: valueAfter,
                sequence: sequence,
                postedAtUtc: postedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InventoryMovementsTable, InventoryMovementRow>(
                    table,
                  ),
                  $$InventoryMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventoryMovementsTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventoryMovementsTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventoryMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryMovementsTable,
      InventoryMovementRow,
      $$InventoryMovementsTableFilterComposer,
      $$InventoryMovementsTableOrderingComposer,
      $$InventoryMovementsTableAnnotationComposer,
      $$InventoryMovementsTableCreateCompanionBuilder,
      $$InventoryMovementsTableUpdateCompanionBuilder,
      (InventoryMovementRow, $$InventoryMovementsTableReferences),
      InventoryMovementRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventoryContainerLinksTableCreateCompanionBuilder =
    InventoryContainerLinksCompanion Function({
      required String id,
      required String storeId,
      required String containerItemId,
      required String variantId,
      required int containersPerUnit,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$InventoryContainerLinksTableUpdateCompanionBuilder =
    InventoryContainerLinksCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> containerItemId,
      Value<String> variantId,
      Value<int> containersPerUnit,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$InventoryContainerLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventoryContainerLinksTable,
          InventoryContainerLinkRow
        > {
  $$InventoryContainerLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_container_links__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventoryContainerLinksTableFilterComposer
    extends Composer<_$AppDatabase, $InventoryContainerLinksTable> {
  $$InventoryContainerLinksTableFilterComposer({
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

  ColumnFilters<String> get containerItemId => $composableBuilder(
    column: $table.containerItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryContainerLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $InventoryContainerLinksTable> {
  $$InventoryContainerLinksTableOrderingComposer({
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

  ColumnOrderings<String> get containerItemId => $composableBuilder(
    column: $table.containerItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryContainerLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventoryContainerLinksTable> {
  $$InventoryContainerLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get containerItemId => $composableBuilder(
    column: $table.containerItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<int> get containersPerUnit => $composableBuilder(
    column: $table.containersPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventoryContainerLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventoryContainerLinksTable,
          InventoryContainerLinkRow,
          $$InventoryContainerLinksTableFilterComposer,
          $$InventoryContainerLinksTableOrderingComposer,
          $$InventoryContainerLinksTableAnnotationComposer,
          $$InventoryContainerLinksTableCreateCompanionBuilder,
          $$InventoryContainerLinksTableUpdateCompanionBuilder,
          (InventoryContainerLinkRow, $$InventoryContainerLinksTableReferences),
          InventoryContainerLinkRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventoryContainerLinksTableTableManager(
    _$AppDatabase db,
    $InventoryContainerLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventoryContainerLinksTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InventoryContainerLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InventoryContainerLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> containerItemId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<int> containersPerUnit = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryContainerLinksCompanion(
                id: id,
                storeId: storeId,
                containerItemId: containerItemId,
                variantId: variantId,
                containersPerUnit: containersPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String containerItemId,
                required String variantId,
                required int containersPerUnit,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventoryContainerLinksCompanion.insert(
                id: id,
                storeId: storeId,
                containerItemId: containerItemId,
                variantId: variantId,
                containersPerUnit: containersPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $InventoryContainerLinksTable,
                    InventoryContainerLinkRow
                  >(table),
                  $$InventoryContainerLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable:
                            $$InventoryContainerLinksTableReferences
                                ._storeIdTable(db),
                        referencedColumn:
                            $$InventoryContainerLinksTableReferences
                                ._storeIdTable(db)
                                .id,
                      ) as T;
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

typedef $$InventoryContainerLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventoryContainerLinksTable,
      InventoryContainerLinkRow,
      $$InventoryContainerLinksTableFilterComposer,
      $$InventoryContainerLinksTableOrderingComposer,
      $$InventoryContainerLinksTableAnnotationComposer,
      $$InventoryContainerLinksTableCreateCompanionBuilder,
      $$InventoryContainerLinksTableUpdateCompanionBuilder,
      (InventoryContainerLinkRow, $$InventoryContainerLinksTableReferences),
      InventoryContainerLinkRow,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$InventorySupplyLinksTableCreateCompanionBuilder =
    InventorySupplyLinksCompanion Function({
      required String id,
      required String storeId,
      required String variantId,
      required String itemId,
      required int quantityPerUnit,
      required int createdAtUtc,
      required int updatedAtUtc,
      required int version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$InventorySupplyLinksTableUpdateCompanionBuilder =
    InventorySupplyLinksCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> variantId,
      Value<String> itemId,
      Value<int> quantityPerUnit,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> version,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$InventorySupplyLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InventorySupplyLinksTable,
          InventorySupplyLinkRow
        > {
  $$InventorySupplyLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$AppDatabase db) =>
      db.stores.createAlias('inventory_supply_links__store_id__stores__id');

  $$StoresTableProcessedTableManager get storeId {
    final $_column = $_itemColumn<String>('store_id')!;

    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InventorySupplyLinksTableFilterComposer
    extends Composer<_$AppDatabase, $InventorySupplyLinksTable> {
  $$InventorySupplyLinksTableFilterComposer({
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

  ColumnFilters<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventorySupplyLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $InventorySupplyLinksTable> {
  $$InventorySupplyLinksTableOrderingComposer({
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

  ColumnOrderings<String> get variantId => $composableBuilder(
    column: $table.variantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventorySupplyLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $InventorySupplyLinksTable> {
  $$InventorySupplyLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantId =>
      $composableBuilder(column: $table.variantId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get quantityPerUnit => $composableBuilder(
    column: $table.quantityPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InventorySupplyLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InventorySupplyLinksTable,
          InventorySupplyLinkRow,
          $$InventorySupplyLinksTableFilterComposer,
          $$InventorySupplyLinksTableOrderingComposer,
          $$InventorySupplyLinksTableAnnotationComposer,
          $$InventorySupplyLinksTableCreateCompanionBuilder,
          $$InventorySupplyLinksTableUpdateCompanionBuilder,
          (InventorySupplyLinkRow, $$InventorySupplyLinksTableReferences),
          InventorySupplyLinkRow,
          PrefetchHooks Function({bool storeId})
        > {
  $$InventorySupplyLinksTableTableManager(
    _$AppDatabase db,
    $InventorySupplyLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InventorySupplyLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InventorySupplyLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InventorySupplyLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> variantId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> quantityPerUnit = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventorySupplyLinksCompanion(
                id: id,
                storeId: storeId,
                variantId: variantId,
                itemId: itemId,
                quantityPerUnit: quantityPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String variantId,
                required String itemId,
                required int quantityPerUnit,
                required int createdAtUtc,
                required int updatedAtUtc,
                required int version,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InventorySupplyLinksCompanion.insert(
                id: id,
                storeId: storeId,
                variantId: variantId,
                itemId: itemId,
                quantityPerUnit: quantityPerUnit,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                version: version,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $InventorySupplyLinksTable,
                    InventorySupplyLinkRow
                  >(table),
                  $$InventorySupplyLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$InventorySupplyLinksTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$InventorySupplyLinksTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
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

typedef $$InventorySupplyLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InventorySupplyLinksTable,
      InventorySupplyLinkRow,
      $$InventorySupplyLinksTableFilterComposer,
      $$InventorySupplyLinksTableOrderingComposer,
      $$InventorySupplyLinksTableAnnotationComposer,
      $$InventorySupplyLinksTableCreateCompanionBuilder,
      $$InventorySupplyLinksTableUpdateCompanionBuilder,
      (InventorySupplyLinkRow, $$InventorySupplyLinksTableReferences),
      InventorySupplyLinkRow,
      PrefetchHooks Function({bool storeId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductVariantsTableTableManager get productVariants =>
      $$ProductVariantsTableTableManager(_db, _db.productVariants);
  $$ProductPhotosTableTableManager get productPhotos =>
      $$ProductPhotosTableTableManager(_db, _db.productPhotos);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$UnitDefinitionsTableTableManager get unitDefinitions =>
      $$UnitDefinitionsTableTableManager(_db, _db.unitDefinitions);
  $$ServicePricingTableTableManager get servicePricing =>
      $$ServicePricingTableTableManager(_db, _db.servicePricing);
  $$AddonLinksTableTableManager get addonLinks =>
      $$AddonLinksTableTableManager(_db, _db.addonLinks);
  $$DepositRulesTableTableManager get depositRules =>
      $$DepositRulesTableTableManager(_db, _db.depositRules);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$FinancialServicesTableTableManager get financialServices =>
      $$FinancialServicesTableTableManager(_db, _db.financialServices);
  $$FeeTiersTableTableManager get feeTiers =>
      $$FeeTiersTableTableManager(_db, _db.feeTiers);
  $$InventoryItemsTableTableManager get inventoryItems =>
      $$InventoryItemsTableTableManager(_db, _db.inventoryItems);
  $$InventoryVariantMapsTableTableManager get inventoryVariantMaps =>
      $$InventoryVariantMapsTableTableManager(_db, _db.inventoryVariantMaps);
  $$InventoryBalancesTableTableManager get inventoryBalances =>
      $$InventoryBalancesTableTableManager(_db, _db.inventoryBalances);
  $$InventoryDocumentsTableTableManager get inventoryDocuments =>
      $$InventoryDocumentsTableTableManager(_db, _db.inventoryDocuments);
  $$InventoryMovementsTableTableManager get inventoryMovements =>
      $$InventoryMovementsTableTableManager(_db, _db.inventoryMovements);
  $$InventoryContainerLinksTableTableManager get inventoryContainerLinks =>
      $$InventoryContainerLinksTableTableManager(
        _db,
        _db.inventoryContainerLinks,
      );
  $$InventorySupplyLinksTableTableManager get inventorySupplyLinks =>
      $$InventorySupplyLinksTableTableManager(_db, _db.inventorySupplyLinks);
}
