// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $InstalledModulesTable extends InstalledModules
    with TableInfo<$InstalledModulesTable, InstalledModule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstalledModulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _enabledAtMeta = const VerificationMeta(
    'enabledAt',
  );
  @override
  late final GeneratedColumn<int> enabledAt = GeneratedColumn<int>(
    'enabled_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  @override
  List<GeneratedColumn> get $columns => [
    moduleId,
    enabled,
    sortOrder,
    configJson,
    enabledAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installed_modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstalledModule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    }
    if (data.containsKey('enabled_at')) {
      context.handle(
        _enabledAtMeta,
        enabledAt.isAcceptableOrUnknown(data['enabled_at']!, _enabledAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {moduleId};
  @override
  InstalledModule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstalledModule(
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      enabledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enabled_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InstalledModulesTable createAlias(String alias) {
    return $InstalledModulesTable(attachedDatabase, alias);
  }
}

class InstalledModule extends DataClass implements Insertable<InstalledModule> {
  final String moduleId;
  final bool enabled;
  final int sortOrder;
  final String configJson;
  final int? enabledAt;
  final int updatedAt;
  const InstalledModule({
    required this.moduleId,
    required this.enabled,
    required this.sortOrder,
    required this.configJson,
    this.enabledAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['module_id'] = Variable<String>(moduleId);
    map['enabled'] = Variable<bool>(enabled);
    map['sort_order'] = Variable<int>(sortOrder);
    map['config_json'] = Variable<String>(configJson);
    if (!nullToAbsent || enabledAt != null) {
      map['enabled_at'] = Variable<int>(enabledAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  InstalledModulesCompanion toCompanion(bool nullToAbsent) {
    return InstalledModulesCompanion(
      moduleId: Value(moduleId),
      enabled: Value(enabled),
      sortOrder: Value(sortOrder),
      configJson: Value(configJson),
      enabledAt: enabledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enabledAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InstalledModule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstalledModule(
      moduleId: serializer.fromJson<String>(json['moduleId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      configJson: serializer.fromJson<String>(json['configJson']),
      enabledAt: serializer.fromJson<int?>(json['enabledAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'moduleId': serializer.toJson<String>(moduleId),
      'enabled': serializer.toJson<bool>(enabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'configJson': serializer.toJson<String>(configJson),
      'enabledAt': serializer.toJson<int?>(enabledAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  InstalledModule copyWith({
    String? moduleId,
    bool? enabled,
    int? sortOrder,
    String? configJson,
    Value<int?> enabledAt = const Value.absent(),
    int? updatedAt,
  }) => InstalledModule(
    moduleId: moduleId ?? this.moduleId,
    enabled: enabled ?? this.enabled,
    sortOrder: sortOrder ?? this.sortOrder,
    configJson: configJson ?? this.configJson,
    enabledAt: enabledAt.present ? enabledAt.value : this.enabledAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InstalledModule copyWithCompanion(InstalledModulesCompanion data) {
    return InstalledModule(
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      enabledAt: data.enabledAt.present ? data.enabledAt.value : this.enabledAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstalledModule(')
          ..write('moduleId: $moduleId, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('configJson: $configJson, ')
          ..write('enabledAt: $enabledAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    moduleId,
    enabled,
    sortOrder,
    configJson,
    enabledAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstalledModule &&
          other.moduleId == this.moduleId &&
          other.enabled == this.enabled &&
          other.sortOrder == this.sortOrder &&
          other.configJson == this.configJson &&
          other.enabledAt == this.enabledAt &&
          other.updatedAt == this.updatedAt);
}

class InstalledModulesCompanion extends UpdateCompanion<InstalledModule> {
  final Value<String> moduleId;
  final Value<bool> enabled;
  final Value<int> sortOrder;
  final Value<String> configJson;
  final Value<int?> enabledAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const InstalledModulesCompanion({
    this.moduleId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.configJson = const Value.absent(),
    this.enabledAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstalledModulesCompanion.insert({
    required String moduleId,
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.configJson = const Value.absent(),
    this.enabledAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : moduleId = Value(moduleId);
  static Insertable<InstalledModule> custom({
    Expression<String>? moduleId,
    Expression<bool>? enabled,
    Expression<int>? sortOrder,
    Expression<String>? configJson,
    Expression<int>? enabledAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (moduleId != null) 'module_id': moduleId,
      if (enabled != null) 'enabled': enabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (configJson != null) 'config_json': configJson,
      if (enabledAt != null) 'enabled_at': enabledAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstalledModulesCompanion copyWith({
    Value<String>? moduleId,
    Value<bool>? enabled,
    Value<int>? sortOrder,
    Value<String>? configJson,
    Value<int?>? enabledAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return InstalledModulesCompanion(
      moduleId: moduleId ?? this.moduleId,
      enabled: enabled ?? this.enabled,
      sortOrder: sortOrder ?? this.sortOrder,
      configJson: configJson ?? this.configJson,
      enabledAt: enabledAt ?? this.enabledAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (enabledAt.present) {
      map['enabled_at'] = Variable<int>(enabledAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstalledModulesCompanion(')
          ..write('moduleId: $moduleId, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('configJson: $configJson, ')
          ..write('enabledAt: $enabledAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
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
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String valueJson;
  final int updatedAt;
  const AppSetting({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSetting copyWith({String? key, String? valueJson, int? updatedAt}) =>
      AppSetting(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String valueJson,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduledNotificationsIndexTable extends ScheduledNotificationsIndex
    with
        TableInfo<
          $ScheduledNotificationsIndexTable,
          ScheduledNotificationsIndexData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduledNotificationsIndexTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _osNotificationIdMeta = const VerificationMeta(
    'osNotificationId',
  );
  @override
  late final GeneratedColumn<int> osNotificationId = GeneratedColumn<int>(
    'os_notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moduleIdMeta = const VerificationMeta(
    'moduleId',
  );
  @override
  late final GeneratedColumn<String> moduleId = GeneratedColumn<String>(
    'module_id',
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
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledForMeta = const VerificationMeta(
    'scheduledFor',
  );
  @override
  late final GeneratedColumn<int> scheduledFor = GeneratedColumn<int>(
    'scheduled_for',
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
    defaultValue: const Constant('scheduled'),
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
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  @override
  List<GeneratedColumn> get $columns => [
    osNotificationId,
    moduleId,
    entityId,
    occurrenceKey,
    profile,
    scheduledFor,
    status,
    payloadJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduled_notifications_index';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduledNotificationsIndexData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('os_notification_id')) {
      context.handle(
        _osNotificationIdMeta,
        osNotificationId.isAcceptableOrUnknown(
          data['os_notification_id']!,
          _osNotificationIdMeta,
        ),
      );
    }
    if (data.containsKey('module_id')) {
      context.handle(
        _moduleIdMeta,
        moduleId.isAcceptableOrUnknown(data['module_id']!, _moduleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleIdMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceKeyMeta);
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    } else if (isInserting) {
      context.missing(_profileMeta);
    }
    if (data.containsKey('scheduled_for')) {
      context.handle(
        _scheduledForMeta,
        scheduledFor.isAcceptableOrUnknown(
          data['scheduled_for']!,
          _scheduledForMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledForMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {osNotificationId};
  @override
  ScheduledNotificationsIndexData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduledNotificationsIndexData(
      osNotificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}os_notification_id'],
      )!,
      moduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_id'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      scheduledFor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_for'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ScheduledNotificationsIndexTable createAlias(String alias) {
    return $ScheduledNotificationsIndexTable(attachedDatabase, alias);
  }
}

class ScheduledNotificationsIndexData extends DataClass
    implements Insertable<ScheduledNotificationsIndexData> {
  final int osNotificationId;
  final String moduleId;
  final String entityId;
  final String occurrenceKey;
  final String profile;
  final int scheduledFor;
  final String status;
  final String payloadJson;
  final int updatedAt;
  const ScheduledNotificationsIndexData({
    required this.osNotificationId,
    required this.moduleId,
    required this.entityId,
    required this.occurrenceKey,
    required this.profile,
    required this.scheduledFor,
    required this.status,
    required this.payloadJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['os_notification_id'] = Variable<int>(osNotificationId);
    map['module_id'] = Variable<String>(moduleId);
    map['entity_id'] = Variable<String>(entityId);
    map['occurrence_key'] = Variable<String>(occurrenceKey);
    map['profile'] = Variable<String>(profile);
    map['scheduled_for'] = Variable<int>(scheduledFor);
    map['status'] = Variable<String>(status);
    map['payload_json'] = Variable<String>(payloadJson);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ScheduledNotificationsIndexCompanion toCompanion(bool nullToAbsent) {
    return ScheduledNotificationsIndexCompanion(
      osNotificationId: Value(osNotificationId),
      moduleId: Value(moduleId),
      entityId: Value(entityId),
      occurrenceKey: Value(occurrenceKey),
      profile: Value(profile),
      scheduledFor: Value(scheduledFor),
      status: Value(status),
      payloadJson: Value(payloadJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScheduledNotificationsIndexData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduledNotificationsIndexData(
      osNotificationId: serializer.fromJson<int>(json['osNotificationId']),
      moduleId: serializer.fromJson<String>(json['moduleId']),
      entityId: serializer.fromJson<String>(json['entityId']),
      occurrenceKey: serializer.fromJson<String>(json['occurrenceKey']),
      profile: serializer.fromJson<String>(json['profile']),
      scheduledFor: serializer.fromJson<int>(json['scheduledFor']),
      status: serializer.fromJson<String>(json['status']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'osNotificationId': serializer.toJson<int>(osNotificationId),
      'moduleId': serializer.toJson<String>(moduleId),
      'entityId': serializer.toJson<String>(entityId),
      'occurrenceKey': serializer.toJson<String>(occurrenceKey),
      'profile': serializer.toJson<String>(profile),
      'scheduledFor': serializer.toJson<int>(scheduledFor),
      'status': serializer.toJson<String>(status),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ScheduledNotificationsIndexData copyWith({
    int? osNotificationId,
    String? moduleId,
    String? entityId,
    String? occurrenceKey,
    String? profile,
    int? scheduledFor,
    String? status,
    String? payloadJson,
    int? updatedAt,
  }) => ScheduledNotificationsIndexData(
    osNotificationId: osNotificationId ?? this.osNotificationId,
    moduleId: moduleId ?? this.moduleId,
    entityId: entityId ?? this.entityId,
    occurrenceKey: occurrenceKey ?? this.occurrenceKey,
    profile: profile ?? this.profile,
    scheduledFor: scheduledFor ?? this.scheduledFor,
    status: status ?? this.status,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ScheduledNotificationsIndexData copyWithCompanion(
    ScheduledNotificationsIndexCompanion data,
  ) {
    return ScheduledNotificationsIndexData(
      osNotificationId: data.osNotificationId.present
          ? data.osNotificationId.value
          : this.osNotificationId,
      moduleId: data.moduleId.present ? data.moduleId.value : this.moduleId,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
      profile: data.profile.present ? data.profile.value : this.profile,
      scheduledFor: data.scheduledFor.present
          ? data.scheduledFor.value
          : this.scheduledFor,
      status: data.status.present ? data.status.value : this.status,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledNotificationsIndexData(')
          ..write('osNotificationId: $osNotificationId, ')
          ..write('moduleId: $moduleId, ')
          ..write('entityId: $entityId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('profile: $profile, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    osNotificationId,
    moduleId,
    entityId,
    occurrenceKey,
    profile,
    scheduledFor,
    status,
    payloadJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduledNotificationsIndexData &&
          other.osNotificationId == this.osNotificationId &&
          other.moduleId == this.moduleId &&
          other.entityId == this.entityId &&
          other.occurrenceKey == this.occurrenceKey &&
          other.profile == this.profile &&
          other.scheduledFor == this.scheduledFor &&
          other.status == this.status &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt);
}

class ScheduledNotificationsIndexCompanion
    extends UpdateCompanion<ScheduledNotificationsIndexData> {
  final Value<int> osNotificationId;
  final Value<String> moduleId;
  final Value<String> entityId;
  final Value<String> occurrenceKey;
  final Value<String> profile;
  final Value<int> scheduledFor;
  final Value<String> status;
  final Value<String> payloadJson;
  final Value<int> updatedAt;
  const ScheduledNotificationsIndexCompanion({
    this.osNotificationId = const Value.absent(),
    this.moduleId = const Value.absent(),
    this.entityId = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.profile = const Value.absent(),
    this.scheduledFor = const Value.absent(),
    this.status = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ScheduledNotificationsIndexCompanion.insert({
    this.osNotificationId = const Value.absent(),
    required String moduleId,
    required String entityId,
    required String occurrenceKey,
    required String profile,
    required int scheduledFor,
    this.status = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : moduleId = Value(moduleId),
       entityId = Value(entityId),
       occurrenceKey = Value(occurrenceKey),
       profile = Value(profile),
       scheduledFor = Value(scheduledFor);
  static Insertable<ScheduledNotificationsIndexData> custom({
    Expression<int>? osNotificationId,
    Expression<String>? moduleId,
    Expression<String>? entityId,
    Expression<String>? occurrenceKey,
    Expression<String>? profile,
    Expression<int>? scheduledFor,
    Expression<String>? status,
    Expression<String>? payloadJson,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (osNotificationId != null) 'os_notification_id': osNotificationId,
      if (moduleId != null) 'module_id': moduleId,
      if (entityId != null) 'entity_id': entityId,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (profile != null) 'profile': profile,
      if (scheduledFor != null) 'scheduled_for': scheduledFor,
      if (status != null) 'status': status,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ScheduledNotificationsIndexCompanion copyWith({
    Value<int>? osNotificationId,
    Value<String>? moduleId,
    Value<String>? entityId,
    Value<String>? occurrenceKey,
    Value<String>? profile,
    Value<int>? scheduledFor,
    Value<String>? status,
    Value<String>? payloadJson,
    Value<int>? updatedAt,
  }) {
    return ScheduledNotificationsIndexCompanion(
      osNotificationId: osNotificationId ?? this.osNotificationId,
      moduleId: moduleId ?? this.moduleId,
      entityId: entityId ?? this.entityId,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      profile: profile ?? this.profile,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      status: status ?? this.status,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (osNotificationId.present) {
      map['os_notification_id'] = Variable<int>(osNotificationId.value);
    }
    if (moduleId.present) {
      map['module_id'] = Variable<String>(moduleId.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (scheduledFor.present) {
      map['scheduled_for'] = Variable<int>(scheduledFor.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledNotificationsIndexCompanion(')
          ..write('osNotificationId: $osNotificationId, ')
          ..write('moduleId: $moduleId, ')
          ..write('entityId: $entityId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('profile: $profile, ')
          ..write('scheduledFor: $scheduledFor, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, Medication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _dosageAmountMeta = const VerificationMeta(
    'dosageAmount',
  );
  @override
  late final GeneratedColumn<double> dosageAmount = GeneratedColumn<double>(
    'dosage_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosageUnitMeta = const VerificationMeta(
    'dosageUnit',
  );
  @override
  late final GeneratedColumn<String> dosageUnit = GeneratedColumn<String>(
    'dosage_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionMeta = const VerificationMeta(
    'instruction',
  );
  @override
  late final GeneratedColumn<String> instruction = GeneratedColumn<String>(
    'instruction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('free'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorTokenMeta = const VerificationMeta(
    'colorToken',
  );
  @override
  late final GeneratedColumn<String> colorToken = GeneratedColumn<String>(
    'color_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sage'),
  );
  static const VerificationMeta _stockEnabledMeta = const VerificationMeta(
    'stockEnabled',
  );
  @override
  late final GeneratedColumn<bool> stockEnabled = GeneratedColumn<bool>(
    'stock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stock_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _stockQuantityMeta = const VerificationMeta(
    'stockQuantity',
  );
  @override
  late final GeneratedColumn<double> stockQuantity = GeneratedColumn<double>(
    'stock_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stockLowThresholdMeta = const VerificationMeta(
    'stockLowThreshold',
  );
  @override
  late final GeneratedColumn<double> stockLowThreshold =
      GeneratedColumn<double>(
        'stock_low_threshold',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _stockAlertSentMeta = const VerificationMeta(
    'stockAlertSent',
  );
  @override
  late final GeneratedColumn<bool> stockAlertSent = GeneratedColumn<bool>(
    'stock_alert_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stock_alert_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    dosageAmount,
    dosageUnit,
    instruction,
    notes,
    colorToken,
    stockEnabled,
    stockQuantity,
    stockLowThreshold,
    stockAlertSent,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dosage_amount')) {
      context.handle(
        _dosageAmountMeta,
        dosageAmount.isAcceptableOrUnknown(
          data['dosage_amount']!,
          _dosageAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dosageAmountMeta);
    }
    if (data.containsKey('dosage_unit')) {
      context.handle(
        _dosageUnitMeta,
        dosageUnit.isAcceptableOrUnknown(data['dosage_unit']!, _dosageUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_dosageUnitMeta);
    }
    if (data.containsKey('instruction')) {
      context.handle(
        _instructionMeta,
        instruction.isAcceptableOrUnknown(
          data['instruction']!,
          _instructionMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('color_token')) {
      context.handle(
        _colorTokenMeta,
        colorToken.isAcceptableOrUnknown(data['color_token']!, _colorTokenMeta),
      );
    }
    if (data.containsKey('stock_enabled')) {
      context.handle(
        _stockEnabledMeta,
        stockEnabled.isAcceptableOrUnknown(
          data['stock_enabled']!,
          _stockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('stock_quantity')) {
      context.handle(
        _stockQuantityMeta,
        stockQuantity.isAcceptableOrUnknown(
          data['stock_quantity']!,
          _stockQuantityMeta,
        ),
      );
    }
    if (data.containsKey('stock_low_threshold')) {
      context.handle(
        _stockLowThresholdMeta,
        stockLowThreshold.isAcceptableOrUnknown(
          data['stock_low_threshold']!,
          _stockLowThresholdMeta,
        ),
      );
    }
    if (data.containsKey('stock_alert_sent')) {
      context.handle(
        _stockAlertSentMeta,
        stockAlertSent.isAcceptableOrUnknown(
          data['stock_alert_sent']!,
          _stockAlertSentMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dosageAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dosage_amount'],
      )!,
      dosageUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage_unit'],
      )!,
      instruction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instruction'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      colorToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_token'],
      )!,
      stockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stock_enabled'],
      )!,
      stockQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_quantity'],
      )!,
      stockLowThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_low_threshold'],
      )!,
      stockAlertSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stock_alert_sent'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }
}

class Medication extends DataClass implements Insertable<Medication> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String name;
  final double dosageAmount;

  /// Valores esperados: `mg`, `ml`, `drops`, `tablet`, `capsule`, `puff`, `other`.
  final String dosageUnit;

  /// Valores esperados: `fasting`, `with_food`, `free`.
  final String instruction;
  final String? notes;
  final String colorToken;
  final bool stockEnabled;
  final double stockQuantity;
  final double stockLowThreshold;
  final bool stockAlertSent;
  final bool active;
  const Medication({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.dosageAmount,
    required this.dosageUnit,
    required this.instruction,
    this.notes,
    required this.colorToken,
    required this.stockEnabled,
    required this.stockQuantity,
    required this.stockLowThreshold,
    required this.stockAlertSent,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['dosage_amount'] = Variable<double>(dosageAmount);
    map['dosage_unit'] = Variable<String>(dosageUnit);
    map['instruction'] = Variable<String>(instruction);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['color_token'] = Variable<String>(colorToken);
    map['stock_enabled'] = Variable<bool>(stockEnabled);
    map['stock_quantity'] = Variable<double>(stockQuantity);
    map['stock_low_threshold'] = Variable<double>(stockLowThreshold);
    map['stock_alert_sent'] = Variable<bool>(stockAlertSent);
    map['active'] = Variable<bool>(active);
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      dosageAmount: Value(dosageAmount),
      dosageUnit: Value(dosageUnit),
      instruction: Value(instruction),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      colorToken: Value(colorToken),
      stockEnabled: Value(stockEnabled),
      stockQuantity: Value(stockQuantity),
      stockLowThreshold: Value(stockLowThreshold),
      stockAlertSent: Value(stockAlertSent),
      active: Value(active),
    );
  }

  factory Medication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medication(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      dosageAmount: serializer.fromJson<double>(json['dosageAmount']),
      dosageUnit: serializer.fromJson<String>(json['dosageUnit']),
      instruction: serializer.fromJson<String>(json['instruction']),
      notes: serializer.fromJson<String?>(json['notes']),
      colorToken: serializer.fromJson<String>(json['colorToken']),
      stockEnabled: serializer.fromJson<bool>(json['stockEnabled']),
      stockQuantity: serializer.fromJson<double>(json['stockQuantity']),
      stockLowThreshold: serializer.fromJson<double>(json['stockLowThreshold']),
      stockAlertSent: serializer.fromJson<bool>(json['stockAlertSent']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'dosageAmount': serializer.toJson<double>(dosageAmount),
      'dosageUnit': serializer.toJson<String>(dosageUnit),
      'instruction': serializer.toJson<String>(instruction),
      'notes': serializer.toJson<String?>(notes),
      'colorToken': serializer.toJson<String>(colorToken),
      'stockEnabled': serializer.toJson<bool>(stockEnabled),
      'stockQuantity': serializer.toJson<double>(stockQuantity),
      'stockLowThreshold': serializer.toJson<double>(stockLowThreshold),
      'stockAlertSent': serializer.toJson<bool>(stockAlertSent),
      'active': serializer.toJson<bool>(active),
    };
  }

  Medication copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? name,
    double? dosageAmount,
    String? dosageUnit,
    String? instruction,
    Value<String?> notes = const Value.absent(),
    String? colorToken,
    bool? stockEnabled,
    double? stockQuantity,
    double? stockLowThreshold,
    bool? stockAlertSent,
    bool? active,
  }) => Medication(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    dosageAmount: dosageAmount ?? this.dosageAmount,
    dosageUnit: dosageUnit ?? this.dosageUnit,
    instruction: instruction ?? this.instruction,
    notes: notes.present ? notes.value : this.notes,
    colorToken: colorToken ?? this.colorToken,
    stockEnabled: stockEnabled ?? this.stockEnabled,
    stockQuantity: stockQuantity ?? this.stockQuantity,
    stockLowThreshold: stockLowThreshold ?? this.stockLowThreshold,
    stockAlertSent: stockAlertSent ?? this.stockAlertSent,
    active: active ?? this.active,
  );
  Medication copyWithCompanion(MedicationsCompanion data) {
    return Medication(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      dosageAmount: data.dosageAmount.present
          ? data.dosageAmount.value
          : this.dosageAmount,
      dosageUnit: data.dosageUnit.present
          ? data.dosageUnit.value
          : this.dosageUnit,
      instruction: data.instruction.present
          ? data.instruction.value
          : this.instruction,
      notes: data.notes.present ? data.notes.value : this.notes,
      colorToken: data.colorToken.present
          ? data.colorToken.value
          : this.colorToken,
      stockEnabled: data.stockEnabled.present
          ? data.stockEnabled.value
          : this.stockEnabled,
      stockQuantity: data.stockQuantity.present
          ? data.stockQuantity.value
          : this.stockQuantity,
      stockLowThreshold: data.stockLowThreshold.present
          ? data.stockLowThreshold.value
          : this.stockLowThreshold,
      stockAlertSent: data.stockAlertSent.present
          ? data.stockAlertSent.value
          : this.stockAlertSent,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medication(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('dosageAmount: $dosageAmount, ')
          ..write('dosageUnit: $dosageUnit, ')
          ..write('instruction: $instruction, ')
          ..write('notes: $notes, ')
          ..write('colorToken: $colorToken, ')
          ..write('stockEnabled: $stockEnabled, ')
          ..write('stockQuantity: $stockQuantity, ')
          ..write('stockLowThreshold: $stockLowThreshold, ')
          ..write('stockAlertSent: $stockAlertSent, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    dosageAmount,
    dosageUnit,
    instruction,
    notes,
    colorToken,
    stockEnabled,
    stockQuantity,
    stockLowThreshold,
    stockAlertSent,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medication &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.dosageAmount == this.dosageAmount &&
          other.dosageUnit == this.dosageUnit &&
          other.instruction == this.instruction &&
          other.notes == this.notes &&
          other.colorToken == this.colorToken &&
          other.stockEnabled == this.stockEnabled &&
          other.stockQuantity == this.stockQuantity &&
          other.stockLowThreshold == this.stockLowThreshold &&
          other.stockAlertSent == this.stockAlertSent &&
          other.active == this.active);
}

class MedicationsCompanion extends UpdateCompanion<Medication> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<double> dosageAmount;
  final Value<String> dosageUnit;
  final Value<String> instruction;
  final Value<String?> notes;
  final Value<String> colorToken;
  final Value<bool> stockEnabled;
  final Value<double> stockQuantity;
  final Value<double> stockLowThreshold;
  final Value<bool> stockAlertSent;
  final Value<bool> active;
  final Value<int> rowid;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.dosageAmount = const Value.absent(),
    this.dosageUnit = const Value.absent(),
    this.instruction = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorToken = const Value.absent(),
    this.stockEnabled = const Value.absent(),
    this.stockQuantity = const Value.absent(),
    this.stockLowThreshold = const Value.absent(),
    this.stockAlertSent = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required double dosageAmount,
    required String dosageUnit,
    this.instruction = const Value.absent(),
    this.notes = const Value.absent(),
    this.colorToken = const Value.absent(),
    this.stockEnabled = const Value.absent(),
    this.stockQuantity = const Value.absent(),
    this.stockLowThreshold = const Value.absent(),
    this.stockAlertSent = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       dosageAmount = Value(dosageAmount),
       dosageUnit = Value(dosageUnit);
  static Insertable<Medication> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<double>? dosageAmount,
    Expression<String>? dosageUnit,
    Expression<String>? instruction,
    Expression<String>? notes,
    Expression<String>? colorToken,
    Expression<bool>? stockEnabled,
    Expression<double>? stockQuantity,
    Expression<double>? stockLowThreshold,
    Expression<bool>? stockAlertSent,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (dosageAmount != null) 'dosage_amount': dosageAmount,
      if (dosageUnit != null) 'dosage_unit': dosageUnit,
      if (instruction != null) 'instruction': instruction,
      if (notes != null) 'notes': notes,
      if (colorToken != null) 'color_token': colorToken,
      if (stockEnabled != null) 'stock_enabled': stockEnabled,
      if (stockQuantity != null) 'stock_quantity': stockQuantity,
      if (stockLowThreshold != null) 'stock_low_threshold': stockLowThreshold,
      if (stockAlertSent != null) 'stock_alert_sent': stockAlertSent,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<double>? dosageAmount,
    Value<String>? dosageUnit,
    Value<String>? instruction,
    Value<String?>? notes,
    Value<String>? colorToken,
    Value<bool>? stockEnabled,
    Value<double>? stockQuantity,
    Value<double>? stockLowThreshold,
    Value<bool>? stockAlertSent,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return MedicationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      dosageAmount: dosageAmount ?? this.dosageAmount,
      dosageUnit: dosageUnit ?? this.dosageUnit,
      instruction: instruction ?? this.instruction,
      notes: notes ?? this.notes,
      colorToken: colorToken ?? this.colorToken,
      stockEnabled: stockEnabled ?? this.stockEnabled,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockLowThreshold: stockLowThreshold ?? this.stockLowThreshold,
      stockAlertSent: stockAlertSent ?? this.stockAlertSent,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dosageAmount.present) {
      map['dosage_amount'] = Variable<double>(dosageAmount.value);
    }
    if (dosageUnit.present) {
      map['dosage_unit'] = Variable<String>(dosageUnit.value);
    }
    if (instruction.present) {
      map['instruction'] = Variable<String>(instruction.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (colorToken.present) {
      map['color_token'] = Variable<String>(colorToken.value);
    }
    if (stockEnabled.present) {
      map['stock_enabled'] = Variable<bool>(stockEnabled.value);
    }
    if (stockQuantity.present) {
      map['stock_quantity'] = Variable<double>(stockQuantity.value);
    }
    if (stockLowThreshold.present) {
      map['stock_low_threshold'] = Variable<double>(stockLowThreshold.value);
    }
    if (stockAlertSent.present) {
      map['stock_alert_sent'] = Variable<bool>(stockAlertSent.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('dosageAmount: $dosageAmount, ')
          ..write('dosageUnit: $dosageUnit, ')
          ..write('instruction: $instruction, ')
          ..write('notes: $notes, ')
          ..write('colorToken: $colorToken, ')
          ..write('stockEnabled: $stockEnabled, ')
          ..write('stockQuantity: $stockQuantity, ')
          ..write('stockLowThreshold: $stockLowThreshold, ')
          ..write('stockAlertSent: $stockAlertSent, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationSchedulesTable extends MedicationSchedules
    with TableInfo<$MedicationSchedulesTable, MedicationSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _medicationIdMeta = const VerificationMeta(
    'medicationId',
  );
  @override
  late final GeneratedColumn<String> medicationId = GeneratedColumn<String>(
    'medication_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medications (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _scheduleKindMeta = const VerificationMeta(
    'scheduleKind',
  );
  @override
  late final GeneratedColumn<String> scheduleKind = GeneratedColumn<String>(
    'schedule_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timesJsonMeta = const VerificationMeta(
    'timesJson',
  );
  @override
  late final GeneratedColumn<String> timesJson = GeneratedColumn<String>(
    'times_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _intervalHoursMeta = const VerificationMeta(
    'intervalHours',
  );
  @override
  late final GeneratedColumn<int> intervalHours = GeneratedColumn<int>(
    'interval_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleDaysMeta = const VerificationMeta(
    'cycleDays',
  );
  @override
  late final GeneratedColumn<int> cycleDays = GeneratedColumn<int>(
    'cycle_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseQuantityMeta = const VerificationMeta(
    'doseQuantity',
  );
  @override
  late final GeneratedColumn<double> doseQuantity = GeneratedColumn<double>(
    'dose_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _notificationProfileMeta =
      const VerificationMeta('notificationProfile');
  @override
  late final GeneratedColumn<String> notificationProfile =
      GeneratedColumn<String>(
        'notification_profile',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('critical'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    medicationId,
    scheduleKind,
    timesJson,
    intervalHours,
    weekdaysMask,
    startDate,
    endDate,
    cycleDays,
    doseQuantity,
    notificationProfile,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('medication_id')) {
      context.handle(
        _medicationIdMeta,
        medicationId.isAcceptableOrUnknown(
          data['medication_id']!,
          _medicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('schedule_kind')) {
      context.handle(
        _scheduleKindMeta,
        scheduleKind.isAcceptableOrUnknown(
          data['schedule_kind']!,
          _scheduleKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleKindMeta);
    }
    if (data.containsKey('times_json')) {
      context.handle(
        _timesJsonMeta,
        timesJson.isAcceptableOrUnknown(data['times_json']!, _timesJsonMeta),
      );
    }
    if (data.containsKey('interval_hours')) {
      context.handle(
        _intervalHoursMeta,
        intervalHours.isAcceptableOrUnknown(
          data['interval_hours']!,
          _intervalHoursMeta,
        ),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('cycle_days')) {
      context.handle(
        _cycleDaysMeta,
        cycleDays.isAcceptableOrUnknown(data['cycle_days']!, _cycleDaysMeta),
      );
    }
    if (data.containsKey('dose_quantity')) {
      context.handle(
        _doseQuantityMeta,
        doseQuantity.isAcceptableOrUnknown(
          data['dose_quantity']!,
          _doseQuantityMeta,
        ),
      );
    }
    if (data.containsKey('notification_profile')) {
      context.handle(
        _notificationProfileMeta,
        notificationProfile.isAcceptableOrUnknown(
          data['notification_profile']!,
          _notificationProfileMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationSchedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      medicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_id'],
      )!,
      scheduleKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_kind'],
      )!,
      timesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times_json'],
      )!,
      intervalHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_hours'],
      ),
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      cycleDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_days'],
      ),
      doseQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_quantity'],
      )!,
      notificationProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_profile'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $MedicationSchedulesTable createAlias(String alias) {
    return $MedicationSchedulesTable(attachedDatabase, alias);
  }
}

class MedicationSchedule extends DataClass
    implements Insertable<MedicationSchedule> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String medicationId;

  /// Valores: `fixed_times`, `interval_hours`, `specific_weekdays`,
  /// `temp_cycle_days`, `as_needed`.
  final String scheduleKind;

  /// Lista JSON de horários `["08:00","20:00"]`.
  final String timesJson;
  final int? intervalHours;

  /// Bitmask de dias da semana: Seg=1, Ter=2, Qua=4, Qui=8, Sex=16, Sab=32, Dom=64.
  final int? weekdaysMask;

  /// Data de início no formato `YYYY-MM-DD`.
  final String startDate;

  /// Data de término opcional no formato `YYYY-MM-DD`.
  final String? endDate;
  final int? cycleDays;
  final double doseQuantity;

  /// Valores: `critical` (default) ou `gentle`.
  final String notificationProfile;
  final bool active;
  const MedicationSchedule({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.medicationId,
    required this.scheduleKind,
    required this.timesJson,
    this.intervalHours,
    this.weekdaysMask,
    required this.startDate,
    this.endDate,
    this.cycleDays,
    required this.doseQuantity,
    required this.notificationProfile,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['medication_id'] = Variable<String>(medicationId);
    map['schedule_kind'] = Variable<String>(scheduleKind);
    map['times_json'] = Variable<String>(timesJson);
    if (!nullToAbsent || intervalHours != null) {
      map['interval_hours'] = Variable<int>(intervalHours);
    }
    if (!nullToAbsent || weekdaysMask != null) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask);
    }
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || cycleDays != null) {
      map['cycle_days'] = Variable<int>(cycleDays);
    }
    map['dose_quantity'] = Variable<double>(doseQuantity);
    map['notification_profile'] = Variable<String>(notificationProfile);
    map['active'] = Variable<bool>(active);
    return map;
  }

  MedicationSchedulesCompanion toCompanion(bool nullToAbsent) {
    return MedicationSchedulesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      medicationId: Value(medicationId),
      scheduleKind: Value(scheduleKind),
      timesJson: Value(timesJson),
      intervalHours: intervalHours == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalHours),
      weekdaysMask: weekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(weekdaysMask),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      cycleDays: cycleDays == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleDays),
      doseQuantity: Value(doseQuantity),
      notificationProfile: Value(notificationProfile),
      active: Value(active),
    );
  }

  factory MedicationSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationSchedule(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      medicationId: serializer.fromJson<String>(json['medicationId']),
      scheduleKind: serializer.fromJson<String>(json['scheduleKind']),
      timesJson: serializer.fromJson<String>(json['timesJson']),
      intervalHours: serializer.fromJson<int?>(json['intervalHours']),
      weekdaysMask: serializer.fromJson<int?>(json['weekdaysMask']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      cycleDays: serializer.fromJson<int?>(json['cycleDays']),
      doseQuantity: serializer.fromJson<double>(json['doseQuantity']),
      notificationProfile: serializer.fromJson<String>(
        json['notificationProfile'],
      ),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'medicationId': serializer.toJson<String>(medicationId),
      'scheduleKind': serializer.toJson<String>(scheduleKind),
      'timesJson': serializer.toJson<String>(timesJson),
      'intervalHours': serializer.toJson<int?>(intervalHours),
      'weekdaysMask': serializer.toJson<int?>(weekdaysMask),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'cycleDays': serializer.toJson<int?>(cycleDays),
      'doseQuantity': serializer.toJson<double>(doseQuantity),
      'notificationProfile': serializer.toJson<String>(notificationProfile),
      'active': serializer.toJson<bool>(active),
    };
  }

  MedicationSchedule copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? medicationId,
    String? scheduleKind,
    String? timesJson,
    Value<int?> intervalHours = const Value.absent(),
    Value<int?> weekdaysMask = const Value.absent(),
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    Value<int?> cycleDays = const Value.absent(),
    double? doseQuantity,
    String? notificationProfile,
    bool? active,
  }) => MedicationSchedule(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    medicationId: medicationId ?? this.medicationId,
    scheduleKind: scheduleKind ?? this.scheduleKind,
    timesJson: timesJson ?? this.timesJson,
    intervalHours: intervalHours.present
        ? intervalHours.value
        : this.intervalHours,
    weekdaysMask: weekdaysMask.present ? weekdaysMask.value : this.weekdaysMask,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    cycleDays: cycleDays.present ? cycleDays.value : this.cycleDays,
    doseQuantity: doseQuantity ?? this.doseQuantity,
    notificationProfile: notificationProfile ?? this.notificationProfile,
    active: active ?? this.active,
  );
  MedicationSchedule copyWithCompanion(MedicationSchedulesCompanion data) {
    return MedicationSchedule(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      scheduleKind: data.scheduleKind.present
          ? data.scheduleKind.value
          : this.scheduleKind,
      timesJson: data.timesJson.present ? data.timesJson.value : this.timesJson,
      intervalHours: data.intervalHours.present
          ? data.intervalHours.value
          : this.intervalHours,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      cycleDays: data.cycleDays.present ? data.cycleDays.value : this.cycleDays,
      doseQuantity: data.doseQuantity.present
          ? data.doseQuantity.value
          : this.doseQuantity,
      notificationProfile: data.notificationProfile.present
          ? data.notificationProfile.value
          : this.notificationProfile,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationSchedule(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('medicationId: $medicationId, ')
          ..write('scheduleKind: $scheduleKind, ')
          ..write('timesJson: $timesJson, ')
          ..write('intervalHours: $intervalHours, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('doseQuantity: $doseQuantity, ')
          ..write('notificationProfile: $notificationProfile, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    medicationId,
    scheduleKind,
    timesJson,
    intervalHours,
    weekdaysMask,
    startDate,
    endDate,
    cycleDays,
    doseQuantity,
    notificationProfile,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationSchedule &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.medicationId == this.medicationId &&
          other.scheduleKind == this.scheduleKind &&
          other.timesJson == this.timesJson &&
          other.intervalHours == this.intervalHours &&
          other.weekdaysMask == this.weekdaysMask &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.cycleDays == this.cycleDays &&
          other.doseQuantity == this.doseQuantity &&
          other.notificationProfile == this.notificationProfile &&
          other.active == this.active);
}

class MedicationSchedulesCompanion extends UpdateCompanion<MedicationSchedule> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> medicationId;
  final Value<String> scheduleKind;
  final Value<String> timesJson;
  final Value<int?> intervalHours;
  final Value<int?> weekdaysMask;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<int?> cycleDays;
  final Value<double> doseQuantity;
  final Value<String> notificationProfile;
  final Value<bool> active;
  final Value<int> rowid;
  const MedicationSchedulesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.scheduleKind = const Value.absent(),
    this.timesJson = const Value.absent(),
    this.intervalHours = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.cycleDays = const Value.absent(),
    this.doseQuantity = const Value.absent(),
    this.notificationProfile = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationSchedulesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String medicationId,
    required String scheduleKind,
    this.timesJson = const Value.absent(),
    this.intervalHours = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    required String startDate,
    this.endDate = const Value.absent(),
    this.cycleDays = const Value.absent(),
    this.doseQuantity = const Value.absent(),
    this.notificationProfile = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : medicationId = Value(medicationId),
       scheduleKind = Value(scheduleKind),
       startDate = Value(startDate);
  static Insertable<MedicationSchedule> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? medicationId,
    Expression<String>? scheduleKind,
    Expression<String>? timesJson,
    Expression<int>? intervalHours,
    Expression<int>? weekdaysMask,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<int>? cycleDays,
    Expression<double>? doseQuantity,
    Expression<String>? notificationProfile,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (medicationId != null) 'medication_id': medicationId,
      if (scheduleKind != null) 'schedule_kind': scheduleKind,
      if (timesJson != null) 'times_json': timesJson,
      if (intervalHours != null) 'interval_hours': intervalHours,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (cycleDays != null) 'cycle_days': cycleDays,
      if (doseQuantity != null) 'dose_quantity': doseQuantity,
      if (notificationProfile != null)
        'notification_profile': notificationProfile,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationSchedulesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? medicationId,
    Value<String>? scheduleKind,
    Value<String>? timesJson,
    Value<int?>? intervalHours,
    Value<int?>? weekdaysMask,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<int?>? cycleDays,
    Value<double>? doseQuantity,
    Value<String>? notificationProfile,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return MedicationSchedulesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      medicationId: medicationId ?? this.medicationId,
      scheduleKind: scheduleKind ?? this.scheduleKind,
      timesJson: timesJson ?? this.timesJson,
      intervalHours: intervalHours ?? this.intervalHours,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      cycleDays: cycleDays ?? this.cycleDays,
      doseQuantity: doseQuantity ?? this.doseQuantity,
      notificationProfile: notificationProfile ?? this.notificationProfile,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<String>(medicationId.value);
    }
    if (scheduleKind.present) {
      map['schedule_kind'] = Variable<String>(scheduleKind.value);
    }
    if (timesJson.present) {
      map['times_json'] = Variable<String>(timesJson.value);
    }
    if (intervalHours.present) {
      map['interval_hours'] = Variable<int>(intervalHours.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (cycleDays.present) {
      map['cycle_days'] = Variable<int>(cycleDays.value);
    }
    if (doseQuantity.present) {
      map['dose_quantity'] = Variable<double>(doseQuantity.value);
    }
    if (notificationProfile.present) {
      map['notification_profile'] = Variable<String>(notificationProfile.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationSchedulesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('medicationId: $medicationId, ')
          ..write('scheduleKind: $scheduleKind, ')
          ..write('timesJson: $timesJson, ')
          ..write('intervalHours: $intervalHours, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('cycleDays: $cycleDays, ')
          ..write('doseQuantity: $doseQuantity, ')
          ..write('notificationProfile: $notificationProfile, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationDosesLogTable extends MedicationDosesLog
    with TableInfo<$MedicationDosesLogTable, MedicationDosesLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationDosesLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _medicationIdMeta = const VerificationMeta(
    'medicationId',
  );
  @override
  late final GeneratedColumn<String> medicationId = GeneratedColumn<String>(
    'medication_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medications (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medication_schedules (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<int> scheduledAt = GeneratedColumn<int>(
    'scheduled_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<int> takenAt = GeneratedColumn<int>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _doseQuantityMeta = const VerificationMeta(
    'doseQuantity',
  );
  @override
  late final GeneratedColumn<double> doseQuantity = GeneratedColumn<double>(
    'dose_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    medicationId,
    scheduleId,
    scheduledAt,
    takenAt,
    status,
    doseQuantity,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_doses_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationDosesLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('medication_id')) {
      context.handle(
        _medicationIdMeta,
        medicationId.isAcceptableOrUnknown(
          data['medication_id']!,
          _medicationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_medicationIdMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('dose_quantity')) {
      context.handle(
        _doseQuantityMeta,
        doseQuantity.isAcceptableOrUnknown(
          data['dose_quantity']!,
          _doseQuantityMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationDosesLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationDosesLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      medicationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      ),
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_at'],
      ),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      doseQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_quantity'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $MedicationDosesLogTable createAlias(String alias) {
    return $MedicationDosesLogTable(attachedDatabase, alias);
  }
}

class MedicationDosesLogData extends DataClass
    implements Insertable<MedicationDosesLogData> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String medicationId;
  final String? scheduleId;
  final int? scheduledAt;
  final int? takenAt;

  /// Valores: `taken`, `skipped`, `snoozed`.
  final String status;
  final double doseQuantity;
  final String? notes;
  const MedicationDosesLogData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.medicationId,
    this.scheduleId,
    this.scheduledAt,
    this.takenAt,
    required this.status,
    required this.doseQuantity,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['medication_id'] = Variable<String>(medicationId);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<String>(scheduleId);
    }
    if (!nullToAbsent || scheduledAt != null) {
      map['scheduled_at'] = Variable<int>(scheduledAt);
    }
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<int>(takenAt);
    }
    map['status'] = Variable<String>(status);
    map['dose_quantity'] = Variable<double>(doseQuantity);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  MedicationDosesLogCompanion toCompanion(bool nullToAbsent) {
    return MedicationDosesLogCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      medicationId: Value(medicationId),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      scheduledAt: scheduledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledAt),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      status: Value(status),
      doseQuantity: Value(doseQuantity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory MedicationDosesLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationDosesLogData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      medicationId: serializer.fromJson<String>(json['medicationId']),
      scheduleId: serializer.fromJson<String?>(json['scheduleId']),
      scheduledAt: serializer.fromJson<int?>(json['scheduledAt']),
      takenAt: serializer.fromJson<int?>(json['takenAt']),
      status: serializer.fromJson<String>(json['status']),
      doseQuantity: serializer.fromJson<double>(json['doseQuantity']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'medicationId': serializer.toJson<String>(medicationId),
      'scheduleId': serializer.toJson<String?>(scheduleId),
      'scheduledAt': serializer.toJson<int?>(scheduledAt),
      'takenAt': serializer.toJson<int?>(takenAt),
      'status': serializer.toJson<String>(status),
      'doseQuantity': serializer.toJson<double>(doseQuantity),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  MedicationDosesLogData copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? medicationId,
    Value<String?> scheduleId = const Value.absent(),
    Value<int?> scheduledAt = const Value.absent(),
    Value<int?> takenAt = const Value.absent(),
    String? status,
    double? doseQuantity,
    Value<String?> notes = const Value.absent(),
  }) => MedicationDosesLogData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    medicationId: medicationId ?? this.medicationId,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    scheduledAt: scheduledAt.present ? scheduledAt.value : this.scheduledAt,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    status: status ?? this.status,
    doseQuantity: doseQuantity ?? this.doseQuantity,
    notes: notes.present ? notes.value : this.notes,
  );
  MedicationDosesLogData copyWithCompanion(MedicationDosesLogCompanion data) {
    return MedicationDosesLogData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      medicationId: data.medicationId.present
          ? data.medicationId.value
          : this.medicationId,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      status: data.status.present ? data.status.value : this.status,
      doseQuantity: data.doseQuantity.present
          ? data.doseQuantity.value
          : this.doseQuantity,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationDosesLogData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('medicationId: $medicationId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('takenAt: $takenAt, ')
          ..write('status: $status, ')
          ..write('doseQuantity: $doseQuantity, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    medicationId,
    scheduleId,
    scheduledAt,
    takenAt,
    status,
    doseQuantity,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationDosesLogData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.medicationId == this.medicationId &&
          other.scheduleId == this.scheduleId &&
          other.scheduledAt == this.scheduledAt &&
          other.takenAt == this.takenAt &&
          other.status == this.status &&
          other.doseQuantity == this.doseQuantity &&
          other.notes == this.notes);
}

class MedicationDosesLogCompanion
    extends UpdateCompanion<MedicationDosesLogData> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> medicationId;
  final Value<String?> scheduleId;
  final Value<int?> scheduledAt;
  final Value<int?> takenAt;
  final Value<String> status;
  final Value<double> doseQuantity;
  final Value<String?> notes;
  final Value<int> rowid;
  const MedicationDosesLogCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.medicationId = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.status = const Value.absent(),
    this.doseQuantity = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationDosesLogCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String medicationId,
    this.scheduleId = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.takenAt = const Value.absent(),
    required String status,
    this.doseQuantity = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : medicationId = Value(medicationId),
       status = Value(status);
  static Insertable<MedicationDosesLogData> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? medicationId,
    Expression<String>? scheduleId,
    Expression<int>? scheduledAt,
    Expression<int>? takenAt,
    Expression<String>? status,
    Expression<double>? doseQuantity,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (medicationId != null) 'medication_id': medicationId,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (takenAt != null) 'taken_at': takenAt,
      if (status != null) 'status': status,
      if (doseQuantity != null) 'dose_quantity': doseQuantity,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationDosesLogCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? medicationId,
    Value<String?>? scheduleId,
    Value<int?>? scheduledAt,
    Value<int?>? takenAt,
    Value<String>? status,
    Value<double>? doseQuantity,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return MedicationDosesLogCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      medicationId: medicationId ?? this.medicationId,
      scheduleId: scheduleId ?? this.scheduleId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      takenAt: takenAt ?? this.takenAt,
      status: status ?? this.status,
      doseQuantity: doseQuantity ?? this.doseQuantity,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (medicationId.present) {
      map['medication_id'] = Variable<String>(medicationId.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<int>(scheduledAt.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(takenAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (doseQuantity.present) {
      map['dose_quantity'] = Variable<double>(doseQuantity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationDosesLogCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('medicationId: $medicationId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('takenAt: $takenAt, ')
          ..write('status: $status, ')
          ..write('doseQuantity: $doseQuantity, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterSettingsTable extends WaterSettings
    with TableInfo<$WaterSettingsTable, WaterSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyGoalMlMeta = const VerificationMeta(
    'dailyGoalMl',
  );
  @override
  late final GeneratedColumn<int> dailyGoalMl = GeneratedColumn<int>(
    'daily_goal_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2000),
  );
  static const VerificationMeta _wakeTimeMinMeta = const VerificationMeta(
    'wakeTimeMin',
  );
  @override
  late final GeneratedColumn<int> wakeTimeMin = GeneratedColumn<int>(
    'wake_time_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(480),
  );
  static const VerificationMeta _sleepTimeMinMeta = const VerificationMeta(
    'sleepTimeMin',
  );
  @override
  late final GeneratedColumn<int> sleepTimeMin = GeneratedColumn<int>(
    'sleep_time_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1320),
  );
  static const VerificationMeta _reminderIntervalMinMeta =
      const VerificationMeta('reminderIntervalMin');
  @override
  late final GeneratedColumn<int> reminderIntervalMin = GeneratedColumn<int>(
    'reminder_interval_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _silenceWhenGoalMetMeta =
      const VerificationMeta('silenceWhenGoalMet');
  @override
  late final GeneratedColumn<bool> silenceWhenGoalMet = GeneratedColumn<bool>(
    'silence_when_goal_met',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silence_when_goal_met" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dailyGoalMl,
    wakeTimeMin,
    sleepTimeMin,
    reminderIntervalMin,
    silenceWhenGoalMet,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('daily_goal_ml')) {
      context.handle(
        _dailyGoalMlMeta,
        dailyGoalMl.isAcceptableOrUnknown(
          data['daily_goal_ml']!,
          _dailyGoalMlMeta,
        ),
      );
    }
    if (data.containsKey('wake_time_min')) {
      context.handle(
        _wakeTimeMinMeta,
        wakeTimeMin.isAcceptableOrUnknown(
          data['wake_time_min']!,
          _wakeTimeMinMeta,
        ),
      );
    }
    if (data.containsKey('sleep_time_min')) {
      context.handle(
        _sleepTimeMinMeta,
        sleepTimeMin.isAcceptableOrUnknown(
          data['sleep_time_min']!,
          _sleepTimeMinMeta,
        ),
      );
    }
    if (data.containsKey('reminder_interval_min')) {
      context.handle(
        _reminderIntervalMinMeta,
        reminderIntervalMin.isAcceptableOrUnknown(
          data['reminder_interval_min']!,
          _reminderIntervalMinMeta,
        ),
      );
    }
    if (data.containsKey('silence_when_goal_met')) {
      context.handle(
        _silenceWhenGoalMetMeta,
        silenceWhenGoalMet.isAcceptableOrUnknown(
          data['silence_when_goal_met']!,
          _silenceWhenGoalMetMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      dailyGoalMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_goal_ml'],
      )!,
      wakeTimeMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_time_min'],
      )!,
      sleepTimeMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_time_min'],
      )!,
      reminderIntervalMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_interval_min'],
      )!,
      silenceWhenGoalMet: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silence_when_goal_met'],
      )!,
    );
  }

  @override
  $WaterSettingsTable createAlias(String alias) {
    return $WaterSettingsTable(attachedDatabase, alias);
  }
}

class WaterSetting extends DataClass implements Insertable<WaterSetting> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final int dailyGoalMl;

  /// Início da janela acordada em minutos desde 00:00 (padrão 08:00 = 480).
  final int wakeTimeMin;

  /// Fim da janela acordada em minutos desde 00:00 (padrão 22:00 = 1320).
  final int sleepTimeMin;

  /// Intervalo entre lembretes gentis em minutos (padrão 120 min = 2h).
  final int reminderIntervalMin;

  /// Quando `true`, cancela lembretes restantes do dia ao atingir `dailyGoalMl`.
  final bool silenceWhenGoalMet;
  const WaterSetting({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.dailyGoalMl,
    required this.wakeTimeMin,
    required this.sleepTimeMin,
    required this.reminderIntervalMin,
    required this.silenceWhenGoalMet,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['daily_goal_ml'] = Variable<int>(dailyGoalMl);
    map['wake_time_min'] = Variable<int>(wakeTimeMin);
    map['sleep_time_min'] = Variable<int>(sleepTimeMin);
    map['reminder_interval_min'] = Variable<int>(reminderIntervalMin);
    map['silence_when_goal_met'] = Variable<bool>(silenceWhenGoalMet);
    return map;
  }

  WaterSettingsCompanion toCompanion(bool nullToAbsent) {
    return WaterSettingsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      dailyGoalMl: Value(dailyGoalMl),
      wakeTimeMin: Value(wakeTimeMin),
      sleepTimeMin: Value(sleepTimeMin),
      reminderIntervalMin: Value(reminderIntervalMin),
      silenceWhenGoalMet: Value(silenceWhenGoalMet),
    );
  }

  factory WaterSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterSetting(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      dailyGoalMl: serializer.fromJson<int>(json['dailyGoalMl']),
      wakeTimeMin: serializer.fromJson<int>(json['wakeTimeMin']),
      sleepTimeMin: serializer.fromJson<int>(json['sleepTimeMin']),
      reminderIntervalMin: serializer.fromJson<int>(
        json['reminderIntervalMin'],
      ),
      silenceWhenGoalMet: serializer.fromJson<bool>(json['silenceWhenGoalMet']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'dailyGoalMl': serializer.toJson<int>(dailyGoalMl),
      'wakeTimeMin': serializer.toJson<int>(wakeTimeMin),
      'sleepTimeMin': serializer.toJson<int>(sleepTimeMin),
      'reminderIntervalMin': serializer.toJson<int>(reminderIntervalMin),
      'silenceWhenGoalMet': serializer.toJson<bool>(silenceWhenGoalMet),
    };
  }

  WaterSetting copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    int? dailyGoalMl,
    int? wakeTimeMin,
    int? sleepTimeMin,
    int? reminderIntervalMin,
    bool? silenceWhenGoalMet,
  }) => WaterSetting(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
    wakeTimeMin: wakeTimeMin ?? this.wakeTimeMin,
    sleepTimeMin: sleepTimeMin ?? this.sleepTimeMin,
    reminderIntervalMin: reminderIntervalMin ?? this.reminderIntervalMin,
    silenceWhenGoalMet: silenceWhenGoalMet ?? this.silenceWhenGoalMet,
  );
  WaterSetting copyWithCompanion(WaterSettingsCompanion data) {
    return WaterSetting(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      dailyGoalMl: data.dailyGoalMl.present
          ? data.dailyGoalMl.value
          : this.dailyGoalMl,
      wakeTimeMin: data.wakeTimeMin.present
          ? data.wakeTimeMin.value
          : this.wakeTimeMin,
      sleepTimeMin: data.sleepTimeMin.present
          ? data.sleepTimeMin.value
          : this.sleepTimeMin,
      reminderIntervalMin: data.reminderIntervalMin.present
          ? data.reminderIntervalMin.value
          : this.reminderIntervalMin,
      silenceWhenGoalMet: data.silenceWhenGoalMet.present
          ? data.silenceWhenGoalMet.value
          : this.silenceWhenGoalMet,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterSetting(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dailyGoalMl: $dailyGoalMl, ')
          ..write('wakeTimeMin: $wakeTimeMin, ')
          ..write('sleepTimeMin: $sleepTimeMin, ')
          ..write('reminderIntervalMin: $reminderIntervalMin, ')
          ..write('silenceWhenGoalMet: $silenceWhenGoalMet')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    dailyGoalMl,
    wakeTimeMin,
    sleepTimeMin,
    reminderIntervalMin,
    silenceWhenGoalMet,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterSetting &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.dailyGoalMl == this.dailyGoalMl &&
          other.wakeTimeMin == this.wakeTimeMin &&
          other.sleepTimeMin == this.sleepTimeMin &&
          other.reminderIntervalMin == this.reminderIntervalMin &&
          other.silenceWhenGoalMet == this.silenceWhenGoalMet);
}

class WaterSettingsCompanion extends UpdateCompanion<WaterSetting> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> dailyGoalMl;
  final Value<int> wakeTimeMin;
  final Value<int> sleepTimeMin;
  final Value<int> reminderIntervalMin;
  final Value<bool> silenceWhenGoalMet;
  final Value<int> rowid;
  const WaterSettingsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dailyGoalMl = const Value.absent(),
    this.wakeTimeMin = const Value.absent(),
    this.sleepTimeMin = const Value.absent(),
    this.reminderIntervalMin = const Value.absent(),
    this.silenceWhenGoalMet = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.dailyGoalMl = const Value.absent(),
    this.wakeTimeMin = const Value.absent(),
    this.sleepTimeMin = const Value.absent(),
    this.reminderIntervalMin = const Value.absent(),
    this.silenceWhenGoalMet = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<WaterSetting> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? dailyGoalMl,
    Expression<int>? wakeTimeMin,
    Expression<int>? sleepTimeMin,
    Expression<int>? reminderIntervalMin,
    Expression<bool>? silenceWhenGoalMet,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (dailyGoalMl != null) 'daily_goal_ml': dailyGoalMl,
      if (wakeTimeMin != null) 'wake_time_min': wakeTimeMin,
      if (sleepTimeMin != null) 'sleep_time_min': sleepTimeMin,
      if (reminderIntervalMin != null)
        'reminder_interval_min': reminderIntervalMin,
      if (silenceWhenGoalMet != null)
        'silence_when_goal_met': silenceWhenGoalMet,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterSettingsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? dailyGoalMl,
    Value<int>? wakeTimeMin,
    Value<int>? sleepTimeMin,
    Value<int>? reminderIntervalMin,
    Value<bool>? silenceWhenGoalMet,
    Value<int>? rowid,
  }) {
    return WaterSettingsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      wakeTimeMin: wakeTimeMin ?? this.wakeTimeMin,
      sleepTimeMin: sleepTimeMin ?? this.sleepTimeMin,
      reminderIntervalMin: reminderIntervalMin ?? this.reminderIntervalMin,
      silenceWhenGoalMet: silenceWhenGoalMet ?? this.silenceWhenGoalMet,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (dailyGoalMl.present) {
      map['daily_goal_ml'] = Variable<int>(dailyGoalMl.value);
    }
    if (wakeTimeMin.present) {
      map['wake_time_min'] = Variable<int>(wakeTimeMin.value);
    }
    if (sleepTimeMin.present) {
      map['sleep_time_min'] = Variable<int>(sleepTimeMin.value);
    }
    if (reminderIntervalMin.present) {
      map['reminder_interval_min'] = Variable<int>(reminderIntervalMin.value);
    }
    if (silenceWhenGoalMet.present) {
      map['silence_when_goal_met'] = Variable<bool>(silenceWhenGoalMet.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterSettingsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('dailyGoalMl: $dailyGoalMl, ')
          ..write('wakeTimeMin: $wakeTimeMin, ')
          ..write('sleepTimeMin: $sleepTimeMin, ')
          ..write('reminderIntervalMin: $reminderIntervalMin, ')
          ..write('silenceWhenGoalMet: $silenceWhenGoalMet, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterContainersTable extends WaterContainers
    with TableInfo<$WaterContainersTable, WaterContainer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterContainersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeMlMeta = const VerificationMeta(
    'volumeMl',
  );
  @override
  late final GeneratedColumn<int> volumeMl = GeneratedColumn<int>(
    'volume_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('glass'),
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
    createdAt,
    updatedAt,
    deletedAt,
    label,
    volumeMl,
    iconKey,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_containers';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterContainer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('volume_ml')) {
      context.handle(
        _volumeMlMeta,
        volumeMl.isAcceptableOrUnknown(data['volume_ml']!, _volumeMlMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMlMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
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
  WaterContainer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterContainer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      volumeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_ml'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $WaterContainersTable createAlias(String alias) {
    return $WaterContainersTable(attachedDatabase, alias);
  }
}

class WaterContainer extends DataClass implements Insertable<WaterContainer> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String label;
  final int volumeMl;

  /// Valores sugeridos: `glass`, `mug`, `bottle`, `pitcher`.
  final String iconKey;
  final int sortOrder;
  const WaterContainer({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.label,
    required this.volumeMl,
    required this.iconKey,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['label'] = Variable<String>(label);
    map['volume_ml'] = Variable<int>(volumeMl);
    map['icon_key'] = Variable<String>(iconKey);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  WaterContainersCompanion toCompanion(bool nullToAbsent) {
    return WaterContainersCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      label: Value(label),
      volumeMl: Value(volumeMl),
      iconKey: Value(iconKey),
      sortOrder: Value(sortOrder),
    );
  }

  factory WaterContainer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterContainer(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      label: serializer.fromJson<String>(json['label']),
      volumeMl: serializer.fromJson<int>(json['volumeMl']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'label': serializer.toJson<String>(label),
      'volumeMl': serializer.toJson<int>(volumeMl),
      'iconKey': serializer.toJson<String>(iconKey),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  WaterContainer copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? label,
    int? volumeMl,
    String? iconKey,
    int? sortOrder,
  }) => WaterContainer(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    label: label ?? this.label,
    volumeMl: volumeMl ?? this.volumeMl,
    iconKey: iconKey ?? this.iconKey,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  WaterContainer copyWithCompanion(WaterContainersCompanion data) {
    return WaterContainer(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      label: data.label.present ? data.label.value : this.label,
      volumeMl: data.volumeMl.present ? data.volumeMl.value : this.volumeMl,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterContainer(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('label: $label, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('iconKey: $iconKey, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    label,
    volumeMl,
    iconKey,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterContainer &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.label == this.label &&
          other.volumeMl == this.volumeMl &&
          other.iconKey == this.iconKey &&
          other.sortOrder == this.sortOrder);
}

class WaterContainersCompanion extends UpdateCompanion<WaterContainer> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> label;
  final Value<int> volumeMl;
  final Value<String> iconKey;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const WaterContainersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.label = const Value.absent(),
    this.volumeMl = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterContainersCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String label,
    required int volumeMl,
    this.iconKey = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : label = Value(label),
       volumeMl = Value(volumeMl);
  static Insertable<WaterContainer> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? label,
    Expression<int>? volumeMl,
    Expression<String>? iconKey,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (label != null) 'label': label,
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (iconKey != null) 'icon_key': iconKey,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterContainersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? label,
    Value<int>? volumeMl,
    Value<String>? iconKey,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return WaterContainersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      label: label ?? this.label,
      volumeMl: volumeMl ?? this.volumeMl,
      iconKey: iconKey ?? this.iconKey,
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
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (volumeMl.present) {
      map['volume_ml'] = Variable<int>(volumeMl.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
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
    return (StringBuffer('WaterContainersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('label: $label, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('iconKey: $iconKey, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTable extends WaterLogs
    with TableInfo<$WaterLogsTable, WaterLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _containerIdMeta = const VerificationMeta(
    'containerId',
  );
  @override
  late final GeneratedColumn<String> containerId = GeneratedColumn<String>(
    'container_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES water_containers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _volumeMlMeta = const VerificationMeta(
    'volumeMl',
  );
  @override
  late final GeneratedColumn<int> volumeMl = GeneratedColumn<int>(
    'volume_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    containerId,
    volumeMl,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('container_id')) {
      context.handle(
        _containerIdMeta,
        containerId.isAcceptableOrUnknown(
          data['container_id']!,
          _containerIdMeta,
        ),
      );
    }
    if (data.containsKey('volume_ml')) {
      context.handle(
        _volumeMlMeta,
        volumeMl.isAcceptableOrUnknown(data['volume_ml']!, _volumeMlMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMlMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      containerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_id'],
      ),
      volumeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_ml'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  $WaterLogsTable createAlias(String alias) {
    return $WaterLogsTable(attachedDatabase, alias);
  }
}

class WaterLog extends DataClass implements Insertable<WaterLog> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String? containerId;
  final int volumeMl;
  final int loggedAt;
  const WaterLog({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.containerId,
    required this.volumeMl,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || containerId != null) {
      map['container_id'] = Variable<String>(containerId);
    }
    map['volume_ml'] = Variable<int>(volumeMl);
    map['logged_at'] = Variable<int>(loggedAt);
    return map;
  }

  WaterLogsCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      containerId: containerId == null && nullToAbsent
          ? const Value.absent()
          : Value(containerId),
      volumeMl: Value(volumeMl),
      loggedAt: Value(loggedAt),
    );
  }

  factory WaterLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLog(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      containerId: serializer.fromJson<String?>(json['containerId']),
      volumeMl: serializer.fromJson<int>(json['volumeMl']),
      loggedAt: serializer.fromJson<int>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'containerId': serializer.toJson<String?>(containerId),
      'volumeMl': serializer.toJson<int>(volumeMl),
      'loggedAt': serializer.toJson<int>(loggedAt),
    };
  }

  WaterLog copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    Value<String?> containerId = const Value.absent(),
    int? volumeMl,
    int? loggedAt,
  }) => WaterLog(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    containerId: containerId.present ? containerId.value : this.containerId,
    volumeMl: volumeMl ?? this.volumeMl,
    loggedAt: loggedAt ?? this.loggedAt,
  );
  WaterLog copyWithCompanion(WaterLogsCompanion data) {
    return WaterLog(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      containerId: data.containerId.present
          ? data.containerId.value
          : this.containerId,
      volumeMl: data.volumeMl.present ? data.volumeMl.value : this.volumeMl,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLog(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('containerId: $containerId, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    containerId,
    volumeMl,
    loggedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLog &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.containerId == this.containerId &&
          other.volumeMl == this.volumeMl &&
          other.loggedAt == this.loggedAt);
}

class WaterLogsCompanion extends UpdateCompanion<WaterLog> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String?> containerId;
  final Value<int> volumeMl;
  final Value<int> loggedAt;
  final Value<int> rowid;
  const WaterLogsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.containerId = const Value.absent(),
    this.volumeMl = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterLogsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.containerId = const Value.absent(),
    required int volumeMl,
    required int loggedAt,
    this.rowid = const Value.absent(),
  }) : volumeMl = Value(volumeMl),
       loggedAt = Value(loggedAt);
  static Insertable<WaterLog> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? containerId,
    Expression<int>? volumeMl,
    Expression<int>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (containerId != null) 'container_id': containerId,
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String?>? containerId,
    Value<int>? volumeMl,
    Value<int>? loggedAt,
    Value<int>? rowid,
  }) {
    return WaterLogsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      containerId: containerId ?? this.containerId,
      volumeMl: volumeMl ?? this.volumeMl,
      loggedAt: loggedAt ?? this.loggedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (containerId.present) {
      map['container_id'] = Variable<String>(containerId.value);
    }
    if (volumeMl.present) {
      map['volume_ml'] = Variable<int>(volumeMl.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('containerId: $containerId, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutPlansTable extends WorkoutPlans
    with TableInfo<$WorkoutPlansTable, WorkoutPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _modalityMeta = const VerificationMeta(
    'modality',
  );
  @override
  late final GeneratedColumn<String> modality = GeneratedColumn<String>(
    'modality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalKindMeta = const VerificationMeta(
    'goalKind',
  );
  @override
  late final GeneratedColumn<String> goalKind = GeneratedColumn<String>(
    'goal_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weekly_count'),
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyTargetCountMeta = const VerificationMeta(
    'weeklyTargetCount',
  );
  @override
  late final GeneratedColumn<int> weeklyTargetCount = GeneratedColumn<int>(
    'weekly_target_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDurationMinMeta = const VerificationMeta(
    'targetDurationMin',
  );
  @override
  late final GeneratedColumn<int> targetDurationMin = GeneratedColumn<int>(
    'target_duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _reminderTimeMinMeta = const VerificationMeta(
    'reminderTimeMin',
  );
  @override
  late final GeneratedColumn<int> reminderTimeMin = GeneratedColumn<int>(
    'reminder_time_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    modality,
    goalKind,
    weekdaysMask,
    weeklyTargetCount,
    targetDurationMin,
    reminderTimeMin,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('modality')) {
      context.handle(
        _modalityMeta,
        modality.isAcceptableOrUnknown(data['modality']!, _modalityMeta),
      );
    } else if (isInserting) {
      context.missing(_modalityMeta);
    }
    if (data.containsKey('goal_kind')) {
      context.handle(
        _goalKindMeta,
        goalKind.isAcceptableOrUnknown(data['goal_kind']!, _goalKindMeta),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('weekly_target_count')) {
      context.handle(
        _weeklyTargetCountMeta,
        weeklyTargetCount.isAcceptableOrUnknown(
          data['weekly_target_count']!,
          _weeklyTargetCountMeta,
        ),
      );
    }
    if (data.containsKey('target_duration_min')) {
      context.handle(
        _targetDurationMinMeta,
        targetDurationMin.isAcceptableOrUnknown(
          data['target_duration_min']!,
          _targetDurationMinMeta,
        ),
      );
    }
    if (data.containsKey('reminder_time_min')) {
      context.handle(
        _reminderTimeMinMeta,
        reminderTimeMin.isAcceptableOrUnknown(
          data['reminder_time_min']!,
          _reminderTimeMinMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      modality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modality'],
      )!,
      goalKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_kind'],
      )!,
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      ),
      weeklyTargetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_target_count'],
      ),
      targetDurationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_duration_min'],
      )!,
      reminderTimeMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_time_min'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $WorkoutPlansTable createAlias(String alias) {
    return $WorkoutPlansTable(attachedDatabase, alias);
  }
}

class WorkoutPlan extends DataClass implements Insertable<WorkoutPlan> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String name;
  final String modality;

  /// Valores: `weekdays` (dias fixos) ou `weekly_count` (meta semanal flexível).
  final String goalKind;

  /// Bitmask de dias da semana (Seg=1..Dom=64), usado quando `goalKind == 'weekdays'`.
  final int? weekdaysMask;

  /// Quantidade alvo de treinos na semana (ex.: 3), usado quando `goalKind == 'weekly_count'`.
  final int? weeklyTargetCount;
  final int targetDurationMin;

  /// Horário do lembrete pré-treino em minutos desde 00:00 (opcional).
  final int? reminderTimeMin;
  final bool active;
  const WorkoutPlan({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.modality,
    required this.goalKind,
    this.weekdaysMask,
    this.weeklyTargetCount,
    required this.targetDurationMin,
    this.reminderTimeMin,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['modality'] = Variable<String>(modality);
    map['goal_kind'] = Variable<String>(goalKind);
    if (!nullToAbsent || weekdaysMask != null) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask);
    }
    if (!nullToAbsent || weeklyTargetCount != null) {
      map['weekly_target_count'] = Variable<int>(weeklyTargetCount);
    }
    map['target_duration_min'] = Variable<int>(targetDurationMin);
    if (!nullToAbsent || reminderTimeMin != null) {
      map['reminder_time_min'] = Variable<int>(reminderTimeMin);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  WorkoutPlansCompanion toCompanion(bool nullToAbsent) {
    return WorkoutPlansCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      modality: Value(modality),
      goalKind: Value(goalKind),
      weekdaysMask: weekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(weekdaysMask),
      weeklyTargetCount: weeklyTargetCount == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyTargetCount),
      targetDurationMin: Value(targetDurationMin),
      reminderTimeMin: reminderTimeMin == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderTimeMin),
      active: Value(active),
    );
  }

  factory WorkoutPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutPlan(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      modality: serializer.fromJson<String>(json['modality']),
      goalKind: serializer.fromJson<String>(json['goalKind']),
      weekdaysMask: serializer.fromJson<int?>(json['weekdaysMask']),
      weeklyTargetCount: serializer.fromJson<int?>(json['weeklyTargetCount']),
      targetDurationMin: serializer.fromJson<int>(json['targetDurationMin']),
      reminderTimeMin: serializer.fromJson<int?>(json['reminderTimeMin']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'modality': serializer.toJson<String>(modality),
      'goalKind': serializer.toJson<String>(goalKind),
      'weekdaysMask': serializer.toJson<int?>(weekdaysMask),
      'weeklyTargetCount': serializer.toJson<int?>(weeklyTargetCount),
      'targetDurationMin': serializer.toJson<int>(targetDurationMin),
      'reminderTimeMin': serializer.toJson<int?>(reminderTimeMin),
      'active': serializer.toJson<bool>(active),
    };
  }

  WorkoutPlan copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? name,
    String? modality,
    String? goalKind,
    Value<int?> weekdaysMask = const Value.absent(),
    Value<int?> weeklyTargetCount = const Value.absent(),
    int? targetDurationMin,
    Value<int?> reminderTimeMin = const Value.absent(),
    bool? active,
  }) => WorkoutPlan(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    modality: modality ?? this.modality,
    goalKind: goalKind ?? this.goalKind,
    weekdaysMask: weekdaysMask.present ? weekdaysMask.value : this.weekdaysMask,
    weeklyTargetCount: weeklyTargetCount.present
        ? weeklyTargetCount.value
        : this.weeklyTargetCount,
    targetDurationMin: targetDurationMin ?? this.targetDurationMin,
    reminderTimeMin: reminderTimeMin.present
        ? reminderTimeMin.value
        : this.reminderTimeMin,
    active: active ?? this.active,
  );
  WorkoutPlan copyWithCompanion(WorkoutPlansCompanion data) {
    return WorkoutPlan(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      modality: data.modality.present ? data.modality.value : this.modality,
      goalKind: data.goalKind.present ? data.goalKind.value : this.goalKind,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      weeklyTargetCount: data.weeklyTargetCount.present
          ? data.weeklyTargetCount.value
          : this.weeklyTargetCount,
      targetDurationMin: data.targetDurationMin.present
          ? data.targetDurationMin.value
          : this.targetDurationMin,
      reminderTimeMin: data.reminderTimeMin.present
          ? data.reminderTimeMin.value
          : this.reminderTimeMin,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlan(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('modality: $modality, ')
          ..write('goalKind: $goalKind, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('weeklyTargetCount: $weeklyTargetCount, ')
          ..write('targetDurationMin: $targetDurationMin, ')
          ..write('reminderTimeMin: $reminderTimeMin, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    modality,
    goalKind,
    weekdaysMask,
    weeklyTargetCount,
    targetDurationMin,
    reminderTimeMin,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutPlan &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.modality == this.modality &&
          other.goalKind == this.goalKind &&
          other.weekdaysMask == this.weekdaysMask &&
          other.weeklyTargetCount == this.weeklyTargetCount &&
          other.targetDurationMin == this.targetDurationMin &&
          other.reminderTimeMin == this.reminderTimeMin &&
          other.active == this.active);
}

class WorkoutPlansCompanion extends UpdateCompanion<WorkoutPlan> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<String> modality;
  final Value<String> goalKind;
  final Value<int?> weekdaysMask;
  final Value<int?> weeklyTargetCount;
  final Value<int> targetDurationMin;
  final Value<int?> reminderTimeMin;
  final Value<bool> active;
  final Value<int> rowid;
  const WorkoutPlansCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.modality = const Value.absent(),
    this.goalKind = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.weeklyTargetCount = const Value.absent(),
    this.targetDurationMin = const Value.absent(),
    this.reminderTimeMin = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutPlansCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required String modality,
    this.goalKind = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.weeklyTargetCount = const Value.absent(),
    this.targetDurationMin = const Value.absent(),
    this.reminderTimeMin = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       modality = Value(modality);
  static Insertable<WorkoutPlan> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? modality,
    Expression<String>? goalKind,
    Expression<int>? weekdaysMask,
    Expression<int>? weeklyTargetCount,
    Expression<int>? targetDurationMin,
    Expression<int>? reminderTimeMin,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (modality != null) 'modality': modality,
      if (goalKind != null) 'goal_kind': goalKind,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (weeklyTargetCount != null) 'weekly_target_count': weeklyTargetCount,
      if (targetDurationMin != null) 'target_duration_min': targetDurationMin,
      if (reminderTimeMin != null) 'reminder_time_min': reminderTimeMin,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutPlansCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<String>? modality,
    Value<String>? goalKind,
    Value<int?>? weekdaysMask,
    Value<int?>? weeklyTargetCount,
    Value<int>? targetDurationMin,
    Value<int?>? reminderTimeMin,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return WorkoutPlansCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      modality: modality ?? this.modality,
      goalKind: goalKind ?? this.goalKind,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      weeklyTargetCount: weeklyTargetCount ?? this.weeklyTargetCount,
      targetDurationMin: targetDurationMin ?? this.targetDurationMin,
      reminderTimeMin: reminderTimeMin ?? this.reminderTimeMin,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (modality.present) {
      map['modality'] = Variable<String>(modality.value);
    }
    if (goalKind.present) {
      map['goal_kind'] = Variable<String>(goalKind.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (weeklyTargetCount.present) {
      map['weekly_target_count'] = Variable<int>(weeklyTargetCount.value);
    }
    if (targetDurationMin.present) {
      map['target_duration_min'] = Variable<int>(targetDurationMin.value);
    }
    if (reminderTimeMin.present) {
      map['reminder_time_min'] = Variable<int>(reminderTimeMin.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlansCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('modality: $modality, ')
          ..write('goalKind: $goalKind, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('weeklyTargetCount: $weeklyTargetCount, ')
          ..write('targetDurationMin: $targetDurationMin, ')
          ..write('reminderTimeMin: $reminderTimeMin, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutLogsTable extends WorkoutLogs
    with TableInfo<$WorkoutLogsTable, WorkoutLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_plans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _modalityMeta = const VerificationMeta(
    'modality',
  );
  @override
  late final GeneratedColumn<String> modality = GeneratedColumn<String>(
    'modality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedAtMeta = const VerificationMeta(
    'performedAt',
  );
  @override
  late final GeneratedColumn<int> performedAt = GeneratedColumn<int>(
    'performed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effortRpeMeta = const VerificationMeta(
    'effortRpe',
  );
  @override
  late final GeneratedColumn<int> effortRpe = GeneratedColumn<int>(
    'effort_rpe',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    modality,
    performedAt,
    durationMin,
    effortRpe,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    if (data.containsKey('modality')) {
      context.handle(
        _modalityMeta,
        modality.isAcceptableOrUnknown(data['modality']!, _modalityMeta),
      );
    } else if (isInserting) {
      context.missing(_modalityMeta);
    }
    if (data.containsKey('performed_at')) {
      context.handle(
        _performedAtMeta,
        performedAt.isAcceptableOrUnknown(
          data['performed_at']!,
          _performedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_performedAtMeta);
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('effort_rpe')) {
      context.handle(
        _effortRpeMeta,
        effortRpe.isAcceptableOrUnknown(data['effort_rpe']!, _effortRpeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      ),
      modality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modality'],
      )!,
      performedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}performed_at'],
      )!,
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      effortRpe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort_rpe'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WorkoutLogsTable createAlias(String alias) {
    return $WorkoutLogsTable(attachedDatabase, alias);
  }
}

class WorkoutLog extends DataClass implements Insertable<WorkoutLog> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String? planId;
  final String modality;
  final int performedAt;
  final int durationMin;

  /// Percepção de esforço de 1 (Muito leve) a 5 (Muito intenso).
  final int effortRpe;
  final String? notes;
  const WorkoutLog({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.planId,
    required this.modality,
    required this.performedAt,
    required this.durationMin,
    required this.effortRpe,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    if (!nullToAbsent || planId != null) {
      map['plan_id'] = Variable<String>(planId);
    }
    map['modality'] = Variable<String>(modality);
    map['performed_at'] = Variable<int>(performedAt);
    map['duration_min'] = Variable<int>(durationMin);
    map['effort_rpe'] = Variable<int>(effortRpe);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WorkoutLogsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutLogsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      planId: planId == null && nullToAbsent
          ? const Value.absent()
          : Value(planId),
      modality: Value(modality),
      performedAt: Value(performedAt),
      durationMin: Value(durationMin),
      effortRpe: Value(effortRpe),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory WorkoutLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutLog(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      planId: serializer.fromJson<String?>(json['planId']),
      modality: serializer.fromJson<String>(json['modality']),
      performedAt: serializer.fromJson<int>(json['performedAt']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      effortRpe: serializer.fromJson<int>(json['effortRpe']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'planId': serializer.toJson<String?>(planId),
      'modality': serializer.toJson<String>(modality),
      'performedAt': serializer.toJson<int>(performedAt),
      'durationMin': serializer.toJson<int>(durationMin),
      'effortRpe': serializer.toJson<int>(effortRpe),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WorkoutLog copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    Value<String?> planId = const Value.absent(),
    String? modality,
    int? performedAt,
    int? durationMin,
    int? effortRpe,
    Value<String?> notes = const Value.absent(),
  }) => WorkoutLog(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    planId: planId.present ? planId.value : this.planId,
    modality: modality ?? this.modality,
    performedAt: performedAt ?? this.performedAt,
    durationMin: durationMin ?? this.durationMin,
    effortRpe: effortRpe ?? this.effortRpe,
    notes: notes.present ? notes.value : this.notes,
  );
  WorkoutLog copyWithCompanion(WorkoutLogsCompanion data) {
    return WorkoutLog(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      planId: data.planId.present ? data.planId.value : this.planId,
      modality: data.modality.present ? data.modality.value : this.modality,
      performedAt: data.performedAt.present
          ? data.performedAt.value
          : this.performedAt,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      effortRpe: data.effortRpe.present ? data.effortRpe.value : this.effortRpe,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLog(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('modality: $modality, ')
          ..write('performedAt: $performedAt, ')
          ..write('durationMin: $durationMin, ')
          ..write('effortRpe: $effortRpe, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    planId,
    modality,
    performedAt,
    durationMin,
    effortRpe,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutLog &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.planId == this.planId &&
          other.modality == this.modality &&
          other.performedAt == this.performedAt &&
          other.durationMin == this.durationMin &&
          other.effortRpe == this.effortRpe &&
          other.notes == this.notes);
}

class WorkoutLogsCompanion extends UpdateCompanion<WorkoutLog> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String?> planId;
  final Value<String> modality;
  final Value<int> performedAt;
  final Value<int> durationMin;
  final Value<int> effortRpe;
  final Value<String?> notes;
  final Value<int> rowid;
  const WorkoutLogsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.planId = const Value.absent(),
    this.modality = const Value.absent(),
    this.performedAt = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.effortRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutLogsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.planId = const Value.absent(),
    required String modality,
    required int performedAt,
    required int durationMin,
    this.effortRpe = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : modality = Value(modality),
       performedAt = Value(performedAt),
       durationMin = Value(durationMin);
  static Insertable<WorkoutLog> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? planId,
    Expression<String>? modality,
    Expression<int>? performedAt,
    Expression<int>? durationMin,
    Expression<int>? effortRpe,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (planId != null) 'plan_id': planId,
      if (modality != null) 'modality': modality,
      if (performedAt != null) 'performed_at': performedAt,
      if (durationMin != null) 'duration_min': durationMin,
      if (effortRpe != null) 'effort_rpe': effortRpe,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String?>? planId,
    Value<String>? modality,
    Value<int>? performedAt,
    Value<int>? durationMin,
    Value<int>? effortRpe,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return WorkoutLogsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      planId: planId ?? this.planId,
      modality: modality ?? this.modality,
      performedAt: performedAt ?? this.performedAt,
      durationMin: durationMin ?? this.durationMin,
      effortRpe: effortRpe ?? this.effortRpe,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (modality.present) {
      map['modality'] = Variable<String>(modality.value);
    }
    if (performedAt.present) {
      map['performed_at'] = Variable<int>(performedAt.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (effortRpe.present) {
      map['effort_rpe'] = Variable<int>(effortRpe.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('planId: $planId, ')
          ..write('modality: $modality, ')
          ..write('performedAt: $performedAt, ')
          ..write('durationMin: $durationMin, ')
          ..write('effortRpe: $effortRpe, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WellbeingSettingsTable extends WellbeingSettings
    with TableInfo<$WellbeingSettingsTable, WellbeingSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WellbeingSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pauseIntervalMinMeta = const VerificationMeta(
    'pauseIntervalMin',
  );
  @override
  late final GeneratedColumn<int> pauseIntervalMin = GeneratedColumn<int>(
    'pause_interval_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _pauseDurationSecMeta = const VerificationMeta(
    'pauseDurationSec',
  );
  @override
  late final GeneratedColumn<int> pauseDurationSec = GeneratedColumn<int>(
    'pause_duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _nightModeEnabledMeta = const VerificationMeta(
    'nightModeEnabled',
  );
  @override
  late final GeneratedColumn<bool> nightModeEnabled = GeneratedColumn<bool>(
    'night_mode_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("night_mode_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nightModeStartMinMeta = const VerificationMeta(
    'nightModeStartMin',
  );
  @override
  late final GeneratedColumn<int> nightModeStartMin = GeneratedColumn<int>(
    'night_mode_start_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22 * 60),
  );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<bool> remindersEnabled = GeneratedColumn<bool>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _androidMonitorEnabledMeta =
      const VerificationMeta('androidMonitorEnabled');
  @override
  late final GeneratedColumn<bool> androidMonitorEnabled =
      GeneratedColumn<bool>(
        'android_monitor_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("android_monitor_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    pauseIntervalMin,
    pauseDurationSec,
    nightModeEnabled,
    nightModeStartMin,
    remindersEnabled,
    androidMonitorEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wellbeing_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<WellbeingSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('pause_interval_min')) {
      context.handle(
        _pauseIntervalMinMeta,
        pauseIntervalMin.isAcceptableOrUnknown(
          data['pause_interval_min']!,
          _pauseIntervalMinMeta,
        ),
      );
    }
    if (data.containsKey('pause_duration_sec')) {
      context.handle(
        _pauseDurationSecMeta,
        pauseDurationSec.isAcceptableOrUnknown(
          data['pause_duration_sec']!,
          _pauseDurationSecMeta,
        ),
      );
    }
    if (data.containsKey('night_mode_enabled')) {
      context.handle(
        _nightModeEnabledMeta,
        nightModeEnabled.isAcceptableOrUnknown(
          data['night_mode_enabled']!,
          _nightModeEnabledMeta,
        ),
      );
    }
    if (data.containsKey('night_mode_start_min')) {
      context.handle(
        _nightModeStartMinMeta,
        nightModeStartMin.isAcceptableOrUnknown(
          data['night_mode_start_min']!,
          _nightModeStartMinMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    if (data.containsKey('android_monitor_enabled')) {
      context.handle(
        _androidMonitorEnabledMeta,
        androidMonitorEnabled.isAcceptableOrUnknown(
          data['android_monitor_enabled']!,
          _androidMonitorEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WellbeingSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WellbeingSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      pauseIntervalMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pause_interval_min'],
      )!,
      pauseDurationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pause_duration_sec'],
      )!,
      nightModeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}night_mode_enabled'],
      )!,
      nightModeStartMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}night_mode_start_min'],
      )!,
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      androidMonitorEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}android_monitor_enabled'],
      )!,
    );
  }

  @override
  $WellbeingSettingsTable createAlias(String alias) {
    return $WellbeingSettingsTable(attachedDatabase, alias);
  }
}

class WellbeingSetting extends DataClass
    implements Insertable<WellbeingSetting> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  /// Intervalo em minutos entre lembretes de pausa consciente (padrão 50 min).
  final int pauseIntervalMin;

  /// Duração da pausa guiada em segundos (padrão 300 s = 5 min).
  final int pauseDurationSec;

  /// Lembrete suave de "Modo Noite" para desacelerar antes de dormir.
  final bool nightModeEnabled;

  /// Início do Modo Noite em minutos desde 00:00 (padrão 22:00 = 1320).
  final int nightModeStartMin;

  /// Liga/desliga notificações contextuais do Nível 1.
  final bool remindersEnabled;

  /// Liga/desliga monitoramento de apps + overlay gentil no Android (Nível 2).
  final bool androidMonitorEnabled;
  const WellbeingSetting({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.pauseIntervalMin,
    required this.pauseDurationSec,
    required this.nightModeEnabled,
    required this.nightModeStartMin,
    required this.remindersEnabled,
    required this.androidMonitorEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['pause_interval_min'] = Variable<int>(pauseIntervalMin);
    map['pause_duration_sec'] = Variable<int>(pauseDurationSec);
    map['night_mode_enabled'] = Variable<bool>(nightModeEnabled);
    map['night_mode_start_min'] = Variable<int>(nightModeStartMin);
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    map['android_monitor_enabled'] = Variable<bool>(androidMonitorEnabled);
    return map;
  }

  WellbeingSettingsCompanion toCompanion(bool nullToAbsent) {
    return WellbeingSettingsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      pauseIntervalMin: Value(pauseIntervalMin),
      pauseDurationSec: Value(pauseDurationSec),
      nightModeEnabled: Value(nightModeEnabled),
      nightModeStartMin: Value(nightModeStartMin),
      remindersEnabled: Value(remindersEnabled),
      androidMonitorEnabled: Value(androidMonitorEnabled),
    );
  }

  factory WellbeingSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WellbeingSetting(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      pauseIntervalMin: serializer.fromJson<int>(json['pauseIntervalMin']),
      pauseDurationSec: serializer.fromJson<int>(json['pauseDurationSec']),
      nightModeEnabled: serializer.fromJson<bool>(json['nightModeEnabled']),
      nightModeStartMin: serializer.fromJson<int>(json['nightModeStartMin']),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      androidMonitorEnabled: serializer.fromJson<bool>(
        json['androidMonitorEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'pauseIntervalMin': serializer.toJson<int>(pauseIntervalMin),
      'pauseDurationSec': serializer.toJson<int>(pauseDurationSec),
      'nightModeEnabled': serializer.toJson<bool>(nightModeEnabled),
      'nightModeStartMin': serializer.toJson<int>(nightModeStartMin),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'androidMonitorEnabled': serializer.toJson<bool>(androidMonitorEnabled),
    };
  }

  WellbeingSetting copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    int? pauseIntervalMin,
    int? pauseDurationSec,
    bool? nightModeEnabled,
    int? nightModeStartMin,
    bool? remindersEnabled,
    bool? androidMonitorEnabled,
  }) => WellbeingSetting(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    pauseIntervalMin: pauseIntervalMin ?? this.pauseIntervalMin,
    pauseDurationSec: pauseDurationSec ?? this.pauseDurationSec,
    nightModeEnabled: nightModeEnabled ?? this.nightModeEnabled,
    nightModeStartMin: nightModeStartMin ?? this.nightModeStartMin,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    androidMonitorEnabled: androidMonitorEnabled ?? this.androidMonitorEnabled,
  );
  WellbeingSetting copyWithCompanion(WellbeingSettingsCompanion data) {
    return WellbeingSetting(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      pauseIntervalMin: data.pauseIntervalMin.present
          ? data.pauseIntervalMin.value
          : this.pauseIntervalMin,
      pauseDurationSec: data.pauseDurationSec.present
          ? data.pauseDurationSec.value
          : this.pauseDurationSec,
      nightModeEnabled: data.nightModeEnabled.present
          ? data.nightModeEnabled.value
          : this.nightModeEnabled,
      nightModeStartMin: data.nightModeStartMin.present
          ? data.nightModeStartMin.value
          : this.nightModeStartMin,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      androidMonitorEnabled: data.androidMonitorEnabled.present
          ? data.androidMonitorEnabled.value
          : this.androidMonitorEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingSetting(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('pauseIntervalMin: $pauseIntervalMin, ')
          ..write('pauseDurationSec: $pauseDurationSec, ')
          ..write('nightModeEnabled: $nightModeEnabled, ')
          ..write('nightModeStartMin: $nightModeStartMin, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('androidMonitorEnabled: $androidMonitorEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    pauseIntervalMin,
    pauseDurationSec,
    nightModeEnabled,
    nightModeStartMin,
    remindersEnabled,
    androidMonitorEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WellbeingSetting &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.pauseIntervalMin == this.pauseIntervalMin &&
          other.pauseDurationSec == this.pauseDurationSec &&
          other.nightModeEnabled == this.nightModeEnabled &&
          other.nightModeStartMin == this.nightModeStartMin &&
          other.remindersEnabled == this.remindersEnabled &&
          other.androidMonitorEnabled == this.androidMonitorEnabled);
}

class WellbeingSettingsCompanion extends UpdateCompanion<WellbeingSetting> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> pauseIntervalMin;
  final Value<int> pauseDurationSec;
  final Value<bool> nightModeEnabled;
  final Value<int> nightModeStartMin;
  final Value<bool> remindersEnabled;
  final Value<bool> androidMonitorEnabled;
  final Value<int> rowid;
  const WellbeingSettingsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.pauseIntervalMin = const Value.absent(),
    this.pauseDurationSec = const Value.absent(),
    this.nightModeEnabled = const Value.absent(),
    this.nightModeStartMin = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.androidMonitorEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WellbeingSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.pauseIntervalMin = const Value.absent(),
    this.pauseDurationSec = const Value.absent(),
    this.nightModeEnabled = const Value.absent(),
    this.nightModeStartMin = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.androidMonitorEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<WellbeingSetting> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? pauseIntervalMin,
    Expression<int>? pauseDurationSec,
    Expression<bool>? nightModeEnabled,
    Expression<int>? nightModeStartMin,
    Expression<bool>? remindersEnabled,
    Expression<bool>? androidMonitorEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (pauseIntervalMin != null) 'pause_interval_min': pauseIntervalMin,
      if (pauseDurationSec != null) 'pause_duration_sec': pauseDurationSec,
      if (nightModeEnabled != null) 'night_mode_enabled': nightModeEnabled,
      if (nightModeStartMin != null) 'night_mode_start_min': nightModeStartMin,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (androidMonitorEnabled != null)
        'android_monitor_enabled': androidMonitorEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WellbeingSettingsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? pauseIntervalMin,
    Value<int>? pauseDurationSec,
    Value<bool>? nightModeEnabled,
    Value<int>? nightModeStartMin,
    Value<bool>? remindersEnabled,
    Value<bool>? androidMonitorEnabled,
    Value<int>? rowid,
  }) {
    return WellbeingSettingsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      pauseIntervalMin: pauseIntervalMin ?? this.pauseIntervalMin,
      pauseDurationSec: pauseDurationSec ?? this.pauseDurationSec,
      nightModeEnabled: nightModeEnabled ?? this.nightModeEnabled,
      nightModeStartMin: nightModeStartMin ?? this.nightModeStartMin,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      androidMonitorEnabled:
          androidMonitorEnabled ?? this.androidMonitorEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (pauseIntervalMin.present) {
      map['pause_interval_min'] = Variable<int>(pauseIntervalMin.value);
    }
    if (pauseDurationSec.present) {
      map['pause_duration_sec'] = Variable<int>(pauseDurationSec.value);
    }
    if (nightModeEnabled.present) {
      map['night_mode_enabled'] = Variable<bool>(nightModeEnabled.value);
    }
    if (nightModeStartMin.present) {
      map['night_mode_start_min'] = Variable<int>(nightModeStartMin.value);
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (androidMonitorEnabled.present) {
      map['android_monitor_enabled'] = Variable<bool>(
        androidMonitorEnabled.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingSettingsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('pauseIntervalMin: $pauseIntervalMin, ')
          ..write('pauseDurationSec: $pauseDurationSec, ')
          ..write('nightModeEnabled: $nightModeEnabled, ')
          ..write('nightModeStartMin: $nightModeStartMin, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('androidMonitorEnabled: $androidMonitorEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WellbeingMonitoredAppsTable extends WellbeingMonitoredApps
    with TableInfo<$WellbeingMonitoredAppsTable, WellbeingMonitoredApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WellbeingMonitoredAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appLabelMeta = const VerificationMeta(
    'appLabel',
  );
  @override
  late final GeneratedColumn<String> appLabel = GeneratedColumn<String>(
    'app_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyLimitMinMeta = const VerificationMeta(
    'dailyLimitMin',
  );
  @override
  late final GeneratedColumn<int> dailyLimitMin = GeneratedColumn<int>(
    'daily_limit_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionLimitMinMeta = const VerificationMeta(
    'sessionLimitMin',
  );
  @override
  late final GeneratedColumn<int> sessionLimitMin = GeneratedColumn<int>(
    'session_limit_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    packageName,
    appLabel,
    dailyLimitMin,
    sessionLimitMin,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wellbeing_monitored_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<WellbeingMonitoredApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('app_label')) {
      context.handle(
        _appLabelMeta,
        appLabel.isAcceptableOrUnknown(data['app_label']!, _appLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_appLabelMeta);
    }
    if (data.containsKey('daily_limit_min')) {
      context.handle(
        _dailyLimitMinMeta,
        dailyLimitMin.isAcceptableOrUnknown(
          data['daily_limit_min']!,
          _dailyLimitMinMeta,
        ),
      );
    }
    if (data.containsKey('session_limit_min')) {
      context.handle(
        _sessionLimitMinMeta,
        sessionLimitMin.isAcceptableOrUnknown(
          data['session_limit_min']!,
          _sessionLimitMinMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WellbeingMonitoredApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WellbeingMonitoredApp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_label'],
      )!,
      dailyLimitMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_limit_min'],
      ),
      sessionLimitMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_limit_min'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $WellbeingMonitoredAppsTable createAlias(String alias) {
    return $WellbeingMonitoredAppsTable(attachedDatabase, alias);
  }
}

class WellbeingMonitoredApp extends DataClass
    implements Insertable<WellbeingMonitoredApp> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  /// Nome do pacote Android (ex.: `com.instagram.android`).
  /// Unicidade parcial (`WHERE deleted_at IS NULL`) garantida por índice SQL.
  final String packageName;
  final String appLabel;

  /// Limite diário opcional em minutos.
  final int? dailyLimitMin;

  /// Limite contínuo por sessão em minutos (padrão 30 min).
  final int? sessionLimitMin;
  final bool active;
  const WellbeingMonitoredApp({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.packageName,
    required this.appLabel,
    this.dailyLimitMin,
    this.sessionLimitMin,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['package_name'] = Variable<String>(packageName);
    map['app_label'] = Variable<String>(appLabel);
    if (!nullToAbsent || dailyLimitMin != null) {
      map['daily_limit_min'] = Variable<int>(dailyLimitMin);
    }
    if (!nullToAbsent || sessionLimitMin != null) {
      map['session_limit_min'] = Variable<int>(sessionLimitMin);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  WellbeingMonitoredAppsCompanion toCompanion(bool nullToAbsent) {
    return WellbeingMonitoredAppsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      packageName: Value(packageName),
      appLabel: Value(appLabel),
      dailyLimitMin: dailyLimitMin == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyLimitMin),
      sessionLimitMin: sessionLimitMin == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionLimitMin),
      active: Value(active),
    );
  }

  factory WellbeingMonitoredApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WellbeingMonitoredApp(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      packageName: serializer.fromJson<String>(json['packageName']),
      appLabel: serializer.fromJson<String>(json['appLabel']),
      dailyLimitMin: serializer.fromJson<int?>(json['dailyLimitMin']),
      sessionLimitMin: serializer.fromJson<int?>(json['sessionLimitMin']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'packageName': serializer.toJson<String>(packageName),
      'appLabel': serializer.toJson<String>(appLabel),
      'dailyLimitMin': serializer.toJson<int?>(dailyLimitMin),
      'sessionLimitMin': serializer.toJson<int?>(sessionLimitMin),
      'active': serializer.toJson<bool>(active),
    };
  }

  WellbeingMonitoredApp copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? packageName,
    String? appLabel,
    Value<int?> dailyLimitMin = const Value.absent(),
    Value<int?> sessionLimitMin = const Value.absent(),
    bool? active,
  }) => WellbeingMonitoredApp(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    packageName: packageName ?? this.packageName,
    appLabel: appLabel ?? this.appLabel,
    dailyLimitMin: dailyLimitMin.present
        ? dailyLimitMin.value
        : this.dailyLimitMin,
    sessionLimitMin: sessionLimitMin.present
        ? sessionLimitMin.value
        : this.sessionLimitMin,
    active: active ?? this.active,
  );
  WellbeingMonitoredApp copyWithCompanion(
    WellbeingMonitoredAppsCompanion data,
  ) {
    return WellbeingMonitoredApp(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appLabel: data.appLabel.present ? data.appLabel.value : this.appLabel,
      dailyLimitMin: data.dailyLimitMin.present
          ? data.dailyLimitMin.value
          : this.dailyLimitMin,
      sessionLimitMin: data.sessionLimitMin.present
          ? data.sessionLimitMin.value
          : this.sessionLimitMin,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingMonitoredApp(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('packageName: $packageName, ')
          ..write('appLabel: $appLabel, ')
          ..write('dailyLimitMin: $dailyLimitMin, ')
          ..write('sessionLimitMin: $sessionLimitMin, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    packageName,
    appLabel,
    dailyLimitMin,
    sessionLimitMin,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WellbeingMonitoredApp &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.packageName == this.packageName &&
          other.appLabel == this.appLabel &&
          other.dailyLimitMin == this.dailyLimitMin &&
          other.sessionLimitMin == this.sessionLimitMin &&
          other.active == this.active);
}

class WellbeingMonitoredAppsCompanion
    extends UpdateCompanion<WellbeingMonitoredApp> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> packageName;
  final Value<String> appLabel;
  final Value<int?> dailyLimitMin;
  final Value<int?> sessionLimitMin;
  final Value<bool> active;
  final Value<int> rowid;
  const WellbeingMonitoredAppsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.packageName = const Value.absent(),
    this.appLabel = const Value.absent(),
    this.dailyLimitMin = const Value.absent(),
    this.sessionLimitMin = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WellbeingMonitoredAppsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String packageName,
    required String appLabel,
    this.dailyLimitMin = const Value.absent(),
    this.sessionLimitMin = const Value.absent(),
    this.active = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       appLabel = Value(appLabel);
  static Insertable<WellbeingMonitoredApp> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? packageName,
    Expression<String>? appLabel,
    Expression<int>? dailyLimitMin,
    Expression<int>? sessionLimitMin,
    Expression<bool>? active,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (packageName != null) 'package_name': packageName,
      if (appLabel != null) 'app_label': appLabel,
      if (dailyLimitMin != null) 'daily_limit_min': dailyLimitMin,
      if (sessionLimitMin != null) 'session_limit_min': sessionLimitMin,
      if (active != null) 'active': active,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WellbeingMonitoredAppsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? packageName,
    Value<String>? appLabel,
    Value<int?>? dailyLimitMin,
    Value<int?>? sessionLimitMin,
    Value<bool>? active,
    Value<int>? rowid,
  }) {
    return WellbeingMonitoredAppsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      packageName: packageName ?? this.packageName,
      appLabel: appLabel ?? this.appLabel,
      dailyLimitMin: dailyLimitMin ?? this.dailyLimitMin,
      sessionLimitMin: sessionLimitMin ?? this.sessionLimitMin,
      active: active ?? this.active,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appLabel.present) {
      map['app_label'] = Variable<String>(appLabel.value);
    }
    if (dailyLimitMin.present) {
      map['daily_limit_min'] = Variable<int>(dailyLimitMin.value);
    }
    if (sessionLimitMin.present) {
      map['session_limit_min'] = Variable<int>(sessionLimitMin.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingMonitoredAppsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('packageName: $packageName, ')
          ..write('appLabel: $appLabel, ')
          ..write('dailyLimitMin: $dailyLimitMin, ')
          ..write('sessionLimitMin: $sessionLimitMin, ')
          ..write('active: $active, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WellbeingPauseLogsTable extends WellbeingPauseLogs
    with TableInfo<$WellbeingPauseLogsTable, WellbeingPauseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WellbeingPauseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: generateUuidV7,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowUtcEpochMs,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triggerKindMeta = const VerificationMeta(
    'triggerKind',
  );
  @override
  late final GeneratedColumn<String> triggerKind = GeneratedColumn<String>(
    'trigger_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourcePackageMeta = const VerificationMeta(
    'sourcePackage',
  );
  @override
  late final GeneratedColumn<String> sourcePackage = GeneratedColumn<String>(
    'source_package',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    triggerKind,
    sourcePackage,
    durationSec,
    outcome,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wellbeing_pause_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WellbeingPauseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('trigger_kind')) {
      context.handle(
        _triggerKindMeta,
        triggerKind.isAcceptableOrUnknown(
          data['trigger_kind']!,
          _triggerKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerKindMeta);
    }
    if (data.containsKey('source_package')) {
      context.handle(
        _sourcePackageMeta,
        sourcePackage.isAcceptableOrUnknown(
          data['source_package']!,
          _sourcePackageMeta,
        ),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WellbeingPauseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WellbeingPauseLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      triggerKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_kind'],
      )!,
      sourcePackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_package'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  $WellbeingPauseLogsTable createAlias(String alias) {
    return $WellbeingPauseLogsTable(attachedDatabase, alias);
  }
}

class WellbeingPauseLog extends DataClass
    implements Insertable<WellbeingPauseLog> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  /// Origem do registro: `scheduled`, `manual` ou `app_overlay`.
  final String triggerKind;

  /// Pacote Android de origem quando acionado por `app_overlay` (nullable).
  final String? sourcePackage;

  /// Duração em segundos da pausa realizada (ou planejada se pulada/estendida).
  final int durationSec;

  /// Resultado: `completed`, `extended` ou `skipped`.
  final String outcome;

  /// Instante UTC em epoch ms.
  final int loggedAt;
  const WellbeingPauseLog({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.triggerKind,
    this.sourcePackage,
    required this.durationSec,
    required this.outcome,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['trigger_kind'] = Variable<String>(triggerKind);
    if (!nullToAbsent || sourcePackage != null) {
      map['source_package'] = Variable<String>(sourcePackage);
    }
    map['duration_sec'] = Variable<int>(durationSec);
    map['outcome'] = Variable<String>(outcome);
    map['logged_at'] = Variable<int>(loggedAt);
    return map;
  }

  WellbeingPauseLogsCompanion toCompanion(bool nullToAbsent) {
    return WellbeingPauseLogsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      triggerKind: Value(triggerKind),
      sourcePackage: sourcePackage == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePackage),
      durationSec: Value(durationSec),
      outcome: Value(outcome),
      loggedAt: Value(loggedAt),
    );
  }

  factory WellbeingPauseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WellbeingPauseLog(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      triggerKind: serializer.fromJson<String>(json['triggerKind']),
      sourcePackage: serializer.fromJson<String?>(json['sourcePackage']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      outcome: serializer.fromJson<String>(json['outcome']),
      loggedAt: serializer.fromJson<int>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'triggerKind': serializer.toJson<String>(triggerKind),
      'sourcePackage': serializer.toJson<String?>(sourcePackage),
      'durationSec': serializer.toJson<int>(durationSec),
      'outcome': serializer.toJson<String>(outcome),
      'loggedAt': serializer.toJson<int>(loggedAt),
    };
  }

  WellbeingPauseLog copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? triggerKind,
    Value<String?> sourcePackage = const Value.absent(),
    int? durationSec,
    String? outcome,
    int? loggedAt,
  }) => WellbeingPauseLog(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    triggerKind: triggerKind ?? this.triggerKind,
    sourcePackage: sourcePackage.present
        ? sourcePackage.value
        : this.sourcePackage,
    durationSec: durationSec ?? this.durationSec,
    outcome: outcome ?? this.outcome,
    loggedAt: loggedAt ?? this.loggedAt,
  );
  WellbeingPauseLog copyWithCompanion(WellbeingPauseLogsCompanion data) {
    return WellbeingPauseLog(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      triggerKind: data.triggerKind.present
          ? data.triggerKind.value
          : this.triggerKind,
      sourcePackage: data.sourcePackage.present
          ? data.sourcePackage.value
          : this.sourcePackage,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingPauseLog(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('triggerKind: $triggerKind, ')
          ..write('sourcePackage: $sourcePackage, ')
          ..write('durationSec: $durationSec, ')
          ..write('outcome: $outcome, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    triggerKind,
    sourcePackage,
    durationSec,
    outcome,
    loggedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WellbeingPauseLog &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.triggerKind == this.triggerKind &&
          other.sourcePackage == this.sourcePackage &&
          other.durationSec == this.durationSec &&
          other.outcome == this.outcome &&
          other.loggedAt == this.loggedAt);
}

class WellbeingPauseLogsCompanion extends UpdateCompanion<WellbeingPauseLog> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> triggerKind;
  final Value<String?> sourcePackage;
  final Value<int> durationSec;
  final Value<String> outcome;
  final Value<int> loggedAt;
  final Value<int> rowid;
  const WellbeingPauseLogsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.triggerKind = const Value.absent(),
    this.sourcePackage = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.outcome = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WellbeingPauseLogsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String triggerKind,
    this.sourcePackage = const Value.absent(),
    required int durationSec,
    required String outcome,
    required int loggedAt,
    this.rowid = const Value.absent(),
  }) : triggerKind = Value(triggerKind),
       durationSec = Value(durationSec),
       outcome = Value(outcome),
       loggedAt = Value(loggedAt);
  static Insertable<WellbeingPauseLog> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? triggerKind,
    Expression<String>? sourcePackage,
    Expression<int>? durationSec,
    Expression<String>? outcome,
    Expression<int>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (triggerKind != null) 'trigger_kind': triggerKind,
      if (sourcePackage != null) 'source_package': sourcePackage,
      if (durationSec != null) 'duration_sec': durationSec,
      if (outcome != null) 'outcome': outcome,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WellbeingPauseLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? triggerKind,
    Value<String?>? sourcePackage,
    Value<int>? durationSec,
    Value<String>? outcome,
    Value<int>? loggedAt,
    Value<int>? rowid,
  }) {
    return WellbeingPauseLogsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      triggerKind: triggerKind ?? this.triggerKind,
      sourcePackage: sourcePackage ?? this.sourcePackage,
      durationSec: durationSec ?? this.durationSec,
      outcome: outcome ?? this.outcome,
      loggedAt: loggedAt ?? this.loggedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (triggerKind.present) {
      map['trigger_kind'] = Variable<String>(triggerKind.value);
    }
    if (sourcePackage.present) {
      map['source_package'] = Variable<String>(sourcePackage.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WellbeingPauseLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('triggerKind: $triggerKind, ')
          ..write('sourcePackage: $sourcePackage, ')
          ..write('durationSec: $durationSec, ')
          ..write('outcome: $outcome, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $InstalledModulesTable installedModules = $InstalledModulesTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ScheduledNotificationsIndexTable scheduledNotificationsIndex =
      $ScheduledNotificationsIndexTable(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $MedicationSchedulesTable medicationSchedules =
      $MedicationSchedulesTable(this);
  late final $MedicationDosesLogTable medicationDosesLog =
      $MedicationDosesLogTable(this);
  late final $WaterSettingsTable waterSettings = $WaterSettingsTable(this);
  late final $WaterContainersTable waterContainers = $WaterContainersTable(
    this,
  );
  late final $WaterLogsTable waterLogs = $WaterLogsTable(this);
  late final $WorkoutPlansTable workoutPlans = $WorkoutPlansTable(this);
  late final $WorkoutLogsTable workoutLogs = $WorkoutLogsTable(this);
  late final $WellbeingSettingsTable wellbeingSettings =
      $WellbeingSettingsTable(this);
  late final $WellbeingMonitoredAppsTable wellbeingMonitoredApps =
      $WellbeingMonitoredAppsTable(this);
  late final $WellbeingPauseLogsTable wellbeingPauseLogs =
      $WellbeingPauseLogsTable(this);
  late final Index idxSchedNotifModuleStatus = Index(
    'idx_sched_notif_module_status',
    'CREATE INDEX idx_sched_notif_module_status ON scheduled_notifications_index (module_id, status)',
  );
  late final Index idxSchedNotifFor = Index(
    'idx_sched_notif_for',
    'CREATE INDEX idx_sched_notif_for ON scheduled_notifications_index (scheduled_for)',
  );
  late final Index idxMedicationsActiveDeleted = Index(
    'idx_medications_active_deleted',
    'CREATE INDEX idx_medications_active_deleted ON medications (active, deleted_at)',
  );
  late final Index idxMedDosesLogMedSched = Index(
    'idx_med_doses_log_med_sched',
    'CREATE INDEX idx_med_doses_log_med_sched ON medication_doses_log (medication_id, scheduled_at)',
  );
  late final Index idxWaterLogsLoggedAt = Index(
    'idx_water_logs_logged_at',
    'CREATE INDEX idx_water_logs_logged_at ON water_logs (logged_at)',
  );
  late final Index idxWorkoutLogsPerformedAt = Index(
    'idx_workout_logs_performed_at',
    'CREATE INDEX idx_workout_logs_performed_at ON workout_logs (performed_at)',
  );
  late final Index idxWellbeingPauseLogsLoggedAt = Index(
    'idx_wellbeing_pause_logs_logged_at',
    'CREATE INDEX idx_wellbeing_pause_logs_logged_at ON wellbeing_pause_logs (logged_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    installedModules,
    appSettings,
    scheduledNotificationsIndex,
    medications,
    medicationSchedules,
    medicationDosesLog,
    waterSettings,
    waterContainers,
    waterLogs,
    workoutPlans,
    workoutLogs,
    wellbeingSettings,
    wellbeingMonitoredApps,
    wellbeingPauseLogs,
    idxSchedNotifModuleStatus,
    idxSchedNotifFor,
    idxMedicationsActiveDeleted,
    idxMedDosesLogMedSched,
    idxWaterLogsLoggedAt,
    idxWorkoutLogsPerformedAt,
    idxWellbeingPauseLogsLoggedAt,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medications',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medication_schedules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_doses_log', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'water_containers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('water_logs', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_logs', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$InstalledModulesTableCreateCompanionBuilder =
    InstalledModulesCompanion Function({
      required String moduleId,
      Value<bool> enabled,
      Value<int> sortOrder,
      Value<String> configJson,
      Value<int?> enabledAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });
typedef $$InstalledModulesTableUpdateCompanionBuilder =
    InstalledModulesCompanion Function({
      Value<String> moduleId,
      Value<bool> enabled,
      Value<int> sortOrder,
      Value<String> configJson,
      Value<int?> enabledAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$InstalledModulesTableFilterComposer
    extends Composer<_$AppDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enabledAt => $composableBuilder(
    column: $table.enabledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstalledModulesTableOrderingComposer
    extends Composer<_$AppDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabledAt => $composableBuilder(
    column: $table.enabledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstalledModulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstalledModulesTable> {
  $$InstalledModulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get enabledAt =>
      $composableBuilder(column: $table.enabledAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InstalledModulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstalledModulesTable,
          InstalledModule,
          $$InstalledModulesTableFilterComposer,
          $$InstalledModulesTableOrderingComposer,
          $$InstalledModulesTableAnnotationComposer,
          $$InstalledModulesTableCreateCompanionBuilder,
          $$InstalledModulesTableUpdateCompanionBuilder,
          (
            InstalledModule,
            BaseReferences<
              _$AppDatabase,
              $InstalledModulesTable,
              InstalledModule
            >,
          ),
          InstalledModule,
          PrefetchHooks Function()
        > {
  $$InstalledModulesTableTableManager(
    _$AppDatabase db,
    $InstalledModulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstalledModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstalledModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstalledModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> moduleId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int?> enabledAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledModulesCompanion(
                moduleId: moduleId,
                enabled: enabled,
                sortOrder: sortOrder,
                configJson: configJson,
                enabledAt: enabledAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String moduleId,
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int?> enabledAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstalledModulesCompanion.insert(
                moduleId: moduleId,
                enabled: enabled,
                sortOrder: sortOrder,
                configJson: configJson,
                enabledAt: enabledAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstalledModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstalledModulesTable,
      InstalledModule,
      $$InstalledModulesTableFilterComposer,
      $$InstalledModulesTableOrderingComposer,
      $$InstalledModulesTableAnnotationComposer,
      $$InstalledModulesTableCreateCompanionBuilder,
      $$InstalledModulesTableUpdateCompanionBuilder,
      (
        InstalledModule,
        BaseReferences<_$AppDatabase, $InstalledModulesTable, InstalledModule>,
      ),
      InstalledModule,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String valueJson,
      Value<int> updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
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
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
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
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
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
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$ScheduledNotificationsIndexTableCreateCompanionBuilder =
    ScheduledNotificationsIndexCompanion Function({
      Value<int> osNotificationId,
      required String moduleId,
      required String entityId,
      required String occurrenceKey,
      required String profile,
      required int scheduledFor,
      Value<String> status,
      Value<String> payloadJson,
      Value<int> updatedAt,
    });
typedef $$ScheduledNotificationsIndexTableUpdateCompanionBuilder =
    ScheduledNotificationsIndexCompanion Function({
      Value<int> osNotificationId,
      Value<String> moduleId,
      Value<String> entityId,
      Value<String> occurrenceKey,
      Value<String> profile,
      Value<int> scheduledFor,
      Value<String> status,
      Value<String> payloadJson,
      Value<int> updatedAt,
    });

class $$ScheduledNotificationsIndexTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsIndexTable> {
  $$ScheduledNotificationsIndexTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScheduledNotificationsIndexTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsIndexTable> {
  $$ScheduledNotificationsIndexTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleId => $composableBuilder(
    column: $table.moduleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScheduledNotificationsIndexTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduledNotificationsIndexTable> {
  $$ScheduledNotificationsIndexTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get osNotificationId => $composableBuilder(
    column: $table.osNotificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moduleId =>
      $composableBuilder(column: $table.moduleId, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<int> get scheduledFor => $composableBuilder(
    column: $table.scheduledFor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ScheduledNotificationsIndexTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduledNotificationsIndexTable,
          ScheduledNotificationsIndexData,
          $$ScheduledNotificationsIndexTableFilterComposer,
          $$ScheduledNotificationsIndexTableOrderingComposer,
          $$ScheduledNotificationsIndexTableAnnotationComposer,
          $$ScheduledNotificationsIndexTableCreateCompanionBuilder,
          $$ScheduledNotificationsIndexTableUpdateCompanionBuilder,
          (
            ScheduledNotificationsIndexData,
            BaseReferences<
              _$AppDatabase,
              $ScheduledNotificationsIndexTable,
              ScheduledNotificationsIndexData
            >,
          ),
          ScheduledNotificationsIndexData,
          PrefetchHooks Function()
        > {
  $$ScheduledNotificationsIndexTableTableManager(
    _$AppDatabase db,
    $ScheduledNotificationsIndexTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduledNotificationsIndexTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScheduledNotificationsIndexTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduledNotificationsIndexTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> osNotificationId = const Value.absent(),
                Value<String> moduleId = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> occurrenceKey = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<int> scheduledFor = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ScheduledNotificationsIndexCompanion(
                osNotificationId: osNotificationId,
                moduleId: moduleId,
                entityId: entityId,
                occurrenceKey: occurrenceKey,
                profile: profile,
                scheduledFor: scheduledFor,
                status: status,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> osNotificationId = const Value.absent(),
                required String moduleId,
                required String entityId,
                required String occurrenceKey,
                required String profile,
                required int scheduledFor,
                Value<String> status = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ScheduledNotificationsIndexCompanion.insert(
                osNotificationId: osNotificationId,
                moduleId: moduleId,
                entityId: entityId,
                occurrenceKey: occurrenceKey,
                profile: profile,
                scheduledFor: scheduledFor,
                status: status,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScheduledNotificationsIndexTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduledNotificationsIndexTable,
      ScheduledNotificationsIndexData,
      $$ScheduledNotificationsIndexTableFilterComposer,
      $$ScheduledNotificationsIndexTableOrderingComposer,
      $$ScheduledNotificationsIndexTableAnnotationComposer,
      $$ScheduledNotificationsIndexTableCreateCompanionBuilder,
      $$ScheduledNotificationsIndexTableUpdateCompanionBuilder,
      (
        ScheduledNotificationsIndexData,
        BaseReferences<
          _$AppDatabase,
          $ScheduledNotificationsIndexTable,
          ScheduledNotificationsIndexData
        >,
      ),
      ScheduledNotificationsIndexData,
      PrefetchHooks Function()
    >;
typedef $$MedicationsTableCreateCompanionBuilder =
    MedicationsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String name,
      required double dosageAmount,
      required String dosageUnit,
      Value<String> instruction,
      Value<String?> notes,
      Value<String> colorToken,
      Value<bool> stockEnabled,
      Value<double> stockQuantity,
      Value<double> stockLowThreshold,
      Value<bool> stockAlertSent,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$MedicationsTableUpdateCompanionBuilder =
    MedicationsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> name,
      Value<double> dosageAmount,
      Value<String> dosageUnit,
      Value<String> instruction,
      Value<String?> notes,
      Value<String> colorToken,
      Value<bool> stockEnabled,
      Value<double> stockQuantity,
      Value<double> stockLowThreshold,
      Value<bool> stockAlertSent,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$MedicationsTableReferences
    extends BaseReferences<_$AppDatabase, $MedicationsTable, Medication> {
  $$MedicationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $MedicationSchedulesTable,
    List<MedicationSchedule>
  >
  _medicationSchedulesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationSchedules,
        aliasName: $_aliasNameGenerator(
          db.medications.id,
          db.medicationSchedules.medicationId,
        ),
      );

  $$MedicationSchedulesTableProcessedTableManager get medicationSchedulesRefs {
    final manager = $$MedicationSchedulesTableTableManager(
      $_db,
      $_db.medicationSchedules,
    ).filter((f) => f.medicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationSchedulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MedicationDosesLogTable,
    List<MedicationDosesLogData>
  >
  _medicationDosesLogRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationDosesLog,
        aliasName: $_aliasNameGenerator(
          db.medications.id,
          db.medicationDosesLog.medicationId,
        ),
      );

  $$MedicationDosesLogTableProcessedTableManager get medicationDosesLogRefs {
    final manager = $$MedicationDosesLogTableTableManager(
      $_db,
      $_db.medicationDosesLog,
    ).filter((f) => f.medicationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationDosesLogRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dosageAmount => $composableBuilder(
    column: $table.dosageAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosageUnit => $composableBuilder(
    column: $table.dosageUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stockEnabled => $composableBuilder(
    column: $table.stockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockQuantity => $composableBuilder(
    column: $table.stockQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockLowThreshold => $composableBuilder(
    column: $table.stockLowThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stockAlertSent => $composableBuilder(
    column: $table.stockAlertSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> medicationSchedulesRefs(
    Expression<bool> Function($$MedicationSchedulesTableFilterComposer f) f,
  ) {
    final $$MedicationSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationSchedules,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.medicationSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicationDosesLogRefs(
    Expression<bool> Function($$MedicationDosesLogTableFilterComposer f) f,
  ) {
    final $$MedicationDosesLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDosesLog,
      getReferencedColumn: (t) => t.medicationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesLogTableFilterComposer(
            $db: $db,
            $table: $db.medicationDosesLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dosageAmount => $composableBuilder(
    column: $table.dosageAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosageUnit => $composableBuilder(
    column: $table.dosageUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stockEnabled => $composableBuilder(
    column: $table.stockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockQuantity => $composableBuilder(
    column: $table.stockQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockLowThreshold => $composableBuilder(
    column: $table.stockLowThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stockAlertSent => $composableBuilder(
    column: $table.stockAlertSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get dosageAmount => $composableBuilder(
    column: $table.dosageAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dosageUnit => $composableBuilder(
    column: $table.dosageUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instruction => $composableBuilder(
    column: $table.instruction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get colorToken => $composableBuilder(
    column: $table.colorToken,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get stockEnabled => $composableBuilder(
    column: $table.stockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stockQuantity => $composableBuilder(
    column: $table.stockQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stockLowThreshold => $composableBuilder(
    column: $table.stockLowThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get stockAlertSent => $composableBuilder(
    column: $table.stockAlertSent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> medicationSchedulesRefs<T extends Object>(
    Expression<T> Function($$MedicationSchedulesTableAnnotationComposer a) f,
  ) {
    final $$MedicationSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.medicationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> medicationDosesLogRefs<T extends Object>(
    Expression<T> Function($$MedicationDosesLogTableAnnotationComposer a) f,
  ) {
    final $$MedicationDosesLogTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationDosesLog,
          getReferencedColumn: (t) => t.medicationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationDosesLogTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationDosesLog,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationsTable,
          Medication,
          $$MedicationsTableFilterComposer,
          $$MedicationsTableOrderingComposer,
          $$MedicationsTableAnnotationComposer,
          $$MedicationsTableCreateCompanionBuilder,
          $$MedicationsTableUpdateCompanionBuilder,
          (Medication, $$MedicationsTableReferences),
          Medication,
          PrefetchHooks Function({
            bool medicationSchedulesRefs,
            bool medicationDosesLogRefs,
          })
        > {
  $$MedicationsTableTableManager(_$AppDatabase db, $MedicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> dosageAmount = const Value.absent(),
                Value<String> dosageUnit = const Value.absent(),
                Value<String> instruction = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> colorToken = const Value.absent(),
                Value<bool> stockEnabled = const Value.absent(),
                Value<double> stockQuantity = const Value.absent(),
                Value<double> stockLowThreshold = const Value.absent(),
                Value<bool> stockAlertSent = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                dosageAmount: dosageAmount,
                dosageUnit: dosageUnit,
                instruction: instruction,
                notes: notes,
                colorToken: colorToken,
                stockEnabled: stockEnabled,
                stockQuantity: stockQuantity,
                stockLowThreshold: stockLowThreshold,
                stockAlertSent: stockAlertSent,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required double dosageAmount,
                required String dosageUnit,
                Value<String> instruction = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> colorToken = const Value.absent(),
                Value<bool> stockEnabled = const Value.absent(),
                Value<double> stockQuantity = const Value.absent(),
                Value<double> stockLowThreshold = const Value.absent(),
                Value<bool> stockAlertSent = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                dosageAmount: dosageAmount,
                dosageUnit: dosageUnit,
                instruction: instruction,
                notes: notes,
                colorToken: colorToken,
                stockEnabled: stockEnabled,
                stockQuantity: stockQuantity,
                stockLowThreshold: stockLowThreshold,
                stockAlertSent: stockAlertSent,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MedicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                medicationSchedulesRefs = false,
                medicationDosesLogRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationSchedulesRefs) db.medicationSchedules,
                    if (medicationDosesLogRefs) db.medicationDosesLog,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationSchedulesRefs)
                        await $_getPrefetchedData<
                          Medication,
                          $MedicationsTable,
                          MedicationSchedule
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationsTableReferences
                              ._medicationSchedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationSchedulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.medicationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (medicationDosesLogRefs)
                        await $_getPrefetchedData<
                          Medication,
                          $MedicationsTable,
                          MedicationDosesLogData
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationsTableReferences
                              ._medicationDosesLogRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationDosesLogRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.medicationId == item.id,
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

typedef $$MedicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationsTable,
      Medication,
      $$MedicationsTableFilterComposer,
      $$MedicationsTableOrderingComposer,
      $$MedicationsTableAnnotationComposer,
      $$MedicationsTableCreateCompanionBuilder,
      $$MedicationsTableUpdateCompanionBuilder,
      (Medication, $$MedicationsTableReferences),
      Medication,
      PrefetchHooks Function({
        bool medicationSchedulesRefs,
        bool medicationDosesLogRefs,
      })
    >;
typedef $$MedicationSchedulesTableCreateCompanionBuilder =
    MedicationSchedulesCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String medicationId,
      required String scheduleKind,
      Value<String> timesJson,
      Value<int?> intervalHours,
      Value<int?> weekdaysMask,
      required String startDate,
      Value<String?> endDate,
      Value<int?> cycleDays,
      Value<double> doseQuantity,
      Value<String> notificationProfile,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$MedicationSchedulesTableUpdateCompanionBuilder =
    MedicationSchedulesCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> medicationId,
      Value<String> scheduleKind,
      Value<String> timesJson,
      Value<int?> intervalHours,
      Value<int?> weekdaysMask,
      Value<String> startDate,
      Value<String?> endDate,
      Value<int?> cycleDays,
      Value<double> doseQuantity,
      Value<String> notificationProfile,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$MedicationSchedulesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicationSchedulesTable,
          MedicationSchedule
        > {
  $$MedicationSchedulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) =>
      db.medications.createAlias(
        $_aliasNameGenerator(
          db.medicationSchedules.medicationId,
          db.medications.id,
        ),
      );

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<String>('medication_id')!;

    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $MedicationDosesLogTable,
    List<MedicationDosesLogData>
  >
  _medicationDosesLogRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationDosesLog,
        aliasName: $_aliasNameGenerator(
          db.medicationSchedules.id,
          db.medicationDosesLog.scheduleId,
        ),
      );

  $$MedicationDosesLogTableProcessedTableManager get medicationDosesLogRefs {
    final manager = $$MedicationDosesLogTableTableManager(
      $_db,
      $_db.medicationDosesLog,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationDosesLogRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicationSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleKind => $composableBuilder(
    column: $table.scheduleKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timesJson => $composableBuilder(
    column: $table.timesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleDays => $composableBuilder(
    column: $table.cycleDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationProfile => $composableBuilder(
    column: $table.notificationProfile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicationDosesLogRefs(
    Expression<bool> Function($$MedicationDosesLogTableFilterComposer f) f,
  ) {
    final $$MedicationDosesLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationDosesLog,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationDosesLogTableFilterComposer(
            $db: $db,
            $table: $db.medicationDosesLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicationSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleKind => $composableBuilder(
    column: $table.scheduleKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timesJson => $composableBuilder(
    column: $table.timesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleDays => $composableBuilder(
    column: $table.cycleDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationProfile => $composableBuilder(
    column: $table.notificationProfile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationSchedulesTable> {
  $$MedicationSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get scheduleKind => $composableBuilder(
    column: $table.scheduleKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timesJson =>
      $composableBuilder(column: $table.timesJson, builder: (column) => column);

  GeneratedColumn<int> get intervalHours => $composableBuilder(
    column: $table.intervalHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get cycleDays =>
      $composableBuilder(column: $table.cycleDays, builder: (column) => column);

  GeneratedColumn<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notificationProfile => $composableBuilder(
    column: $table.notificationProfile,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicationDosesLogRefs<T extends Object>(
    Expression<T> Function($$MedicationDosesLogTableAnnotationComposer a) f,
  ) {
    final $$MedicationDosesLogTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationDosesLog,
          getReferencedColumn: (t) => t.scheduleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationDosesLogTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationDosesLog,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicationSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationSchedulesTable,
          MedicationSchedule,
          $$MedicationSchedulesTableFilterComposer,
          $$MedicationSchedulesTableOrderingComposer,
          $$MedicationSchedulesTableAnnotationComposer,
          $$MedicationSchedulesTableCreateCompanionBuilder,
          $$MedicationSchedulesTableUpdateCompanionBuilder,
          (MedicationSchedule, $$MedicationSchedulesTableReferences),
          MedicationSchedule,
          PrefetchHooks Function({
            bool medicationId,
            bool medicationDosesLogRefs,
          })
        > {
  $$MedicationSchedulesTableTableManager(
    _$AppDatabase db,
    $MedicationSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationSchedulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MedicationSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> medicationId = const Value.absent(),
                Value<String> scheduleKind = const Value.absent(),
                Value<String> timesJson = const Value.absent(),
                Value<int?> intervalHours = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<int?> cycleDays = const Value.absent(),
                Value<double> doseQuantity = const Value.absent(),
                Value<String> notificationProfile = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationSchedulesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                medicationId: medicationId,
                scheduleKind: scheduleKind,
                timesJson: timesJson,
                intervalHours: intervalHours,
                weekdaysMask: weekdaysMask,
                startDate: startDate,
                endDate: endDate,
                cycleDays: cycleDays,
                doseQuantity: doseQuantity,
                notificationProfile: notificationProfile,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String medicationId,
                required String scheduleKind,
                Value<String> timesJson = const Value.absent(),
                Value<int?> intervalHours = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                Value<int?> cycleDays = const Value.absent(),
                Value<double> doseQuantity = const Value.absent(),
                Value<String> notificationProfile = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationSchedulesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                medicationId: medicationId,
                scheduleKind: scheduleKind,
                timesJson: timesJson,
                intervalHours: intervalHours,
                weekdaysMask: weekdaysMask,
                startDate: startDate,
                endDate: endDate,
                cycleDays: cycleDays,
                doseQuantity: doseQuantity,
                notificationProfile: notificationProfile,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MedicationSchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({medicationId = false, medicationDosesLogRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationDosesLogRefs) db.medicationDosesLog,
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
                        if (medicationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.medicationId,
                                    referencedTable:
                                        $$MedicationSchedulesTableReferences
                                            ._medicationIdTable(db),
                                    referencedColumn:
                                        $$MedicationSchedulesTableReferences
                                            ._medicationIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationDosesLogRefs)
                        await $_getPrefetchedData<
                          MedicationSchedule,
                          $MedicationSchedulesTable,
                          MedicationDosesLogData
                        >(
                          currentTable: table,
                          referencedTable: $$MedicationSchedulesTableReferences
                              ._medicationDosesLogRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicationSchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationDosesLogRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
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

typedef $$MedicationSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationSchedulesTable,
      MedicationSchedule,
      $$MedicationSchedulesTableFilterComposer,
      $$MedicationSchedulesTableOrderingComposer,
      $$MedicationSchedulesTableAnnotationComposer,
      $$MedicationSchedulesTableCreateCompanionBuilder,
      $$MedicationSchedulesTableUpdateCompanionBuilder,
      (MedicationSchedule, $$MedicationSchedulesTableReferences),
      MedicationSchedule,
      PrefetchHooks Function({bool medicationId, bool medicationDosesLogRefs})
    >;
typedef $$MedicationDosesLogTableCreateCompanionBuilder =
    MedicationDosesLogCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String medicationId,
      Value<String?> scheduleId,
      Value<int?> scheduledAt,
      Value<int?> takenAt,
      required String status,
      Value<double> doseQuantity,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$MedicationDosesLogTableUpdateCompanionBuilder =
    MedicationDosesLogCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> medicationId,
      Value<String?> scheduleId,
      Value<int?> scheduledAt,
      Value<int?> takenAt,
      Value<String> status,
      Value<double> doseQuantity,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$MedicationDosesLogTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MedicationDosesLogTable,
          MedicationDosesLogData
        > {
  $$MedicationDosesLogTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MedicationsTable _medicationIdTable(_$AppDatabase db) =>
      db.medications.createAlias(
        $_aliasNameGenerator(
          db.medicationDosesLog.medicationId,
          db.medications.id,
        ),
      );

  $$MedicationsTableProcessedTableManager get medicationId {
    final $_column = $_itemColumn<String>('medication_id')!;

    final manager = $$MedicationsTableTableManager(
      $_db,
      $_db.medications,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicationSchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.medicationSchedules.createAlias(
        $_aliasNameGenerator(
          db.medicationDosesLog.scheduleId,
          db.medicationSchedules.id,
        ),
      );

  $$MedicationSchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<String>('schedule_id');
    if ($_column == null) return null;
    final manager = $$MedicationSchedulesTableTableManager(
      $_db,
      $_db.medicationSchedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicationDosesLogTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationDosesLogTable> {
  $$MedicationDosesLogTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$MedicationsTableFilterComposer get medicationId {
    final $$MedicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableFilterComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationSchedulesTableFilterComposer get scheduleId {
    final $$MedicationSchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.medicationSchedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationSchedulesTableFilterComposer(
            $db: $db,
            $table: $db.medicationSchedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationDosesLogTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationDosesLogTable> {
  $$MedicationDosesLogTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$MedicationsTableOrderingComposer get medicationId {
    final $$MedicationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableOrderingComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationSchedulesTableOrderingComposer get scheduleId {
    final $$MedicationSchedulesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableOrderingComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MedicationDosesLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationDosesLogTable> {
  $$MedicationDosesLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get doseQuantity => $composableBuilder(
    column: $table.doseQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$MedicationsTableAnnotationComposer get medicationId {
    final $$MedicationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicationId,
      referencedTable: $db.medications,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationsTableAnnotationComposer(
            $db: $db,
            $table: $db.medications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicationSchedulesTableAnnotationComposer get scheduleId {
    final $$MedicationSchedulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.scheduleId,
          referencedTable: $db.medicationSchedules,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationSchedulesTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationSchedules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MedicationDosesLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationDosesLogTable,
          MedicationDosesLogData,
          $$MedicationDosesLogTableFilterComposer,
          $$MedicationDosesLogTableOrderingComposer,
          $$MedicationDosesLogTableAnnotationComposer,
          $$MedicationDosesLogTableCreateCompanionBuilder,
          $$MedicationDosesLogTableUpdateCompanionBuilder,
          (MedicationDosesLogData, $$MedicationDosesLogTableReferences),
          MedicationDosesLogData,
          PrefetchHooks Function({bool medicationId, bool scheduleId})
        > {
  $$MedicationDosesLogTableTableManager(
    _$AppDatabase db,
    $MedicationDosesLogTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationDosesLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationDosesLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationDosesLogTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> medicationId = const Value.absent(),
                Value<String?> scheduleId = const Value.absent(),
                Value<int?> scheduledAt = const Value.absent(),
                Value<int?> takenAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> doseQuantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationDosesLogCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                medicationId: medicationId,
                scheduleId: scheduleId,
                scheduledAt: scheduledAt,
                takenAt: takenAt,
                status: status,
                doseQuantity: doseQuantity,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String medicationId,
                Value<String?> scheduleId = const Value.absent(),
                Value<int?> scheduledAt = const Value.absent(),
                Value<int?> takenAt = const Value.absent(),
                required String status,
                Value<double> doseQuantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationDosesLogCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                medicationId: medicationId,
                scheduleId: scheduleId,
                scheduledAt: scheduledAt,
                takenAt: takenAt,
                status: status,
                doseQuantity: doseQuantity,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MedicationDosesLogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({medicationId = false, scheduleId = false}) {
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
                    if (medicationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.medicationId,
                                referencedTable:
                                    $$MedicationDosesLogTableReferences
                                        ._medicationIdTable(db),
                                referencedColumn:
                                    $$MedicationDosesLogTableReferences
                                        ._medicationIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (scheduleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scheduleId,
                                referencedTable:
                                    $$MedicationDosesLogTableReferences
                                        ._scheduleIdTable(db),
                                referencedColumn:
                                    $$MedicationDosesLogTableReferences
                                        ._scheduleIdTable(db)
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

typedef $$MedicationDosesLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationDosesLogTable,
      MedicationDosesLogData,
      $$MedicationDosesLogTableFilterComposer,
      $$MedicationDosesLogTableOrderingComposer,
      $$MedicationDosesLogTableAnnotationComposer,
      $$MedicationDosesLogTableCreateCompanionBuilder,
      $$MedicationDosesLogTableUpdateCompanionBuilder,
      (MedicationDosesLogData, $$MedicationDosesLogTableReferences),
      MedicationDosesLogData,
      PrefetchHooks Function({bool medicationId, bool scheduleId})
    >;
typedef $$WaterSettingsTableCreateCompanionBuilder =
    WaterSettingsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> dailyGoalMl,
      Value<int> wakeTimeMin,
      Value<int> sleepTimeMin,
      Value<int> reminderIntervalMin,
      Value<bool> silenceWhenGoalMet,
      Value<int> rowid,
    });
typedef $$WaterSettingsTableUpdateCompanionBuilder =
    WaterSettingsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> dailyGoalMl,
      Value<int> wakeTimeMin,
      Value<int> sleepTimeMin,
      Value<int> reminderIntervalMin,
      Value<bool> silenceWhenGoalMet,
      Value<int> rowid,
    });

class $$WaterSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterSettingsTable> {
  $$WaterSettingsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyGoalMl => $composableBuilder(
    column: $table.dailyGoalMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wakeTimeMin => $composableBuilder(
    column: $table.wakeTimeMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepTimeMin => $composableBuilder(
    column: $table.sleepTimeMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderIntervalMin => $composableBuilder(
    column: $table.reminderIntervalMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silenceWhenGoalMet => $composableBuilder(
    column: $table.silenceWhenGoalMet,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterSettingsTable> {
  $$WaterSettingsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyGoalMl => $composableBuilder(
    column: $table.dailyGoalMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wakeTimeMin => $composableBuilder(
    column: $table.wakeTimeMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepTimeMin => $composableBuilder(
    column: $table.sleepTimeMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderIntervalMin => $composableBuilder(
    column: $table.reminderIntervalMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silenceWhenGoalMet => $composableBuilder(
    column: $table.silenceWhenGoalMet,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterSettingsTable> {
  $$WaterSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get dailyGoalMl => $composableBuilder(
    column: $table.dailyGoalMl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wakeTimeMin => $composableBuilder(
    column: $table.wakeTimeMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepTimeMin => $composableBuilder(
    column: $table.sleepTimeMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderIntervalMin => $composableBuilder(
    column: $table.reminderIntervalMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silenceWhenGoalMet => $composableBuilder(
    column: $table.silenceWhenGoalMet,
    builder: (column) => column,
  );
}

class $$WaterSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterSettingsTable,
          WaterSetting,
          $$WaterSettingsTableFilterComposer,
          $$WaterSettingsTableOrderingComposer,
          $$WaterSettingsTableAnnotationComposer,
          $$WaterSettingsTableCreateCompanionBuilder,
          $$WaterSettingsTableUpdateCompanionBuilder,
          (
            WaterSetting,
            BaseReferences<_$AppDatabase, $WaterSettingsTable, WaterSetting>,
          ),
          WaterSetting,
          PrefetchHooks Function()
        > {
  $$WaterSettingsTableTableManager(_$AppDatabase db, $WaterSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> dailyGoalMl = const Value.absent(),
                Value<int> wakeTimeMin = const Value.absent(),
                Value<int> sleepTimeMin = const Value.absent(),
                Value<int> reminderIntervalMin = const Value.absent(),
                Value<bool> silenceWhenGoalMet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterSettingsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dailyGoalMl: dailyGoalMl,
                wakeTimeMin: wakeTimeMin,
                sleepTimeMin: sleepTimeMin,
                reminderIntervalMin: reminderIntervalMin,
                silenceWhenGoalMet: silenceWhenGoalMet,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> dailyGoalMl = const Value.absent(),
                Value<int> wakeTimeMin = const Value.absent(),
                Value<int> sleepTimeMin = const Value.absent(),
                Value<int> reminderIntervalMin = const Value.absent(),
                Value<bool> silenceWhenGoalMet = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterSettingsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                dailyGoalMl: dailyGoalMl,
                wakeTimeMin: wakeTimeMin,
                sleepTimeMin: sleepTimeMin,
                reminderIntervalMin: reminderIntervalMin,
                silenceWhenGoalMet: silenceWhenGoalMet,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterSettingsTable,
      WaterSetting,
      $$WaterSettingsTableFilterComposer,
      $$WaterSettingsTableOrderingComposer,
      $$WaterSettingsTableAnnotationComposer,
      $$WaterSettingsTableCreateCompanionBuilder,
      $$WaterSettingsTableUpdateCompanionBuilder,
      (
        WaterSetting,
        BaseReferences<_$AppDatabase, $WaterSettingsTable, WaterSetting>,
      ),
      WaterSetting,
      PrefetchHooks Function()
    >;
typedef $$WaterContainersTableCreateCompanionBuilder =
    WaterContainersCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String label,
      required int volumeMl,
      Value<String> iconKey,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$WaterContainersTableUpdateCompanionBuilder =
    WaterContainersCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> label,
      Value<int> volumeMl,
      Value<String> iconKey,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$WaterContainersTableReferences
    extends
        BaseReferences<_$AppDatabase, $WaterContainersTable, WaterContainer> {
  $$WaterContainersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$WaterLogsTable, List<WaterLog>>
  _waterLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.waterLogs,
    aliasName: $_aliasNameGenerator(
      db.waterContainers.id,
      db.waterLogs.containerId,
    ),
  );

  $$WaterLogsTableProcessedTableManager get waterLogsRefs {
    final manager = $$WaterLogsTableTableManager(
      $_db,
      $_db.waterLogs,
    ).filter((f) => f.containerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_waterLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WaterContainersTableFilterComposer
    extends Composer<_$AppDatabase, $WaterContainersTable> {
  $$WaterContainersTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> waterLogsRefs(
    Expression<bool> Function($$WaterLogsTableFilterComposer f) f,
  ) {
    final $$WaterLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.waterLogs,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WaterLogsTableFilterComposer(
            $db: $db,
            $table: $db.waterLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WaterContainersTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterContainersTable> {
  $$WaterContainersTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterContainersTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterContainersTable> {
  $$WaterContainersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get volumeMl =>
      $composableBuilder(column: $table.volumeMl, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> waterLogsRefs<T extends Object>(
    Expression<T> Function($$WaterLogsTableAnnotationComposer a) f,
  ) {
    final $$WaterLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.waterLogs,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WaterLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.waterLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WaterContainersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterContainersTable,
          WaterContainer,
          $$WaterContainersTableFilterComposer,
          $$WaterContainersTableOrderingComposer,
          $$WaterContainersTableAnnotationComposer,
          $$WaterContainersTableCreateCompanionBuilder,
          $$WaterContainersTableUpdateCompanionBuilder,
          (WaterContainer, $$WaterContainersTableReferences),
          WaterContainer,
          PrefetchHooks Function({bool waterLogsRefs})
        > {
  $$WaterContainersTableTableManager(
    _$AppDatabase db,
    $WaterContainersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterContainersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterContainersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterContainersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> volumeMl = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterContainersCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                label: label,
                volumeMl: volumeMl,
                iconKey: iconKey,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String label,
                required int volumeMl,
                Value<String> iconKey = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterContainersCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                label: label,
                volumeMl: volumeMl,
                iconKey: iconKey,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WaterContainersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({waterLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (waterLogsRefs) db.waterLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (waterLogsRefs)
                    await $_getPrefetchedData<
                      WaterContainer,
                      $WaterContainersTable,
                      WaterLog
                    >(
                      currentTable: table,
                      referencedTable: $$WaterContainersTableReferences
                          ._waterLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WaterContainersTableReferences(
                            db,
                            table,
                            p0,
                          ).waterLogsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.containerId == item.id,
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

typedef $$WaterContainersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterContainersTable,
      WaterContainer,
      $$WaterContainersTableFilterComposer,
      $$WaterContainersTableOrderingComposer,
      $$WaterContainersTableAnnotationComposer,
      $$WaterContainersTableCreateCompanionBuilder,
      $$WaterContainersTableUpdateCompanionBuilder,
      (WaterContainer, $$WaterContainersTableReferences),
      WaterContainer,
      PrefetchHooks Function({bool waterLogsRefs})
    >;
typedef $$WaterLogsTableCreateCompanionBuilder =
    WaterLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String?> containerId,
      required int volumeMl,
      required int loggedAt,
      Value<int> rowid,
    });
typedef $$WaterLogsTableUpdateCompanionBuilder =
    WaterLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String?> containerId,
      Value<int> volumeMl,
      Value<int> loggedAt,
      Value<int> rowid,
    });

final class $$WaterLogsTableReferences
    extends BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLog> {
  $$WaterLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WaterContainersTable _containerIdTable(_$AppDatabase db) =>
      db.waterContainers.createAlias(
        $_aliasNameGenerator(db.waterLogs.containerId, db.waterContainers.id),
      );

  $$WaterContainersTableProcessedTableManager? get containerId {
    final $_column = $_itemColumn<String>('container_id');
    if ($_column == null) return null;
    final manager = $$WaterContainersTableTableManager(
      $_db,
      $_db.waterContainers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_containerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WaterLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WaterContainersTableFilterComposer get containerId {
    final $$WaterContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.waterContainers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WaterContainersTableFilterComposer(
            $db: $db,
            $table: $db.waterContainers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WaterLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeMl => $composableBuilder(
    column: $table.volumeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WaterContainersTableOrderingComposer get containerId {
    final $$WaterContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.waterContainers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WaterContainersTableOrderingComposer(
            $db: $db,
            $table: $db.waterContainers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WaterLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get volumeMl =>
      $composableBuilder(column: $table.volumeMl, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  $$WaterContainersTableAnnotationComposer get containerId {
    final $$WaterContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.waterContainers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WaterContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.waterContainers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WaterLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterLogsTable,
          WaterLog,
          $$WaterLogsTableFilterComposer,
          $$WaterLogsTableOrderingComposer,
          $$WaterLogsTableAnnotationComposer,
          $$WaterLogsTableCreateCompanionBuilder,
          $$WaterLogsTableUpdateCompanionBuilder,
          (WaterLog, $$WaterLogsTableReferences),
          WaterLog,
          PrefetchHooks Function({bool containerId})
        > {
  $$WaterLogsTableTableManager(_$AppDatabase db, $WaterLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> containerId = const Value.absent(),
                Value<int> volumeMl = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterLogsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                containerId: containerId,
                volumeMl: volumeMl,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> containerId = const Value.absent(),
                required int volumeMl,
                required int loggedAt,
                Value<int> rowid = const Value.absent(),
              }) => WaterLogsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                containerId: containerId,
                volumeMl: volumeMl,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WaterLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({containerId = false}) {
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
                    if (containerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.containerId,
                                referencedTable: $$WaterLogsTableReferences
                                    ._containerIdTable(db),
                                referencedColumn: $$WaterLogsTableReferences
                                    ._containerIdTable(db)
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

typedef $$WaterLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterLogsTable,
      WaterLog,
      $$WaterLogsTableFilterComposer,
      $$WaterLogsTableOrderingComposer,
      $$WaterLogsTableAnnotationComposer,
      $$WaterLogsTableCreateCompanionBuilder,
      $$WaterLogsTableUpdateCompanionBuilder,
      (WaterLog, $$WaterLogsTableReferences),
      WaterLog,
      PrefetchHooks Function({bool containerId})
    >;
typedef $$WorkoutPlansTableCreateCompanionBuilder =
    WorkoutPlansCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String name,
      required String modality,
      Value<String> goalKind,
      Value<int?> weekdaysMask,
      Value<int?> weeklyTargetCount,
      Value<int> targetDurationMin,
      Value<int?> reminderTimeMin,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$WorkoutPlansTableUpdateCompanionBuilder =
    WorkoutPlansCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> name,
      Value<String> modality,
      Value<String> goalKind,
      Value<int?> weekdaysMask,
      Value<int?> weeklyTargetCount,
      Value<int> targetDurationMin,
      Value<int?> reminderTimeMin,
      Value<bool> active,
      Value<int> rowid,
    });

final class $$WorkoutPlansTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutPlansTable, WorkoutPlan> {
  $$WorkoutPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutLogsTable, List<WorkoutLog>>
  _workoutLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutLogs,
    aliasName: $_aliasNameGenerator(db.workoutPlans.id, db.workoutLogs.planId),
  );

  $$WorkoutLogsTableProcessedTableManager get workoutLogsRefs {
    final manager = $$WorkoutLogsTableTableManager(
      $_db,
      $_db.workoutLogs,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutPlansTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goalKind => $composableBuilder(
    column: $table.goalKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetDurationMin => $composableBuilder(
    column: $table.targetDurationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderTimeMin => $composableBuilder(
    column: $table.reminderTimeMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutLogsRefs(
    Expression<bool> Function($$WorkoutLogsTableFilterComposer f) f,
  ) {
    final $$WorkoutLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutLogs,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutLogsTableFilterComposer(
            $db: $db,
            $table: $db.workoutLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goalKind => $composableBuilder(
    column: $table.goalKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetDurationMin => $composableBuilder(
    column: $table.targetDurationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderTimeMin => $composableBuilder(
    column: $table.reminderTimeMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get modality =>
      $composableBuilder(column: $table.modality, builder: (column) => column);

  GeneratedColumn<String> get goalKind =>
      $composableBuilder(column: $table.goalKind, builder: (column) => column);

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyTargetCount => $composableBuilder(
    column: $table.weeklyTargetCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetDurationMin => $composableBuilder(
    column: $table.targetDurationMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderTimeMin => $composableBuilder(
    column: $table.reminderTimeMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  Expression<T> workoutLogsRefs<T extends Object>(
    Expression<T> Function($$WorkoutLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutLogs,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutPlansTable,
          WorkoutPlan,
          $$WorkoutPlansTableFilterComposer,
          $$WorkoutPlansTableOrderingComposer,
          $$WorkoutPlansTableAnnotationComposer,
          $$WorkoutPlansTableCreateCompanionBuilder,
          $$WorkoutPlansTableUpdateCompanionBuilder,
          (WorkoutPlan, $$WorkoutPlansTableReferences),
          WorkoutPlan,
          PrefetchHooks Function({bool workoutLogsRefs})
        > {
  $$WorkoutPlansTableTableManager(_$AppDatabase db, $WorkoutPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> modality = const Value.absent(),
                Value<String> goalKind = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> weeklyTargetCount = const Value.absent(),
                Value<int> targetDurationMin = const Value.absent(),
                Value<int?> reminderTimeMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlansCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                modality: modality,
                goalKind: goalKind,
                weekdaysMask: weekdaysMask,
                weeklyTargetCount: weeklyTargetCount,
                targetDurationMin: targetDurationMin,
                reminderTimeMin: reminderTimeMin,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required String modality,
                Value<String> goalKind = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> weeklyTargetCount = const Value.absent(),
                Value<int> targetDurationMin = const Value.absent(),
                Value<int?> reminderTimeMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlansCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                modality: modality,
                goalKind: goalKind,
                weekdaysMask: weekdaysMask,
                weeklyTargetCount: weeklyTargetCount,
                targetDurationMin: targetDurationMin,
                reminderTimeMin: reminderTimeMin,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WorkoutPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (workoutLogsRefs) db.workoutLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutLogsRefs)
                    await $_getPrefetchedData<
                      WorkoutPlan,
                      $WorkoutPlansTable,
                      WorkoutLog
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutPlansTableReferences
                          ._workoutLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).workoutLogsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.planId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutPlansTable,
      WorkoutPlan,
      $$WorkoutPlansTableFilterComposer,
      $$WorkoutPlansTableOrderingComposer,
      $$WorkoutPlansTableAnnotationComposer,
      $$WorkoutPlansTableCreateCompanionBuilder,
      $$WorkoutPlansTableUpdateCompanionBuilder,
      (WorkoutPlan, $$WorkoutPlansTableReferences),
      WorkoutPlan,
      PrefetchHooks Function({bool workoutLogsRefs})
    >;
typedef $$WorkoutLogsTableCreateCompanionBuilder =
    WorkoutLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String?> planId,
      required String modality,
      required int performedAt,
      required int durationMin,
      Value<int> effortRpe,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$WorkoutLogsTableUpdateCompanionBuilder =
    WorkoutLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String?> planId,
      Value<String> modality,
      Value<int> performedAt,
      Value<int> durationMin,
      Value<int> effortRpe,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$WorkoutLogsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutLogsTable, WorkoutLog> {
  $$WorkoutLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutPlansTable _planIdTable(_$AppDatabase db) =>
      db.workoutPlans.createAlias(
        $_aliasNameGenerator(db.workoutLogs.planId, db.workoutPlans.id),
      );

  $$WorkoutPlansTableProcessedTableManager? get planId {
    final $_column = $_itemColumn<String>('plan_id');
    if ($_column == null) return null;
    final manager = $$WorkoutPlansTableTableManager(
      $_db,
      $_db.workoutPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effortRpe => $composableBuilder(
    column: $table.effortRpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutPlansTableFilterComposer get planId {
    final $$WorkoutPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modality => $composableBuilder(
    column: $table.modality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effortRpe => $composableBuilder(
    column: $table.effortRpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutPlansTableOrderingComposer get planId {
    final $$WorkoutPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableOrderingComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutLogsTable> {
  $$WorkoutLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get modality =>
      $composableBuilder(column: $table.modality, builder: (column) => column);

  GeneratedColumn<int> get performedAt => $composableBuilder(
    column: $table.performedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get effortRpe =>
      $composableBuilder(column: $table.effortRpe, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$WorkoutPlansTableAnnotationComposer get planId {
    final $$WorkoutPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutLogsTable,
          WorkoutLog,
          $$WorkoutLogsTableFilterComposer,
          $$WorkoutLogsTableOrderingComposer,
          $$WorkoutLogsTableAnnotationComposer,
          $$WorkoutLogsTableCreateCompanionBuilder,
          $$WorkoutLogsTableUpdateCompanionBuilder,
          (WorkoutLog, $$WorkoutLogsTableReferences),
          WorkoutLog,
          PrefetchHooks Function({bool planId})
        > {
  $$WorkoutLogsTableTableManager(_$AppDatabase db, $WorkoutLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> planId = const Value.absent(),
                Value<String> modality = const Value.absent(),
                Value<int> performedAt = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<int> effortRpe = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutLogsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                modality: modality,
                performedAt: performedAt,
                durationMin: durationMin,
                effortRpe: effortRpe,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String?> planId = const Value.absent(),
                required String modality,
                required int performedAt,
                required int durationMin,
                Value<int> effortRpe = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutLogsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                planId: planId,
                modality: modality,
                performedAt: performedAt,
                durationMin: durationMin,
                effortRpe: effortRpe,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$WorkoutLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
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
                    if (planId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.planId,
                                referencedTable: $$WorkoutLogsTableReferences
                                    ._planIdTable(db),
                                referencedColumn: $$WorkoutLogsTableReferences
                                    ._planIdTable(db)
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

typedef $$WorkoutLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutLogsTable,
      WorkoutLog,
      $$WorkoutLogsTableFilterComposer,
      $$WorkoutLogsTableOrderingComposer,
      $$WorkoutLogsTableAnnotationComposer,
      $$WorkoutLogsTableCreateCompanionBuilder,
      $$WorkoutLogsTableUpdateCompanionBuilder,
      (WorkoutLog, $$WorkoutLogsTableReferences),
      WorkoutLog,
      PrefetchHooks Function({bool planId})
    >;
typedef $$WellbeingSettingsTableCreateCompanionBuilder =
    WellbeingSettingsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> pauseIntervalMin,
      Value<int> pauseDurationSec,
      Value<bool> nightModeEnabled,
      Value<int> nightModeStartMin,
      Value<bool> remindersEnabled,
      Value<bool> androidMonitorEnabled,
      Value<int> rowid,
    });
typedef $$WellbeingSettingsTableUpdateCompanionBuilder =
    WellbeingSettingsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<int> pauseIntervalMin,
      Value<int> pauseDurationSec,
      Value<bool> nightModeEnabled,
      Value<int> nightModeStartMin,
      Value<bool> remindersEnabled,
      Value<bool> androidMonitorEnabled,
      Value<int> rowid,
    });

class $$WellbeingSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $WellbeingSettingsTable> {
  $$WellbeingSettingsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pauseIntervalMin => $composableBuilder(
    column: $table.pauseIntervalMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pauseDurationSec => $composableBuilder(
    column: $table.pauseDurationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get nightModeEnabled => $composableBuilder(
    column: $table.nightModeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nightModeStartMin => $composableBuilder(
    column: $table.nightModeStartMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get androidMonitorEnabled => $composableBuilder(
    column: $table.androidMonitorEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WellbeingSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $WellbeingSettingsTable> {
  $$WellbeingSettingsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pauseIntervalMin => $composableBuilder(
    column: $table.pauseIntervalMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pauseDurationSec => $composableBuilder(
    column: $table.pauseDurationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get nightModeEnabled => $composableBuilder(
    column: $table.nightModeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nightModeStartMin => $composableBuilder(
    column: $table.nightModeStartMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get androidMonitorEnabled => $composableBuilder(
    column: $table.androidMonitorEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WellbeingSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WellbeingSettingsTable> {
  $$WellbeingSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get pauseIntervalMin => $composableBuilder(
    column: $table.pauseIntervalMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pauseDurationSec => $composableBuilder(
    column: $table.pauseDurationSec,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get nightModeEnabled => $composableBuilder(
    column: $table.nightModeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nightModeStartMin => $composableBuilder(
    column: $table.nightModeStartMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get androidMonitorEnabled => $composableBuilder(
    column: $table.androidMonitorEnabled,
    builder: (column) => column,
  );
}

class $$WellbeingSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WellbeingSettingsTable,
          WellbeingSetting,
          $$WellbeingSettingsTableFilterComposer,
          $$WellbeingSettingsTableOrderingComposer,
          $$WellbeingSettingsTableAnnotationComposer,
          $$WellbeingSettingsTableCreateCompanionBuilder,
          $$WellbeingSettingsTableUpdateCompanionBuilder,
          (
            WellbeingSetting,
            BaseReferences<
              _$AppDatabase,
              $WellbeingSettingsTable,
              WellbeingSetting
            >,
          ),
          WellbeingSetting,
          PrefetchHooks Function()
        > {
  $$WellbeingSettingsTableTableManager(
    _$AppDatabase db,
    $WellbeingSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WellbeingSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WellbeingSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WellbeingSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> pauseIntervalMin = const Value.absent(),
                Value<int> pauseDurationSec = const Value.absent(),
                Value<bool> nightModeEnabled = const Value.absent(),
                Value<int> nightModeStartMin = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<bool> androidMonitorEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellbeingSettingsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                pauseIntervalMin: pauseIntervalMin,
                pauseDurationSec: pauseDurationSec,
                nightModeEnabled: nightModeEnabled,
                nightModeStartMin: nightModeStartMin,
                remindersEnabled: remindersEnabled,
                androidMonitorEnabled: androidMonitorEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> pauseIntervalMin = const Value.absent(),
                Value<int> pauseDurationSec = const Value.absent(),
                Value<bool> nightModeEnabled = const Value.absent(),
                Value<int> nightModeStartMin = const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<bool> androidMonitorEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellbeingSettingsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                pauseIntervalMin: pauseIntervalMin,
                pauseDurationSec: pauseDurationSec,
                nightModeEnabled: nightModeEnabled,
                nightModeStartMin: nightModeStartMin,
                remindersEnabled: remindersEnabled,
                androidMonitorEnabled: androidMonitorEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WellbeingSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WellbeingSettingsTable,
      WellbeingSetting,
      $$WellbeingSettingsTableFilterComposer,
      $$WellbeingSettingsTableOrderingComposer,
      $$WellbeingSettingsTableAnnotationComposer,
      $$WellbeingSettingsTableCreateCompanionBuilder,
      $$WellbeingSettingsTableUpdateCompanionBuilder,
      (
        WellbeingSetting,
        BaseReferences<
          _$AppDatabase,
          $WellbeingSettingsTable,
          WellbeingSetting
        >,
      ),
      WellbeingSetting,
      PrefetchHooks Function()
    >;
typedef $$WellbeingMonitoredAppsTableCreateCompanionBuilder =
    WellbeingMonitoredAppsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String packageName,
      required String appLabel,
      Value<int?> dailyLimitMin,
      Value<int?> sessionLimitMin,
      Value<bool> active,
      Value<int> rowid,
    });
typedef $$WellbeingMonitoredAppsTableUpdateCompanionBuilder =
    WellbeingMonitoredAppsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> packageName,
      Value<String> appLabel,
      Value<int?> dailyLimitMin,
      Value<int?> sessionLimitMin,
      Value<bool> active,
      Value<int> rowid,
    });

class $$WellbeingMonitoredAppsTableFilterComposer
    extends Composer<_$AppDatabase, $WellbeingMonitoredAppsTable> {
  $$WellbeingMonitoredAppsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appLabel => $composableBuilder(
    column: $table.appLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionLimitMin => $composableBuilder(
    column: $table.sessionLimitMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WellbeingMonitoredAppsTableOrderingComposer
    extends Composer<_$AppDatabase, $WellbeingMonitoredAppsTable> {
  $$WellbeingMonitoredAppsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appLabel => $composableBuilder(
    column: $table.appLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionLimitMin => $composableBuilder(
    column: $table.sessionLimitMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WellbeingMonitoredAppsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WellbeingMonitoredAppsTable> {
  $$WellbeingMonitoredAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appLabel =>
      $composableBuilder(column: $table.appLabel, builder: (column) => column);

  GeneratedColumn<int> get dailyLimitMin => $composableBuilder(
    column: $table.dailyLimitMin,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionLimitMin => $composableBuilder(
    column: $table.sessionLimitMin,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$WellbeingMonitoredAppsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WellbeingMonitoredAppsTable,
          WellbeingMonitoredApp,
          $$WellbeingMonitoredAppsTableFilterComposer,
          $$WellbeingMonitoredAppsTableOrderingComposer,
          $$WellbeingMonitoredAppsTableAnnotationComposer,
          $$WellbeingMonitoredAppsTableCreateCompanionBuilder,
          $$WellbeingMonitoredAppsTableUpdateCompanionBuilder,
          (
            WellbeingMonitoredApp,
            BaseReferences<
              _$AppDatabase,
              $WellbeingMonitoredAppsTable,
              WellbeingMonitoredApp
            >,
          ),
          WellbeingMonitoredApp,
          PrefetchHooks Function()
        > {
  $$WellbeingMonitoredAppsTableTableManager(
    _$AppDatabase db,
    $WellbeingMonitoredAppsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WellbeingMonitoredAppsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WellbeingMonitoredAppsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WellbeingMonitoredAppsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> appLabel = const Value.absent(),
                Value<int?> dailyLimitMin = const Value.absent(),
                Value<int?> sessionLimitMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellbeingMonitoredAppsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                packageName: packageName,
                appLabel: appLabel,
                dailyLimitMin: dailyLimitMin,
                sessionLimitMin: sessionLimitMin,
                active: active,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String packageName,
                required String appLabel,
                Value<int?> dailyLimitMin = const Value.absent(),
                Value<int?> sessionLimitMin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellbeingMonitoredAppsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                packageName: packageName,
                appLabel: appLabel,
                dailyLimitMin: dailyLimitMin,
                sessionLimitMin: sessionLimitMin,
                active: active,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WellbeingMonitoredAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WellbeingMonitoredAppsTable,
      WellbeingMonitoredApp,
      $$WellbeingMonitoredAppsTableFilterComposer,
      $$WellbeingMonitoredAppsTableOrderingComposer,
      $$WellbeingMonitoredAppsTableAnnotationComposer,
      $$WellbeingMonitoredAppsTableCreateCompanionBuilder,
      $$WellbeingMonitoredAppsTableUpdateCompanionBuilder,
      (
        WellbeingMonitoredApp,
        BaseReferences<
          _$AppDatabase,
          $WellbeingMonitoredAppsTable,
          WellbeingMonitoredApp
        >,
      ),
      WellbeingMonitoredApp,
      PrefetchHooks Function()
    >;
typedef $$WellbeingPauseLogsTableCreateCompanionBuilder =
    WellbeingPauseLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String triggerKind,
      Value<String?> sourcePackage,
      required int durationSec,
      required String outcome,
      required int loggedAt,
      Value<int> rowid,
    });
typedef $$WellbeingPauseLogsTableUpdateCompanionBuilder =
    WellbeingPauseLogsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> triggerKind,
      Value<String?> sourcePackage,
      Value<int> durationSec,
      Value<String> outcome,
      Value<int> loggedAt,
      Value<int> rowid,
    });

class $$WellbeingPauseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WellbeingPauseLogsTable> {
  $$WellbeingPauseLogsTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerKind => $composableBuilder(
    column: $table.triggerKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WellbeingPauseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WellbeingPauseLogsTable> {
  $$WellbeingPauseLogsTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerKind => $composableBuilder(
    column: $table.triggerKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WellbeingPauseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WellbeingPauseLogsTable> {
  $$WellbeingPauseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get triggerKind => $composableBuilder(
    column: $table.triggerKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePackage => $composableBuilder(
    column: $table.sourcePackage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);
}

class $$WellbeingPauseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WellbeingPauseLogsTable,
          WellbeingPauseLog,
          $$WellbeingPauseLogsTableFilterComposer,
          $$WellbeingPauseLogsTableOrderingComposer,
          $$WellbeingPauseLogsTableAnnotationComposer,
          $$WellbeingPauseLogsTableCreateCompanionBuilder,
          $$WellbeingPauseLogsTableUpdateCompanionBuilder,
          (
            WellbeingPauseLog,
            BaseReferences<
              _$AppDatabase,
              $WellbeingPauseLogsTable,
              WellbeingPauseLog
            >,
          ),
          WellbeingPauseLog,
          PrefetchHooks Function()
        > {
  $$WellbeingPauseLogsTableTableManager(
    _$AppDatabase db,
    $WellbeingPauseLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WellbeingPauseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WellbeingPauseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WellbeingPauseLogsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> triggerKind = const Value.absent(),
                Value<String?> sourcePackage = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int> loggedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WellbeingPauseLogsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                triggerKind: triggerKind,
                sourcePackage: sourcePackage,
                durationSec: durationSec,
                outcome: outcome,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String triggerKind,
                Value<String?> sourcePackage = const Value.absent(),
                required int durationSec,
                required String outcome,
                required int loggedAt,
                Value<int> rowid = const Value.absent(),
              }) => WellbeingPauseLogsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                triggerKind: triggerKind,
                sourcePackage: sourcePackage,
                durationSec: durationSec,
                outcome: outcome,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WellbeingPauseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WellbeingPauseLogsTable,
      WellbeingPauseLog,
      $$WellbeingPauseLogsTableFilterComposer,
      $$WellbeingPauseLogsTableOrderingComposer,
      $$WellbeingPauseLogsTableAnnotationComposer,
      $$WellbeingPauseLogsTableCreateCompanionBuilder,
      $$WellbeingPauseLogsTableUpdateCompanionBuilder,
      (
        WellbeingPauseLog,
        BaseReferences<
          _$AppDatabase,
          $WellbeingPauseLogsTable,
          WellbeingPauseLog
        >,
      ),
      WellbeingPauseLog,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$InstalledModulesTableTableManager get installedModules =>
      $$InstalledModulesTableTableManager(_db, _db.installedModules);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$ScheduledNotificationsIndexTableTableManager
  get scheduledNotificationsIndex =>
      $$ScheduledNotificationsIndexTableTableManager(
        _db,
        _db.scheduledNotificationsIndex,
      );
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$MedicationSchedulesTableTableManager get medicationSchedules =>
      $$MedicationSchedulesTableTableManager(_db, _db.medicationSchedules);
  $$MedicationDosesLogTableTableManager get medicationDosesLog =>
      $$MedicationDosesLogTableTableManager(_db, _db.medicationDosesLog);
  $$WaterSettingsTableTableManager get waterSettings =>
      $$WaterSettingsTableTableManager(_db, _db.waterSettings);
  $$WaterContainersTableTableManager get waterContainers =>
      $$WaterContainersTableTableManager(_db, _db.waterContainers);
  $$WaterLogsTableTableManager get waterLogs =>
      $$WaterLogsTableTableManager(_db, _db.waterLogs);
  $$WorkoutPlansTableTableManager get workoutPlans =>
      $$WorkoutPlansTableTableManager(_db, _db.workoutPlans);
  $$WorkoutLogsTableTableManager get workoutLogs =>
      $$WorkoutLogsTableTableManager(_db, _db.workoutLogs);
  $$WellbeingSettingsTableTableManager get wellbeingSettings =>
      $$WellbeingSettingsTableTableManager(_db, _db.wellbeingSettings);
  $$WellbeingMonitoredAppsTableTableManager get wellbeingMonitoredApps =>
      $$WellbeingMonitoredAppsTableTableManager(
        _db,
        _db.wellbeingMonitoredApps,
      );
  $$WellbeingPauseLogsTableTableManager get wellbeingPauseLogs =>
      $$WellbeingPauseLogsTableTableManager(_db, _db.wellbeingPauseLogs);
}
