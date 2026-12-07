// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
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
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final int id;
  final String key;
  final String? value;
  const AppMetaData({required this.id, required this.key, this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(
      id: Value(id),
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
    );
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
    };
  }

  AppMetaData copyWith({
    int? id,
    String? key,
    Value<String?> value = const Value.absent(),
  }) => AppMetaData(
    id: id ?? this.id,
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
  );
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.id == this.id &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<int> id;
  final Value<String> key;
  final Value<String?> value;
  const AppMetaCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
  });
  AppMetaCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    this.value = const Value.absent(),
  }) : key = Value(key);
  static Insertable<AppMetaData> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
    });
  }

  AppMetaCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String?>? value,
  }) {
    return AppMetaCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $VehicleRecordsTable extends VehicleRecords
    with TableInfo<$VehicleRecordsTable, VehicleRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transferLimitExemptMeta =
      const VerificationMeta('transferLimitExempt');
  @override
  late final GeneratedColumn<bool> transferLimitExempt = GeneratedColumn<bool>(
    'transfer_limit_exempt',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("transfer_limit_exempt" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _purchaseCurrencyMeta = const VerificationMeta(
    'purchaseCurrency',
  );
  @override
  late final GeneratedColumn<String> purchaseCurrency = GeneratedColumn<String>(
    'purchase_currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  @override
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licensePlateMeta = const VerificationMeta(
    'licensePlate',
  );
  @override
  late final GeneratedColumn<String> licensePlate = GeneratedColumn<String>(
    'license_plate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vinMeta = const VerificationMeta('vin');
  @override
  late final GeneratedColumn<String> vin = GeneratedColumn<String>(
    'vin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelTypeMeta = const VerificationMeta(
    'fuelType',
  );
  @override
  late final GeneratedColumn<String> fuelType = GeneratedColumn<String>(
    'fuel_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mileageMeta = const VerificationMeta(
    'mileage',
  );
  @override
  late final GeneratedColumn<double> mileage = GeneratedColumn<double>(
    'mileage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mileageUnitMeta = const VerificationMeta(
    'mileageUnit',
  );
  @override
  late final GeneratedColumn<String> mileageUnit = GeneratedColumn<String>(
    'mileage_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mi'),
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasePriceMeta = const VerificationMeta(
    'purchasePrice',
  );
  @override
  late final GeneratedColumn<double> purchasePrice = GeneratedColumn<double>(
    'purchase_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoLocalPathMeta = const VerificationMeta(
    'photoLocalPath',
  );
  @override
  late final GeneratedColumn<String> photoLocalPath = GeneratedColumn<String>(
    'photo_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoMediaIdMeta = const VerificationMeta(
    'photoMediaId',
  );
  @override
  late final GeneratedColumn<String> photoMediaId = GeneratedColumn<String>(
    'photo_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('owned'),
  );
  static const VerificationMeta _permissionMeta = const VerificationMeta(
    'permission',
  );
  @override
  late final GeneratedColumn<String> permission = GeneratedColumn<String>(
    'permission',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    transferLimitExempt,
    purchaseCurrency,
    id,
    userId,
    name,
    nickname,
    make,
    model,
    year,
    licensePlate,
    vin,
    color,
    fuelType,
    mileage,
    mileageUnit,
    purchaseDate,
    purchasePrice,
    photoLocalPath,
    photoMediaId,
    archived,
    archivedAt,
    updatedAt,
    createdAt,
    source,
    permission,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transfer_limit_exempt')) {
      context.handle(
        _transferLimitExemptMeta,
        transferLimitExempt.isAcceptableOrUnknown(
          data['transfer_limit_exempt']!,
          _transferLimitExemptMeta,
        ),
      );
    }
    if (data.containsKey('purchase_currency')) {
      context.handle(
        _purchaseCurrencyMeta,
        purchaseCurrency.isAcceptableOrUnknown(
          data['purchase_currency']!,
          _purchaseCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    } else if (isInserting) {
      context.missing(_makeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('license_plate')) {
      context.handle(
        _licensePlateMeta,
        licensePlate.isAcceptableOrUnknown(
          data['license_plate']!,
          _licensePlateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licensePlateMeta);
    }
    if (data.containsKey('vin')) {
      context.handle(
        _vinMeta,
        vin.isAcceptableOrUnknown(data['vin']!, _vinMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('fuel_type')) {
      context.handle(
        _fuelTypeMeta,
        fuelType.isAcceptableOrUnknown(data['fuel_type']!, _fuelTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_fuelTypeMeta);
    }
    if (data.containsKey('mileage')) {
      context.handle(
        _mileageMeta,
        mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta),
      );
    } else if (isInserting) {
      context.missing(_mileageMeta);
    }
    if (data.containsKey('mileage_unit')) {
      context.handle(
        _mileageUnitMeta,
        mileageUnit.isAcceptableOrUnknown(
          data['mileage_unit']!,
          _mileageUnitMeta,
        ),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('purchase_price')) {
      context.handle(
        _purchasePriceMeta,
        purchasePrice.isAcceptableOrUnknown(
          data['purchase_price']!,
          _purchasePriceMeta,
        ),
      );
    }
    if (data.containsKey('photo_local_path')) {
      context.handle(
        _photoLocalPathMeta,
        photoLocalPath.isAcceptableOrUnknown(
          data['photo_local_path']!,
          _photoLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('photo_media_id')) {
      context.handle(
        _photoMediaIdMeta,
        photoMediaId.isAcceptableOrUnknown(
          data['photo_media_id']!,
          _photoMediaIdMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('permission')) {
      context.handle(
        _permissionMeta,
        permission.isAcceptableOrUnknown(data['permission']!, _permissionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleRecord(
      transferLimitExempt: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}transfer_limit_exempt'],
      )!,
      purchaseCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_currency'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      ),
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      licensePlate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_plate'],
      )!,
      vin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vin'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      fuelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_type'],
      )!,
      mileage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mileage'],
      )!,
      mileageUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mileage_unit'],
      )!,
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchase_date'],
      ),
      purchasePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}purchase_price'],
      ),
      photoLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_local_path'],
      ),
      photoMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_media_id'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      permission: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permission'],
      ),
    );
  }

  @override
  $VehicleRecordsTable createAlias(String alias) {
    return $VehicleRecordsTable(attachedDatabase, alias);
  }
}

class VehicleRecord extends DataClass implements Insertable<VehicleRecord> {
  final bool transferLimitExempt;
  final String purchaseCurrency;
  final String id;
  final String userId;
  final String name;
  final String? nickname;
  final String make;
  final String model;
  final int year;
  final String licensePlate;
  final String? vin;
  final String? color;
  final String fuelType;
  final double mileage;
  final String mileageUnit;
  final DateTime? purchaseDate;
  final double? purchasePrice;
  final String? photoLocalPath;
  final String? photoMediaId;
  final bool archived;
  final DateTime? archivedAt;
  final DateTime updatedAt;
  final DateTime createdAt;
  final String source;
  final String? permission;
  const VehicleRecord({
    required this.transferLimitExempt,
    required this.purchaseCurrency,
    required this.id,
    required this.userId,
    required this.name,
    this.nickname,
    required this.make,
    required this.model,
    required this.year,
    required this.licensePlate,
    this.vin,
    this.color,
    required this.fuelType,
    required this.mileage,
    required this.mileageUnit,
    this.purchaseDate,
    this.purchasePrice,
    this.photoLocalPath,
    this.photoMediaId,
    required this.archived,
    this.archivedAt,
    required this.updatedAt,
    required this.createdAt,
    required this.source,
    this.permission,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transfer_limit_exempt'] = Variable<bool>(transferLimitExempt);
    map['purchase_currency'] = Variable<String>(purchaseCurrency);
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    map['year'] = Variable<int>(year);
    map['license_plate'] = Variable<String>(licensePlate);
    if (!nullToAbsent || vin != null) {
      map['vin'] = Variable<String>(vin);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['fuel_type'] = Variable<String>(fuelType);
    map['mileage'] = Variable<double>(mileage);
    map['mileage_unit'] = Variable<String>(mileageUnit);
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    if (!nullToAbsent || purchasePrice != null) {
      map['purchase_price'] = Variable<double>(purchasePrice);
    }
    if (!nullToAbsent || photoLocalPath != null) {
      map['photo_local_path'] = Variable<String>(photoLocalPath);
    }
    if (!nullToAbsent || photoMediaId != null) {
      map['photo_media_id'] = Variable<String>(photoMediaId);
    }
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || permission != null) {
      map['permission'] = Variable<String>(permission);
    }
    return map;
  }

  VehicleRecordsCompanion toCompanion(bool nullToAbsent) {
    return VehicleRecordsCompanion(
      transferLimitExempt: Value(transferLimitExempt),
      purchaseCurrency: Value(purchaseCurrency),
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      make: Value(make),
      model: Value(model),
      year: Value(year),
      licensePlate: Value(licensePlate),
      vin: vin == null && nullToAbsent ? const Value.absent() : Value(vin),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      fuelType: Value(fuelType),
      mileage: Value(mileage),
      mileageUnit: Value(mileageUnit),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchasePrice: purchasePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePrice),
      photoLocalPath: photoLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoLocalPath),
      photoMediaId: photoMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoMediaId),
      archived: Value(archived),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
      source: Value(source),
      permission: permission == null && nullToAbsent
          ? const Value.absent()
          : Value(permission),
    );
  }

  factory VehicleRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleRecord(
      transferLimitExempt: serializer.fromJson<bool>(
        json['transferLimitExempt'],
      ),
      purchaseCurrency: serializer.fromJson<String>(json['purchaseCurrency']),
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      year: serializer.fromJson<int>(json['year']),
      licensePlate: serializer.fromJson<String>(json['licensePlate']),
      vin: serializer.fromJson<String?>(json['vin']),
      color: serializer.fromJson<String?>(json['color']),
      fuelType: serializer.fromJson<String>(json['fuelType']),
      mileage: serializer.fromJson<double>(json['mileage']),
      mileageUnit: serializer.fromJson<String>(json['mileageUnit']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      purchasePrice: serializer.fromJson<double?>(json['purchasePrice']),
      photoLocalPath: serializer.fromJson<String?>(json['photoLocalPath']),
      photoMediaId: serializer.fromJson<String?>(json['photoMediaId']),
      archived: serializer.fromJson<bool>(json['archived']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      source: serializer.fromJson<String>(json['source']),
      permission: serializer.fromJson<String?>(json['permission']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transferLimitExempt': serializer.toJson<bool>(transferLimitExempt),
      'purchaseCurrency': serializer.toJson<String>(purchaseCurrency),
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'nickname': serializer.toJson<String?>(nickname),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'year': serializer.toJson<int>(year),
      'licensePlate': serializer.toJson<String>(licensePlate),
      'vin': serializer.toJson<String?>(vin),
      'color': serializer.toJson<String?>(color),
      'fuelType': serializer.toJson<String>(fuelType),
      'mileage': serializer.toJson<double>(mileage),
      'mileageUnit': serializer.toJson<String>(mileageUnit),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'purchasePrice': serializer.toJson<double?>(purchasePrice),
      'photoLocalPath': serializer.toJson<String?>(photoLocalPath),
      'photoMediaId': serializer.toJson<String?>(photoMediaId),
      'archived': serializer.toJson<bool>(archived),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'source': serializer.toJson<String>(source),
      'permission': serializer.toJson<String?>(permission),
    };
  }

  VehicleRecord copyWith({
    bool? transferLimitExempt,
    String? purchaseCurrency,
    String? id,
    String? userId,
    String? name,
    Value<String?> nickname = const Value.absent(),
    String? make,
    String? model,
    int? year,
    String? licensePlate,
    Value<String?> vin = const Value.absent(),
    Value<String?> color = const Value.absent(),
    String? fuelType,
    double? mileage,
    String? mileageUnit,
    Value<DateTime?> purchaseDate = const Value.absent(),
    Value<double?> purchasePrice = const Value.absent(),
    Value<String?> photoLocalPath = const Value.absent(),
    Value<String?> photoMediaId = const Value.absent(),
    bool? archived,
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
    String? source,
    Value<String?> permission = const Value.absent(),
  }) => VehicleRecord(
    transferLimitExempt: transferLimitExempt ?? this.transferLimitExempt,
    purchaseCurrency: purchaseCurrency ?? this.purchaseCurrency,
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    nickname: nickname.present ? nickname.value : this.nickname,
    make: make ?? this.make,
    model: model ?? this.model,
    year: year ?? this.year,
    licensePlate: licensePlate ?? this.licensePlate,
    vin: vin.present ? vin.value : this.vin,
    color: color.present ? color.value : this.color,
    fuelType: fuelType ?? this.fuelType,
    mileage: mileage ?? this.mileage,
    mileageUnit: mileageUnit ?? this.mileageUnit,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    purchasePrice: purchasePrice.present
        ? purchasePrice.value
        : this.purchasePrice,
    photoLocalPath: photoLocalPath.present
        ? photoLocalPath.value
        : this.photoLocalPath,
    photoMediaId: photoMediaId.present ? photoMediaId.value : this.photoMediaId,
    archived: archived ?? this.archived,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
    source: source ?? this.source,
    permission: permission.present ? permission.value : this.permission,
  );
  VehicleRecord copyWithCompanion(VehicleRecordsCompanion data) {
    return VehicleRecord(
      transferLimitExempt: data.transferLimitExempt.present
          ? data.transferLimitExempt.value
          : this.transferLimitExempt,
      purchaseCurrency: data.purchaseCurrency.present
          ? data.purchaseCurrency.value
          : this.purchaseCurrency,
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      year: data.year.present ? data.year.value : this.year,
      licensePlate: data.licensePlate.present
          ? data.licensePlate.value
          : this.licensePlate,
      vin: data.vin.present ? data.vin.value : this.vin,
      color: data.color.present ? data.color.value : this.color,
      fuelType: data.fuelType.present ? data.fuelType.value : this.fuelType,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      mileageUnit: data.mileageUnit.present
          ? data.mileageUnit.value
          : this.mileageUnit,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      photoLocalPath: data.photoLocalPath.present
          ? data.photoLocalPath.value
          : this.photoLocalPath,
      photoMediaId: data.photoMediaId.present
          ? data.photoMediaId.value
          : this.photoMediaId,
      archived: data.archived.present ? data.archived.value : this.archived,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      source: data.source.present ? data.source.value : this.source,
      permission: data.permission.present
          ? data.permission.value
          : this.permission,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRecord(')
          ..write('transferLimitExempt: $transferLimitExempt, ')
          ..write('purchaseCurrency: $purchaseCurrency, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('color: $color, ')
          ..write('fuelType: $fuelType, ')
          ..write('mileage: $mileage, ')
          ..write('mileageUnit: $mileageUnit, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('photoLocalPath: $photoLocalPath, ')
          ..write('photoMediaId: $photoMediaId, ')
          ..write('archived: $archived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source, ')
          ..write('permission: $permission')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    transferLimitExempt,
    purchaseCurrency,
    id,
    userId,
    name,
    nickname,
    make,
    model,
    year,
    licensePlate,
    vin,
    color,
    fuelType,
    mileage,
    mileageUnit,
    purchaseDate,
    purchasePrice,
    photoLocalPath,
    photoMediaId,
    archived,
    archivedAt,
    updatedAt,
    createdAt,
    source,
    permission,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleRecord &&
          other.transferLimitExempt == this.transferLimitExempt &&
          other.purchaseCurrency == this.purchaseCurrency &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.nickname == this.nickname &&
          other.make == this.make &&
          other.model == this.model &&
          other.year == this.year &&
          other.licensePlate == this.licensePlate &&
          other.vin == this.vin &&
          other.color == this.color &&
          other.fuelType == this.fuelType &&
          other.mileage == this.mileage &&
          other.mileageUnit == this.mileageUnit &&
          other.purchaseDate == this.purchaseDate &&
          other.purchasePrice == this.purchasePrice &&
          other.photoLocalPath == this.photoLocalPath &&
          other.photoMediaId == this.photoMediaId &&
          other.archived == this.archived &&
          other.archivedAt == this.archivedAt &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt &&
          other.source == this.source &&
          other.permission == this.permission);
}

class VehicleRecordsCompanion extends UpdateCompanion<VehicleRecord> {
  final Value<bool> transferLimitExempt;
  final Value<String> purchaseCurrency;
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String?> nickname;
  final Value<String> make;
  final Value<String> model;
  final Value<int> year;
  final Value<String> licensePlate;
  final Value<String?> vin;
  final Value<String?> color;
  final Value<String> fuelType;
  final Value<double> mileage;
  final Value<String> mileageUnit;
  final Value<DateTime?> purchaseDate;
  final Value<double?> purchasePrice;
  final Value<String?> photoLocalPath;
  final Value<String?> photoMediaId;
  final Value<bool> archived;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<String> source;
  final Value<String?> permission;
  final Value<int> rowid;
  const VehicleRecordsCompanion({
    this.transferLimitExempt = const Value.absent(),
    this.purchaseCurrency = const Value.absent(),
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.nickname = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.year = const Value.absent(),
    this.licensePlate = const Value.absent(),
    this.vin = const Value.absent(),
    this.color = const Value.absent(),
    this.fuelType = const Value.absent(),
    this.mileage = const Value.absent(),
    this.mileageUnit = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.photoLocalPath = const Value.absent(),
    this.photoMediaId = const Value.absent(),
    this.archived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.source = const Value.absent(),
    this.permission = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleRecordsCompanion.insert({
    this.transferLimitExempt = const Value.absent(),
    this.purchaseCurrency = const Value.absent(),
    required String id,
    required String userId,
    required String name,
    this.nickname = const Value.absent(),
    required String make,
    required String model,
    required int year,
    required String licensePlate,
    this.vin = const Value.absent(),
    this.color = const Value.absent(),
    required String fuelType,
    required double mileage,
    this.mileageUnit = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.photoLocalPath = const Value.absent(),
    this.photoMediaId = const Value.absent(),
    this.archived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.source = const Value.absent(),
    this.permission = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       make = Value(make),
       model = Value(model),
       year = Value(year),
       licensePlate = Value(licensePlate),
       fuelType = Value(fuelType),
       mileage = Value(mileage),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<VehicleRecord> custom({
    Expression<bool>? transferLimitExempt,
    Expression<String>? purchaseCurrency,
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? nickname,
    Expression<String>? make,
    Expression<String>? model,
    Expression<int>? year,
    Expression<String>? licensePlate,
    Expression<String>? vin,
    Expression<String>? color,
    Expression<String>? fuelType,
    Expression<double>? mileage,
    Expression<String>? mileageUnit,
    Expression<DateTime>? purchaseDate,
    Expression<double>? purchasePrice,
    Expression<String>? photoLocalPath,
    Expression<String>? photoMediaId,
    Expression<bool>? archived,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? source,
    Expression<String>? permission,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transferLimitExempt != null)
        'transfer_limit_exempt': transferLimitExempt,
      if (purchaseCurrency != null) 'purchase_currency': purchaseCurrency,
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (nickname != null) 'nickname': nickname,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (year != null) 'year': year,
      if (licensePlate != null) 'license_plate': licensePlate,
      if (vin != null) 'vin': vin,
      if (color != null) 'color': color,
      if (fuelType != null) 'fuel_type': fuelType,
      if (mileage != null) 'mileage': mileage,
      if (mileageUnit != null) 'mileage_unit': mileageUnit,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (photoLocalPath != null) 'photo_local_path': photoLocalPath,
      if (photoMediaId != null) 'photo_media_id': photoMediaId,
      if (archived != null) 'archived': archived,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (source != null) 'source': source,
      if (permission != null) 'permission': permission,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleRecordsCompanion copyWith({
    Value<bool>? transferLimitExempt,
    Value<String>? purchaseCurrency,
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String?>? nickname,
    Value<String>? make,
    Value<String>? model,
    Value<int>? year,
    Value<String>? licensePlate,
    Value<String?>? vin,
    Value<String?>? color,
    Value<String>? fuelType,
    Value<double>? mileage,
    Value<String>? mileageUnit,
    Value<DateTime?>? purchaseDate,
    Value<double?>? purchasePrice,
    Value<String?>? photoLocalPath,
    Value<String?>? photoMediaId,
    Value<bool>? archived,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<String>? source,
    Value<String?>? permission,
    Value<int>? rowid,
  }) {
    return VehicleRecordsCompanion(
      transferLimitExempt: transferLimitExempt ?? this.transferLimitExempt,
      purchaseCurrency: purchaseCurrency ?? this.purchaseCurrency,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      color: color ?? this.color,
      fuelType: fuelType ?? this.fuelType,
      mileage: mileage ?? this.mileage,
      mileageUnit: mileageUnit ?? this.mileageUnit,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      photoLocalPath: photoLocalPath ?? this.photoLocalPath,
      photoMediaId: photoMediaId ?? this.photoMediaId,
      archived: archived ?? this.archived,
      archivedAt: archivedAt ?? this.archivedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      source: source ?? this.source,
      permission: permission ?? this.permission,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transferLimitExempt.present) {
      map['transfer_limit_exempt'] = Variable<bool>(transferLimitExempt.value);
    }
    if (purchaseCurrency.present) {
      map['purchase_currency'] = Variable<String>(purchaseCurrency.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (licensePlate.present) {
      map['license_plate'] = Variable<String>(licensePlate.value);
    }
    if (vin.present) {
      map['vin'] = Variable<String>(vin.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (fuelType.present) {
      map['fuel_type'] = Variable<String>(fuelType.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<double>(mileage.value);
    }
    if (mileageUnit.present) {
      map['mileage_unit'] = Variable<String>(mileageUnit.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (purchasePrice.present) {
      map['purchase_price'] = Variable<double>(purchasePrice.value);
    }
    if (photoLocalPath.present) {
      map['photo_local_path'] = Variable<String>(photoLocalPath.value);
    }
    if (photoMediaId.present) {
      map['photo_media_id'] = Variable<String>(photoMediaId.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (permission.present) {
      map['permission'] = Variable<String>(permission.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRecordsCompanion(')
          ..write('transferLimitExempt: $transferLimitExempt, ')
          ..write('purchaseCurrency: $purchaseCurrency, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('year: $year, ')
          ..write('licensePlate: $licensePlate, ')
          ..write('vin: $vin, ')
          ..write('color: $color, ')
          ..write('fuelType: $fuelType, ')
          ..write('mileage: $mileage, ')
          ..write('mileageUnit: $mileageUnit, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('photoLocalPath: $photoLocalPath, ')
          ..write('photoMediaId: $photoMediaId, ')
          ..write('archived: $archived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('source: $source, ')
          ..write('permission: $permission, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeVehicleIdMeta = const VerificationMeta(
    'activeVehicleId',
  );
  @override
  late final GeneratedColumn<String> activeVehicleId = GeneratedColumn<String>(
    'active_vehicle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('my'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _lengthUnitMeta = const VerificationMeta(
    'lengthUnit',
  );
  @override
  late final GeneratedColumn<String> lengthUnit = GeneratedColumn<String>(
    'length_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('km'),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _soonDaysMeta = const VerificationMeta(
    'soonDays',
  );
  @override
  late final GeneratedColumn<int> soonDays = GeneratedColumn<int>(
    'soon_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _soonDistanceKmMeta = const VerificationMeta(
    'soonDistanceKm',
  );
  @override
  late final GeneratedColumn<double> soonDistanceKm = GeneratedColumn<double>(
    'soon_distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(500),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    activeVehicleId,
    language,
    currency,
    lengthUnit,
    themeMode,
    soonDays,
    soonDistanceKm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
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
    if (data.containsKey('active_vehicle_id')) {
      context.handle(
        _activeVehicleIdMeta,
        activeVehicleId.isAcceptableOrUnknown(
          data['active_vehicle_id']!,
          _activeVehicleIdMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('length_unit')) {
      context.handle(
        _lengthUnitMeta,
        lengthUnit.isAcceptableOrUnknown(data['length_unit']!, _lengthUnitMeta),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('soon_days')) {
      context.handle(
        _soonDaysMeta,
        soonDays.isAcceptableOrUnknown(data['soon_days']!, _soonDaysMeta),
      );
    }
    if (data.containsKey('soon_distance_km')) {
      context.handle(
        _soonDistanceKmMeta,
        soonDistanceKm.isAcceptableOrUnknown(
          data['soon_distance_km']!,
          _soonDistanceKmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      activeVehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_vehicle_id'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      lengthUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}length_unit'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      soonDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}soon_days'],
      )!,
      soonDistanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}soon_distance_km'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final String userId;
  final String? activeVehicleId;
  final String language;
  final String currency;
  final String lengthUnit;
  final String themeMode;
  final int soonDays;
  final double soonDistanceKm;
  const UserProfile({
    required this.userId,
    this.activeVehicleId,
    required this.language,
    required this.currency,
    required this.lengthUnit,
    required this.themeMode,
    required this.soonDays,
    required this.soonDistanceKm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || activeVehicleId != null) {
      map['active_vehicle_id'] = Variable<String>(activeVehicleId);
    }
    map['language'] = Variable<String>(language);
    map['currency'] = Variable<String>(currency);
    map['length_unit'] = Variable<String>(lengthUnit);
    map['theme_mode'] = Variable<String>(themeMode);
    map['soon_days'] = Variable<int>(soonDays);
    map['soon_distance_km'] = Variable<double>(soonDistanceKm);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      userId: Value(userId),
      activeVehicleId: activeVehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeVehicleId),
      language: Value(language),
      currency: Value(currency),
      lengthUnit: Value(lengthUnit),
      themeMode: Value(themeMode),
      soonDays: Value(soonDays),
      soonDistanceKm: Value(soonDistanceKm),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      userId: serializer.fromJson<String>(json['userId']),
      activeVehicleId: serializer.fromJson<String?>(json['activeVehicleId']),
      language: serializer.fromJson<String>(json['language']),
      currency: serializer.fromJson<String>(json['currency']),
      lengthUnit: serializer.fromJson<String>(json['lengthUnit']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      soonDays: serializer.fromJson<int>(json['soonDays']),
      soonDistanceKm: serializer.fromJson<double>(json['soonDistanceKm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'activeVehicleId': serializer.toJson<String?>(activeVehicleId),
      'language': serializer.toJson<String>(language),
      'currency': serializer.toJson<String>(currency),
      'lengthUnit': serializer.toJson<String>(lengthUnit),
      'themeMode': serializer.toJson<String>(themeMode),
      'soonDays': serializer.toJson<int>(soonDays),
      'soonDistanceKm': serializer.toJson<double>(soonDistanceKm),
    };
  }

  UserProfile copyWith({
    String? userId,
    Value<String?> activeVehicleId = const Value.absent(),
    String? language,
    String? currency,
    String? lengthUnit,
    String? themeMode,
    int? soonDays,
    double? soonDistanceKm,
  }) => UserProfile(
    userId: userId ?? this.userId,
    activeVehicleId: activeVehicleId.present
        ? activeVehicleId.value
        : this.activeVehicleId,
    language: language ?? this.language,
    currency: currency ?? this.currency,
    lengthUnit: lengthUnit ?? this.lengthUnit,
    themeMode: themeMode ?? this.themeMode,
    soonDays: soonDays ?? this.soonDays,
    soonDistanceKm: soonDistanceKm ?? this.soonDistanceKm,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      userId: data.userId.present ? data.userId.value : this.userId,
      activeVehicleId: data.activeVehicleId.present
          ? data.activeVehicleId.value
          : this.activeVehicleId,
      language: data.language.present ? data.language.value : this.language,
      currency: data.currency.present ? data.currency.value : this.currency,
      lengthUnit: data.lengthUnit.present
          ? data.lengthUnit.value
          : this.lengthUnit,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      soonDays: data.soonDays.present ? data.soonDays.value : this.soonDays,
      soonDistanceKm: data.soonDistanceKm.present
          ? data.soonDistanceKm.value
          : this.soonDistanceKm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('userId: $userId, ')
          ..write('activeVehicleId: $activeVehicleId, ')
          ..write('language: $language, ')
          ..write('currency: $currency, ')
          ..write('lengthUnit: $lengthUnit, ')
          ..write('themeMode: $themeMode, ')
          ..write('soonDays: $soonDays, ')
          ..write('soonDistanceKm: $soonDistanceKm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    activeVehicleId,
    language,
    currency,
    lengthUnit,
    themeMode,
    soonDays,
    soonDistanceKm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.userId == this.userId &&
          other.activeVehicleId == this.activeVehicleId &&
          other.language == this.language &&
          other.currency == this.currency &&
          other.lengthUnit == this.lengthUnit &&
          other.themeMode == this.themeMode &&
          other.soonDays == this.soonDays &&
          other.soonDistanceKm == this.soonDistanceKm);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> userId;
  final Value<String?> activeVehicleId;
  final Value<String> language;
  final Value<String> currency;
  final Value<String> lengthUnit;
  final Value<String> themeMode;
  final Value<int> soonDays;
  final Value<double> soonDistanceKm;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.userId = const Value.absent(),
    this.activeVehicleId = const Value.absent(),
    this.language = const Value.absent(),
    this.currency = const Value.absent(),
    this.lengthUnit = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.soonDays = const Value.absent(),
    this.soonDistanceKm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String userId,
    this.activeVehicleId = const Value.absent(),
    this.language = const Value.absent(),
    this.currency = const Value.absent(),
    this.lengthUnit = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.soonDays = const Value.absent(),
    this.soonDistanceKm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<UserProfile> custom({
    Expression<String>? userId,
    Expression<String>? activeVehicleId,
    Expression<String>? language,
    Expression<String>? currency,
    Expression<String>? lengthUnit,
    Expression<String>? themeMode,
    Expression<int>? soonDays,
    Expression<double>? soonDistanceKm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (activeVehicleId != null) 'active_vehicle_id': activeVehicleId,
      if (language != null) 'language': language,
      if (currency != null) 'currency': currency,
      if (lengthUnit != null) 'length_unit': lengthUnit,
      if (themeMode != null) 'theme_mode': themeMode,
      if (soonDays != null) 'soon_days': soonDays,
      if (soonDistanceKm != null) 'soon_distance_km': soonDistanceKm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? userId,
    Value<String?>? activeVehicleId,
    Value<String>? language,
    Value<String>? currency,
    Value<String>? lengthUnit,
    Value<String>? themeMode,
    Value<int>? soonDays,
    Value<double>? soonDistanceKm,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      userId: userId ?? this.userId,
      activeVehicleId: activeVehicleId ?? this.activeVehicleId,
      language: language ?? this.language,
      currency: currency ?? this.currency,
      lengthUnit: lengthUnit ?? this.lengthUnit,
      themeMode: themeMode ?? this.themeMode,
      soonDays: soonDays ?? this.soonDays,
      soonDistanceKm: soonDistanceKm ?? this.soonDistanceKm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (activeVehicleId.present) {
      map['active_vehicle_id'] = Variable<String>(activeVehicleId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (lengthUnit.present) {
      map['length_unit'] = Variable<String>(lengthUnit.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (soonDays.present) {
      map['soon_days'] = Variable<int>(soonDays.value);
    }
    if (soonDistanceKm.present) {
      map['soon_distance_km'] = Variable<double>(soonDistanceKm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('activeVehicleId: $activeVehicleId, ')
          ..write('language: $language, ')
          ..write('currency: $currency, ')
          ..write('lengthUnit: $lengthUnit, ')
          ..write('themeMode: $themeMode, ')
          ..write('soonDays: $soonDays, ')
          ..write('soonDistanceKm: $soonDistanceKm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientTsMeta = const VerificationMeta(
    'clientTs',
  );
  @override
  late final GeneratedColumn<DateTime> clientTs = GeneratedColumn<DateTime>(
    'client_ts',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorDetailsMeta = const VerificationMeta(
    'errorDetails',
  );
  @override
  late final GeneratedColumn<String> errorDetails = GeneratedColumn<String>(
    'error_details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _parkedMeta = const VerificationMeta('parked');
  @override
  late final GeneratedColumn<bool> parked = GeneratedColumn<bool>(
    'parked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("parked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    entityType,
    entityId,
    op,
    payload,
    clientTs,
    attemptCount,
    errorCode,
    errorDetails,
    lastError,
    parked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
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
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('client_ts')) {
      context.handle(
        _clientTsMeta,
        clientTs.isAcceptableOrUnknown(data['client_ts']!, _clientTsMeta),
      );
    } else if (isInserting) {
      context.missing(_clientTsMeta);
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
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('error_details')) {
      context.handle(
        _errorDetailsMeta,
        errorDetails.isAcceptableOrUnknown(
          data['error_details']!,
          _errorDetailsMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('parked')) {
      context.handle(
        _parkedMeta,
        parked.isAcceptableOrUnknown(data['parked']!, _parkedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      clientTs: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_ts'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      errorDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_details'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      parked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}parked'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int id;
  final String userId;
  final String entityType;
  final String entityId;
  final String op;
  final String payload;
  final DateTime clientTs;
  final int attemptCount;
  final String? errorCode;
  final String? errorDetails;
  final String? lastError;

  /// Parked by a server plan-limit rejection (`LIMIT_EXCEEDED`) — out of
  /// the retry loop until requeued after a license refresh (§9).
  final bool parked;
  const OutboxEntry({
    required this.id,
    required this.userId,
    required this.entityType,
    required this.entityId,
    required this.op,
    required this.payload,
    required this.clientTs,
    required this.attemptCount,
    this.errorCode,
    this.errorDetails,
    this.lastError,
    required this.parked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['payload'] = Variable<String>(payload);
    map['client_ts'] = Variable<DateTime>(clientTs);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || errorDetails != null) {
      map['error_details'] = Variable<String>(errorDetails);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['parked'] = Variable<bool>(parked);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      userId: Value(userId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      op: Value(op),
      payload: Value(payload),
      clientTs: Value(clientTs),
      attemptCount: Value(attemptCount),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      errorDetails: errorDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(errorDetails),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      parked: Value(parked),
    );
  }

  factory OutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      payload: serializer.fromJson<String>(json['payload']),
      clientTs: serializer.fromJson<DateTime>(json['clientTs']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      errorDetails: serializer.fromJson<String?>(json['errorDetails']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      parked: serializer.fromJson<bool>(json['parked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'payload': serializer.toJson<String>(payload),
      'clientTs': serializer.toJson<DateTime>(clientTs),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'errorCode': serializer.toJson<String?>(errorCode),
      'errorDetails': serializer.toJson<String?>(errorDetails),
      'lastError': serializer.toJson<String?>(lastError),
      'parked': serializer.toJson<bool>(parked),
    };
  }

  OutboxEntry copyWith({
    int? id,
    String? userId,
    String? entityType,
    String? entityId,
    String? op,
    String? payload,
    DateTime? clientTs,
    int? attemptCount,
    Value<String?> errorCode = const Value.absent(),
    Value<String?> errorDetails = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    bool? parked,
  }) => OutboxEntry(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    payload: payload ?? this.payload,
    clientTs: clientTs ?? this.clientTs,
    attemptCount: attemptCount ?? this.attemptCount,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    errorDetails: errorDetails.present ? errorDetails.value : this.errorDetails,
    lastError: lastError.present ? lastError.value : this.lastError,
    parked: parked ?? this.parked,
  );
  OutboxEntry copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxEntry(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      payload: data.payload.present ? data.payload.value : this.payload,
      clientTs: data.clientTs.present ? data.clientTs.value : this.clientTs,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      errorDetails: data.errorDetails.present
          ? data.errorDetails.value
          : this.errorDetails,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      parked: data.parked.present ? data.parked.value : this.parked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorDetails: $errorDetails, ')
          ..write('lastError: $lastError, ')
          ..write('parked: $parked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    entityType,
    entityId,
    op,
    payload,
    clientTs,
    attemptCount,
    errorCode,
    errorDetails,
    lastError,
    parked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.payload == this.payload &&
          other.clientTs == this.clientTs &&
          other.attemptCount == this.attemptCount &&
          other.errorCode == this.errorCode &&
          other.errorDetails == this.errorDetails &&
          other.lastError == this.lastError &&
          other.parked == this.parked);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> payload;
  final Value<DateTime> clientTs;
  final Value<int> attemptCount;
  final Value<String?> errorCode;
  final Value<String?> errorDetails;
  final Value<String?> lastError;
  final Value<bool> parked;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.payload = const Value.absent(),
    this.clientTs = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorDetails = const Value.absent(),
    this.lastError = const Value.absent(),
    this.parked = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String entityType,
    required String entityId,
    required String op,
    required String payload,
    required DateTime clientTs,
    this.attemptCount = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.errorDetails = const Value.absent(),
    this.lastError = const Value.absent(),
    this.parked = const Value.absent(),
  }) : userId = Value(userId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       op = Value(op),
       payload = Value(payload),
       clientTs = Value(clientTs);
  static Insertable<OutboxEntry> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? payload,
    Expression<DateTime>? clientTs,
    Expression<int>? attemptCount,
    Expression<String>? errorCode,
    Expression<String>? errorDetails,
    Expression<String>? lastError,
    Expression<bool>? parked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (payload != null) 'payload': payload,
      if (clientTs != null) 'client_ts': clientTs,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (errorCode != null) 'error_code': errorCode,
      if (errorDetails != null) 'error_details': errorDetails,
      if (lastError != null) 'last_error': lastError,
      if (parked != null) 'parked': parked,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? payload,
    Value<DateTime>? clientTs,
    Value<int>? attemptCount,
    Value<String?>? errorCode,
    Value<String?>? errorDetails,
    Value<String?>? lastError,
    Value<bool>? parked,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      payload: payload ?? this.payload,
      clientTs: clientTs ?? this.clientTs,
      attemptCount: attemptCount ?? this.attemptCount,
      errorCode: errorCode ?? this.errorCode,
      errorDetails: errorDetails ?? this.errorDetails,
      lastError: lastError ?? this.lastError,
      parked: parked ?? this.parked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (clientTs.present) {
      map['client_ts'] = Variable<DateTime>(clientTs.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (errorDetails.present) {
      map['error_details'] = Variable<String>(errorDetails.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (parked.present) {
      map['parked'] = Variable<bool>(parked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('clientTs: $clientTs, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('errorCode: $errorCode, ')
          ..write('errorDetails: $errorDetails, ')
          ..write('lastError: $lastError, ')
          ..write('parked: $parked')
          ..write(')'))
        .toString();
  }
}

class $PlanItemRecordsTable extends PlanItemRecords
    with TableInfo<$PlanItemRecordsTable, PlanItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanItemRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineDueOnMeta = const VerificationMeta(
    'baselineDueOn',
  );
  @override
  late final GeneratedColumn<DateTime> baselineDueOn =
      GeneratedColumn<DateTime>(
        'baseline_due_on',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _baselineDueMileageMeta =
      const VerificationMeta('baselineDueMileage');
  @override
  late final GeneratedColumn<double> baselineDueMileage =
      GeneratedColumn<double>(
        'baseline_due_mileage',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualOnMeta = const VerificationMeta(
    'manualOn',
  );
  @override
  late final GeneratedColumn<DateTime> manualOn = GeneratedColumn<DateTime>(
    'manual_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manualServiceIdMeta = const VerificationMeta(
    'manualServiceId',
  );
  @override
  late final GeneratedColumn<String> manualServiceId = GeneratedColumn<String>(
    'manual_service_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baselineEnabledMeta = const VerificationMeta(
    'baselineEnabled',
  );
  @override
  late final GeneratedColumn<bool> baselineEnabled = GeneratedColumn<bool>(
    'baseline_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("baseline_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _timeCountMeta = const VerificationMeta(
    'timeCount',
  );
  @override
  late final GeneratedColumn<int> timeCount = GeneratedColumn<int>(
    'time_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timeUnitMeta = const VerificationMeta(
    'timeUnit',
  );
  @override
  late final GeneratedColumn<String> timeUnit = GeneratedColumn<String>(
    'time_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warningDaysMeta = const VerificationMeta(
    'warningDays',
  );
  @override
  late final GeneratedColumn<int> warningDays = GeneratedColumn<int>(
    'warning_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warningDistanceMeta = const VerificationMeta(
    'warningDistance',
  );
  @override
  late final GeneratedColumn<double> warningDistance = GeneratedColumn<double>(
    'warning_distance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDistanceMeta = const VerificationMeta(
    'intervalDistance',
  );
  @override
  late final GeneratedColumn<double> intervalDistance = GeneratedColumn<double>(
    'interval_distance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueMileageMeta = const VerificationMeta(
    'nextDueMileage',
  );
  @override
  late final GeneratedColumn<double> nextDueMileage = GeneratedColumn<double>(
    'next_due_mileage',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextDueOnMeta = const VerificationMeta(
    'nextDueOn',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueOn = GeneratedColumn<DateTime>(
    'next_due_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _initialServiceRequiredMeta =
      const VerificationMeta('initialServiceRequired');
  @override
  late final GeneratedColumn<bool> initialServiceRequired =
      GeneratedColumn<bool>(
        'initial_service_required',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("initial_service_required" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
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
  static const VerificationMeta _catalogKeyMeta = const VerificationMeta(
    'catalogKey',
  );
  @override
  late final GeneratedColumn<String> catalogKey = GeneratedColumn<String>(
    'catalog_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    vehicleId,
    name,
    baselineDueOn,
    baselineDueMileage,
    manualOn,
    manualServiceId,
    baselineEnabled,
    timeCount,
    timeUnit,
    warningDays,
    warningDistance,
    intervalDays,
    intervalDistance,
    nextDueMileage,
    nextDueOn,
    enabled,
    initialServiceRequired,
    notes,
    catalogKey,
    createdBy,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('baseline_due_on')) {
      context.handle(
        _baselineDueOnMeta,
        baselineDueOn.isAcceptableOrUnknown(
          data['baseline_due_on']!,
          _baselineDueOnMeta,
        ),
      );
    }
    if (data.containsKey('baseline_due_mileage')) {
      context.handle(
        _baselineDueMileageMeta,
        baselineDueMileage.isAcceptableOrUnknown(
          data['baseline_due_mileage']!,
          _baselineDueMileageMeta,
        ),
      );
    }
    if (data.containsKey('manual_on')) {
      context.handle(
        _manualOnMeta,
        manualOn.isAcceptableOrUnknown(data['manual_on']!, _manualOnMeta),
      );
    }
    if (data.containsKey('manual_service_id')) {
      context.handle(
        _manualServiceIdMeta,
        manualServiceId.isAcceptableOrUnknown(
          data['manual_service_id']!,
          _manualServiceIdMeta,
        ),
      );
    }
    if (data.containsKey('baseline_enabled')) {
      context.handle(
        _baselineEnabledMeta,
        baselineEnabled.isAcceptableOrUnknown(
          data['baseline_enabled']!,
          _baselineEnabledMeta,
        ),
      );
    }
    if (data.containsKey('time_count')) {
      context.handle(
        _timeCountMeta,
        timeCount.isAcceptableOrUnknown(data['time_count']!, _timeCountMeta),
      );
    }
    if (data.containsKey('time_unit')) {
      context.handle(
        _timeUnitMeta,
        timeUnit.isAcceptableOrUnknown(data['time_unit']!, _timeUnitMeta),
      );
    }
    if (data.containsKey('warning_days')) {
      context.handle(
        _warningDaysMeta,
        warningDays.isAcceptableOrUnknown(
          data['warning_days']!,
          _warningDaysMeta,
        ),
      );
    }
    if (data.containsKey('warning_distance')) {
      context.handle(
        _warningDistanceMeta,
        warningDistance.isAcceptableOrUnknown(
          data['warning_distance']!,
          _warningDistanceMeta,
        ),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('interval_distance')) {
      context.handle(
        _intervalDistanceMeta,
        intervalDistance.isAcceptableOrUnknown(
          data['interval_distance']!,
          _intervalDistanceMeta,
        ),
      );
    }
    if (data.containsKey('next_due_mileage')) {
      context.handle(
        _nextDueMileageMeta,
        nextDueMileage.isAcceptableOrUnknown(
          data['next_due_mileage']!,
          _nextDueMileageMeta,
        ),
      );
    }
    if (data.containsKey('next_due_on')) {
      context.handle(
        _nextDueOnMeta,
        nextDueOn.isAcceptableOrUnknown(data['next_due_on']!, _nextDueOnMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('initial_service_required')) {
      context.handle(
        _initialServiceRequiredMeta,
        initialServiceRequired.isAcceptableOrUnknown(
          data['initial_service_required']!,
          _initialServiceRequiredMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('catalog_key')) {
      context.handle(
        _catalogKeyMeta,
        catalogKey.isAcceptableOrUnknown(data['catalog_key']!, _catalogKeyMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  PlanItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baselineDueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}baseline_due_on'],
      ),
      baselineDueMileage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_due_mileage'],
      ),
      manualOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}manual_on'],
      ),
      manualServiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_service_id'],
      ),
      baselineEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}baseline_enabled'],
      )!,
      timeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_count'],
      ),
      timeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_unit'],
      ),
      warningDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warning_days'],
      ),
      warningDistance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}warning_distance'],
      ),
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      intervalDistance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_distance'],
      ),
      nextDueMileage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}next_due_mileage'],
      ),
      nextDueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_on'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      initialServiceRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}initial_service_required'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      catalogKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_key'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlanItemRecordsTable createAlias(String alias) {
    return $PlanItemRecordsTable(attachedDatabase, alias);
  }
}

class PlanItemRecord extends DataClass implements Insertable<PlanItemRecord> {
  final String id;
  final String vehicleId;
  final String name;
  final DateTime? baselineDueOn;
  final double? baselineDueMileage;
  final DateTime? manualOn;
  final String? manualServiceId;
  final bool baselineEnabled;
  final int? timeCount;
  final String? timeUnit;
  final int? warningDays;
  final double? warningDistance;
  final int? intervalDays;
  final double? intervalDistance;
  final double? nextDueMileage;
  final DateTime? nextDueOn;
  final bool enabled;
  final bool initialServiceRequired;
  final String? notes;
  final String? catalogKey;
  final String? createdBy;
  final DateTime updatedAt;
  final DateTime createdAt;
  const PlanItemRecord({
    required this.id,
    required this.vehicleId,
    required this.name,
    this.baselineDueOn,
    this.baselineDueMileage,
    this.manualOn,
    this.manualServiceId,
    required this.baselineEnabled,
    this.timeCount,
    this.timeUnit,
    this.warningDays,
    this.warningDistance,
    this.intervalDays,
    this.intervalDistance,
    this.nextDueMileage,
    this.nextDueOn,
    required this.enabled,
    required this.initialServiceRequired,
    this.notes,
    this.catalogKey,
    this.createdBy,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || baselineDueOn != null) {
      map['baseline_due_on'] = Variable<DateTime>(baselineDueOn);
    }
    if (!nullToAbsent || baselineDueMileage != null) {
      map['baseline_due_mileage'] = Variable<double>(baselineDueMileage);
    }
    if (!nullToAbsent || manualOn != null) {
      map['manual_on'] = Variable<DateTime>(manualOn);
    }
    if (!nullToAbsent || manualServiceId != null) {
      map['manual_service_id'] = Variable<String>(manualServiceId);
    }
    map['baseline_enabled'] = Variable<bool>(baselineEnabled);
    if (!nullToAbsent || timeCount != null) {
      map['time_count'] = Variable<int>(timeCount);
    }
    if (!nullToAbsent || timeUnit != null) {
      map['time_unit'] = Variable<String>(timeUnit);
    }
    if (!nullToAbsent || warningDays != null) {
      map['warning_days'] = Variable<int>(warningDays);
    }
    if (!nullToAbsent || warningDistance != null) {
      map['warning_distance'] = Variable<double>(warningDistance);
    }
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    if (!nullToAbsent || intervalDistance != null) {
      map['interval_distance'] = Variable<double>(intervalDistance);
    }
    if (!nullToAbsent || nextDueMileage != null) {
      map['next_due_mileage'] = Variable<double>(nextDueMileage);
    }
    if (!nullToAbsent || nextDueOn != null) {
      map['next_due_on'] = Variable<DateTime>(nextDueOn);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['initial_service_required'] = Variable<bool>(initialServiceRequired);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || catalogKey != null) {
      map['catalog_key'] = Variable<String>(catalogKey);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlanItemRecordsCompanion toCompanion(bool nullToAbsent) {
    return PlanItemRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      name: Value(name),
      baselineDueOn: baselineDueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineDueOn),
      baselineDueMileage: baselineDueMileage == null && nullToAbsent
          ? const Value.absent()
          : Value(baselineDueMileage),
      manualOn: manualOn == null && nullToAbsent
          ? const Value.absent()
          : Value(manualOn),
      manualServiceId: manualServiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(manualServiceId),
      baselineEnabled: Value(baselineEnabled),
      timeCount: timeCount == null && nullToAbsent
          ? const Value.absent()
          : Value(timeCount),
      timeUnit: timeUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(timeUnit),
      warningDays: warningDays == null && nullToAbsent
          ? const Value.absent()
          : Value(warningDays),
      warningDistance: warningDistance == null && nullToAbsent
          ? const Value.absent()
          : Value(warningDistance),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      intervalDistance: intervalDistance == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDistance),
      nextDueMileage: nextDueMileage == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueMileage),
      nextDueOn: nextDueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueOn),
      enabled: Value(enabled),
      initialServiceRequired: Value(initialServiceRequired),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      catalogKey: catalogKey == null && nullToAbsent
          ? const Value.absent()
          : Value(catalogKey),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PlanItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanItemRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      name: serializer.fromJson<String>(json['name']),
      baselineDueOn: serializer.fromJson<DateTime?>(json['baselineDueOn']),
      baselineDueMileage: serializer.fromJson<double?>(
        json['baselineDueMileage'],
      ),
      manualOn: serializer.fromJson<DateTime?>(json['manualOn']),
      manualServiceId: serializer.fromJson<String?>(json['manualServiceId']),
      baselineEnabled: serializer.fromJson<bool>(json['baselineEnabled']),
      timeCount: serializer.fromJson<int?>(json['timeCount']),
      timeUnit: serializer.fromJson<String?>(json['timeUnit']),
      warningDays: serializer.fromJson<int?>(json['warningDays']),
      warningDistance: serializer.fromJson<double?>(json['warningDistance']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      intervalDistance: serializer.fromJson<double?>(json['intervalDistance']),
      nextDueMileage: serializer.fromJson<double?>(json['nextDueMileage']),
      nextDueOn: serializer.fromJson<DateTime?>(json['nextDueOn']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      initialServiceRequired: serializer.fromJson<bool>(
        json['initialServiceRequired'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      catalogKey: serializer.fromJson<String?>(json['catalogKey']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'name': serializer.toJson<String>(name),
      'baselineDueOn': serializer.toJson<DateTime?>(baselineDueOn),
      'baselineDueMileage': serializer.toJson<double?>(baselineDueMileage),
      'manualOn': serializer.toJson<DateTime?>(manualOn),
      'manualServiceId': serializer.toJson<String?>(manualServiceId),
      'baselineEnabled': serializer.toJson<bool>(baselineEnabled),
      'timeCount': serializer.toJson<int?>(timeCount),
      'timeUnit': serializer.toJson<String?>(timeUnit),
      'warningDays': serializer.toJson<int?>(warningDays),
      'warningDistance': serializer.toJson<double?>(warningDistance),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'intervalDistance': serializer.toJson<double?>(intervalDistance),
      'nextDueMileage': serializer.toJson<double?>(nextDueMileage),
      'nextDueOn': serializer.toJson<DateTime?>(nextDueOn),
      'enabled': serializer.toJson<bool>(enabled),
      'initialServiceRequired': serializer.toJson<bool>(initialServiceRequired),
      'notes': serializer.toJson<String?>(notes),
      'catalogKey': serializer.toJson<String?>(catalogKey),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlanItemRecord copyWith({
    String? id,
    String? vehicleId,
    String? name,
    Value<DateTime?> baselineDueOn = const Value.absent(),
    Value<double?> baselineDueMileage = const Value.absent(),
    Value<DateTime?> manualOn = const Value.absent(),
    Value<String?> manualServiceId = const Value.absent(),
    bool? baselineEnabled,
    Value<int?> timeCount = const Value.absent(),
    Value<String?> timeUnit = const Value.absent(),
    Value<int?> warningDays = const Value.absent(),
    Value<double?> warningDistance = const Value.absent(),
    Value<int?> intervalDays = const Value.absent(),
    Value<double?> intervalDistance = const Value.absent(),
    Value<double?> nextDueMileage = const Value.absent(),
    Value<DateTime?> nextDueOn = const Value.absent(),
    bool? enabled,
    bool? initialServiceRequired,
    Value<String?> notes = const Value.absent(),
    Value<String?> catalogKey = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => PlanItemRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    name: name ?? this.name,
    baselineDueOn: baselineDueOn.present
        ? baselineDueOn.value
        : this.baselineDueOn,
    baselineDueMileage: baselineDueMileage.present
        ? baselineDueMileage.value
        : this.baselineDueMileage,
    manualOn: manualOn.present ? manualOn.value : this.manualOn,
    manualServiceId: manualServiceId.present
        ? manualServiceId.value
        : this.manualServiceId,
    baselineEnabled: baselineEnabled ?? this.baselineEnabled,
    timeCount: timeCount.present ? timeCount.value : this.timeCount,
    timeUnit: timeUnit.present ? timeUnit.value : this.timeUnit,
    warningDays: warningDays.present ? warningDays.value : this.warningDays,
    warningDistance: warningDistance.present
        ? warningDistance.value
        : this.warningDistance,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    intervalDistance: intervalDistance.present
        ? intervalDistance.value
        : this.intervalDistance,
    nextDueMileage: nextDueMileage.present
        ? nextDueMileage.value
        : this.nextDueMileage,
    nextDueOn: nextDueOn.present ? nextDueOn.value : this.nextDueOn,
    enabled: enabled ?? this.enabled,
    initialServiceRequired:
        initialServiceRequired ?? this.initialServiceRequired,
    notes: notes.present ? notes.value : this.notes,
    catalogKey: catalogKey.present ? catalogKey.value : this.catalogKey,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PlanItemRecord copyWithCompanion(PlanItemRecordsCompanion data) {
    return PlanItemRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      name: data.name.present ? data.name.value : this.name,
      baselineDueOn: data.baselineDueOn.present
          ? data.baselineDueOn.value
          : this.baselineDueOn,
      baselineDueMileage: data.baselineDueMileage.present
          ? data.baselineDueMileage.value
          : this.baselineDueMileage,
      manualOn: data.manualOn.present ? data.manualOn.value : this.manualOn,
      manualServiceId: data.manualServiceId.present
          ? data.manualServiceId.value
          : this.manualServiceId,
      baselineEnabled: data.baselineEnabled.present
          ? data.baselineEnabled.value
          : this.baselineEnabled,
      timeCount: data.timeCount.present ? data.timeCount.value : this.timeCount,
      timeUnit: data.timeUnit.present ? data.timeUnit.value : this.timeUnit,
      warningDays: data.warningDays.present
          ? data.warningDays.value
          : this.warningDays,
      warningDistance: data.warningDistance.present
          ? data.warningDistance.value
          : this.warningDistance,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      intervalDistance: data.intervalDistance.present
          ? data.intervalDistance.value
          : this.intervalDistance,
      nextDueMileage: data.nextDueMileage.present
          ? data.nextDueMileage.value
          : this.nextDueMileage,
      nextDueOn: data.nextDueOn.present ? data.nextDueOn.value : this.nextDueOn,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      initialServiceRequired: data.initialServiceRequired.present
          ? data.initialServiceRequired.value
          : this.initialServiceRequired,
      notes: data.notes.present ? data.notes.value : this.notes,
      catalogKey: data.catalogKey.present
          ? data.catalogKey.value
          : this.catalogKey,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanItemRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('baselineDueOn: $baselineDueOn, ')
          ..write('baselineDueMileage: $baselineDueMileage, ')
          ..write('manualOn: $manualOn, ')
          ..write('manualServiceId: $manualServiceId, ')
          ..write('baselineEnabled: $baselineEnabled, ')
          ..write('timeCount: $timeCount, ')
          ..write('timeUnit: $timeUnit, ')
          ..write('warningDays: $warningDays, ')
          ..write('warningDistance: $warningDistance, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalDistance: $intervalDistance, ')
          ..write('nextDueMileage: $nextDueMileage, ')
          ..write('nextDueOn: $nextDueOn, ')
          ..write('enabled: $enabled, ')
          ..write('initialServiceRequired: $initialServiceRequired, ')
          ..write('notes: $notes, ')
          ..write('catalogKey: $catalogKey, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    vehicleId,
    name,
    baselineDueOn,
    baselineDueMileage,
    manualOn,
    manualServiceId,
    baselineEnabled,
    timeCount,
    timeUnit,
    warningDays,
    warningDistance,
    intervalDays,
    intervalDistance,
    nextDueMileage,
    nextDueOn,
    enabled,
    initialServiceRequired,
    notes,
    catalogKey,
    createdBy,
    updatedAt,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanItemRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.name == this.name &&
          other.baselineDueOn == this.baselineDueOn &&
          other.baselineDueMileage == this.baselineDueMileage &&
          other.manualOn == this.manualOn &&
          other.manualServiceId == this.manualServiceId &&
          other.baselineEnabled == this.baselineEnabled &&
          other.timeCount == this.timeCount &&
          other.timeUnit == this.timeUnit &&
          other.warningDays == this.warningDays &&
          other.warningDistance == this.warningDistance &&
          other.intervalDays == this.intervalDays &&
          other.intervalDistance == this.intervalDistance &&
          other.nextDueMileage == this.nextDueMileage &&
          other.nextDueOn == this.nextDueOn &&
          other.enabled == this.enabled &&
          other.initialServiceRequired == this.initialServiceRequired &&
          other.notes == this.notes &&
          other.catalogKey == this.catalogKey &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class PlanItemRecordsCompanion extends UpdateCompanion<PlanItemRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> name;
  final Value<DateTime?> baselineDueOn;
  final Value<double?> baselineDueMileage;
  final Value<DateTime?> manualOn;
  final Value<String?> manualServiceId;
  final Value<bool> baselineEnabled;
  final Value<int?> timeCount;
  final Value<String?> timeUnit;
  final Value<int?> warningDays;
  final Value<double?> warningDistance;
  final Value<int?> intervalDays;
  final Value<double?> intervalDistance;
  final Value<double?> nextDueMileage;
  final Value<DateTime?> nextDueOn;
  final Value<bool> enabled;
  final Value<bool> initialServiceRequired;
  final Value<String?> notes;
  final Value<String?> catalogKey;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PlanItemRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.name = const Value.absent(),
    this.baselineDueOn = const Value.absent(),
    this.baselineDueMileage = const Value.absent(),
    this.manualOn = const Value.absent(),
    this.manualServiceId = const Value.absent(),
    this.baselineEnabled = const Value.absent(),
    this.timeCount = const Value.absent(),
    this.timeUnit = const Value.absent(),
    this.warningDays = const Value.absent(),
    this.warningDistance = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.intervalDistance = const Value.absent(),
    this.nextDueMileage = const Value.absent(),
    this.nextDueOn = const Value.absent(),
    this.enabled = const Value.absent(),
    this.initialServiceRequired = const Value.absent(),
    this.notes = const Value.absent(),
    this.catalogKey = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanItemRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    required String name,
    this.baselineDueOn = const Value.absent(),
    this.baselineDueMileage = const Value.absent(),
    this.manualOn = const Value.absent(),
    this.manualServiceId = const Value.absent(),
    this.baselineEnabled = const Value.absent(),
    this.timeCount = const Value.absent(),
    this.timeUnit = const Value.absent(),
    this.warningDays = const Value.absent(),
    this.warningDistance = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.intervalDistance = const Value.absent(),
    this.nextDueMileage = const Value.absent(),
    this.nextDueOn = const Value.absent(),
    this.enabled = const Value.absent(),
    this.initialServiceRequired = const Value.absent(),
    this.notes = const Value.absent(),
    this.catalogKey = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       name = Value(name),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<PlanItemRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? name,
    Expression<DateTime>? baselineDueOn,
    Expression<double>? baselineDueMileage,
    Expression<DateTime>? manualOn,
    Expression<String>? manualServiceId,
    Expression<bool>? baselineEnabled,
    Expression<int>? timeCount,
    Expression<String>? timeUnit,
    Expression<int>? warningDays,
    Expression<double>? warningDistance,
    Expression<int>? intervalDays,
    Expression<double>? intervalDistance,
    Expression<double>? nextDueMileage,
    Expression<DateTime>? nextDueOn,
    Expression<bool>? enabled,
    Expression<bool>? initialServiceRequired,
    Expression<String>? notes,
    Expression<String>? catalogKey,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (name != null) 'name': name,
      if (baselineDueOn != null) 'baseline_due_on': baselineDueOn,
      if (baselineDueMileage != null)
        'baseline_due_mileage': baselineDueMileage,
      if (manualOn != null) 'manual_on': manualOn,
      if (manualServiceId != null) 'manual_service_id': manualServiceId,
      if (baselineEnabled != null) 'baseline_enabled': baselineEnabled,
      if (timeCount != null) 'time_count': timeCount,
      if (timeUnit != null) 'time_unit': timeUnit,
      if (warningDays != null) 'warning_days': warningDays,
      if (warningDistance != null) 'warning_distance': warningDistance,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (intervalDistance != null) 'interval_distance': intervalDistance,
      if (nextDueMileage != null) 'next_due_mileage': nextDueMileage,
      if (nextDueOn != null) 'next_due_on': nextDueOn,
      if (enabled != null) 'enabled': enabled,
      if (initialServiceRequired != null)
        'initial_service_required': initialServiceRequired,
      if (notes != null) 'notes': notes,
      if (catalogKey != null) 'catalog_key': catalogKey,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanItemRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? name,
    Value<DateTime?>? baselineDueOn,
    Value<double?>? baselineDueMileage,
    Value<DateTime?>? manualOn,
    Value<String?>? manualServiceId,
    Value<bool>? baselineEnabled,
    Value<int?>? timeCount,
    Value<String?>? timeUnit,
    Value<int?>? warningDays,
    Value<double?>? warningDistance,
    Value<int?>? intervalDays,
    Value<double?>? intervalDistance,
    Value<double?>? nextDueMileage,
    Value<DateTime?>? nextDueOn,
    Value<bool>? enabled,
    Value<bool>? initialServiceRequired,
    Value<String?>? notes,
    Value<String?>? catalogKey,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PlanItemRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      name: name ?? this.name,
      baselineDueOn: baselineDueOn ?? this.baselineDueOn,
      baselineDueMileage: baselineDueMileage ?? this.baselineDueMileage,
      manualOn: manualOn ?? this.manualOn,
      manualServiceId: manualServiceId ?? this.manualServiceId,
      baselineEnabled: baselineEnabled ?? this.baselineEnabled,
      timeCount: timeCount ?? this.timeCount,
      timeUnit: timeUnit ?? this.timeUnit,
      warningDays: warningDays ?? this.warningDays,
      warningDistance: warningDistance ?? this.warningDistance,
      intervalDays: intervalDays ?? this.intervalDays,
      intervalDistance: intervalDistance ?? this.intervalDistance,
      nextDueMileage: nextDueMileage ?? this.nextDueMileage,
      nextDueOn: nextDueOn ?? this.nextDueOn,
      enabled: enabled ?? this.enabled,
      initialServiceRequired:
          initialServiceRequired ?? this.initialServiceRequired,
      notes: notes ?? this.notes,
      catalogKey: catalogKey ?? this.catalogKey,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baselineDueOn.present) {
      map['baseline_due_on'] = Variable<DateTime>(baselineDueOn.value);
    }
    if (baselineDueMileage.present) {
      map['baseline_due_mileage'] = Variable<double>(baselineDueMileage.value);
    }
    if (manualOn.present) {
      map['manual_on'] = Variable<DateTime>(manualOn.value);
    }
    if (manualServiceId.present) {
      map['manual_service_id'] = Variable<String>(manualServiceId.value);
    }
    if (baselineEnabled.present) {
      map['baseline_enabled'] = Variable<bool>(baselineEnabled.value);
    }
    if (timeCount.present) {
      map['time_count'] = Variable<int>(timeCount.value);
    }
    if (timeUnit.present) {
      map['time_unit'] = Variable<String>(timeUnit.value);
    }
    if (warningDays.present) {
      map['warning_days'] = Variable<int>(warningDays.value);
    }
    if (warningDistance.present) {
      map['warning_distance'] = Variable<double>(warningDistance.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (intervalDistance.present) {
      map['interval_distance'] = Variable<double>(intervalDistance.value);
    }
    if (nextDueMileage.present) {
      map['next_due_mileage'] = Variable<double>(nextDueMileage.value);
    }
    if (nextDueOn.present) {
      map['next_due_on'] = Variable<DateTime>(nextDueOn.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (initialServiceRequired.present) {
      map['initial_service_required'] = Variable<bool>(
        initialServiceRequired.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (catalogKey.present) {
      map['catalog_key'] = Variable<String>(catalogKey.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('PlanItemRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('baselineDueOn: $baselineDueOn, ')
          ..write('baselineDueMileage: $baselineDueMileage, ')
          ..write('manualOn: $manualOn, ')
          ..write('manualServiceId: $manualServiceId, ')
          ..write('baselineEnabled: $baselineEnabled, ')
          ..write('timeCount: $timeCount, ')
          ..write('timeUnit: $timeUnit, ')
          ..write('warningDays: $warningDays, ')
          ..write('warningDistance: $warningDistance, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalDistance: $intervalDistance, ')
          ..write('nextDueMileage: $nextDueMileage, ')
          ..write('nextDueOn: $nextDueOn, ')
          ..write('enabled: $enabled, ')
          ..write('initialServiceRequired: $initialServiceRequired, ')
          ..write('notes: $notes, ')
          ..write('catalogKey: $catalogKey, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceRecordRowsTable extends ServiceRecordRows
    with TableInfo<$ServiceRecordRowsTable, ServiceRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceRecordRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _isReadingMeta = const VerificationMeta(
    'isReading',
  );
  @override
  late final GeneratedColumn<bool> isReading = GeneratedColumn<bool>(
    'is_reading',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_reading" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servicedOnMeta = const VerificationMeta(
    'servicedOn',
  );
  @override
  late final GeneratedColumn<DateTime> servicedOn = GeneratedColumn<DateTime>(
    'serviced_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerMeta = const VerificationMeta(
    'odometer',
  );
  @override
  late final GeneratedColumn<double> odometer = GeneratedColumn<double>(
    'odometer',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workshopNameMeta = const VerificationMeta(
    'workshopName',
  );
  @override
  late final GeneratedColumn<String> workshopName = GeneratedColumn<String>(
    'workshop_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _receiptLocalPathMeta = const VerificationMeta(
    'receiptLocalPath',
  );
  @override
  late final GeneratedColumn<String> receiptLocalPath = GeneratedColumn<String>(
    'receipt_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptMediaIdMeta = const VerificationMeta(
    'receiptMediaId',
  );
  @override
  late final GeneratedColumn<String> receiptMediaId = GeneratedColumn<String>(
    'receipt_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    isReading,
    currency,
    id,
    vehicleId,
    title,
    servicedOn,
    odometer,
    totalCost,
    workshopName,
    notes,
    receiptLocalPath,
    receiptMediaId,
    createdBy,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_reading')) {
      context.handle(
        _isReadingMeta,
        isReading.isAcceptableOrUnknown(data['is_reading']!, _isReadingMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('serviced_on')) {
      context.handle(
        _servicedOnMeta,
        servicedOn.isAcceptableOrUnknown(data['serviced_on']!, _servicedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_servicedOnMeta);
    }
    if (data.containsKey('odometer')) {
      context.handle(
        _odometerMeta,
        odometer.isAcceptableOrUnknown(data['odometer']!, _odometerMeta),
      );
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCostMeta);
    }
    if (data.containsKey('workshop_name')) {
      context.handle(
        _workshopNameMeta,
        workshopName.isAcceptableOrUnknown(
          data['workshop_name']!,
          _workshopNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('receipt_local_path')) {
      context.handle(
        _receiptLocalPathMeta,
        receiptLocalPath.isAcceptableOrUnknown(
          data['receipt_local_path']!,
          _receiptLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('receipt_media_id')) {
      context.handle(
        _receiptMediaIdMeta,
        receiptMediaId.isAcceptableOrUnknown(
          data['receipt_media_id']!,
          _receiptMediaIdMeta,
        ),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  ServiceRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceRecordRow(
      isReading: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_reading'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      servicedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}serviced_on'],
      )!,
      odometer: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}odometer'],
      ),
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cost'],
      )!,
      workshopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workshop_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      receiptLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_local_path'],
      ),
      receiptMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_media_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ServiceRecordRowsTable createAlias(String alias) {
    return $ServiceRecordRowsTable(attachedDatabase, alias);
  }
}

class ServiceRecordRow extends DataClass
    implements Insertable<ServiceRecordRow> {
  final bool isReading;
  final String currency;
  final String id;
  final String vehicleId;
  final String title;
  final DateTime servicedOn;
  final double? odometer;
  final double totalCost;
  final String? workshopName;
  final String? notes;
  final String? receiptLocalPath;
  final String? receiptMediaId;
  final String? createdBy;
  final DateTime updatedAt;
  final DateTime createdAt;
  const ServiceRecordRow({
    required this.isReading,
    required this.currency,
    required this.id,
    required this.vehicleId,
    required this.title,
    required this.servicedOn,
    this.odometer,
    required this.totalCost,
    this.workshopName,
    this.notes,
    this.receiptLocalPath,
    this.receiptMediaId,
    this.createdBy,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['is_reading'] = Variable<bool>(isReading);
    map['currency'] = Variable<String>(currency);
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['title'] = Variable<String>(title);
    map['serviced_on'] = Variable<DateTime>(servicedOn);
    if (!nullToAbsent || odometer != null) {
      map['odometer'] = Variable<double>(odometer);
    }
    map['total_cost'] = Variable<double>(totalCost);
    if (!nullToAbsent || workshopName != null) {
      map['workshop_name'] = Variable<String>(workshopName);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || receiptLocalPath != null) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath);
    }
    if (!nullToAbsent || receiptMediaId != null) {
      map['receipt_media_id'] = Variable<String>(receiptMediaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ServiceRecordRowsCompanion toCompanion(bool nullToAbsent) {
    return ServiceRecordRowsCompanion(
      isReading: Value(isReading),
      currency: Value(currency),
      id: Value(id),
      vehicleId: Value(vehicleId),
      title: Value(title),
      servicedOn: Value(servicedOn),
      odometer: odometer == null && nullToAbsent
          ? const Value.absent()
          : Value(odometer),
      totalCost: Value(totalCost),
      workshopName: workshopName == null && nullToAbsent
          ? const Value.absent()
          : Value(workshopName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      receiptLocalPath: receiptLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptLocalPath),
      receiptMediaId: receiptMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptMediaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory ServiceRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceRecordRow(
      isReading: serializer.fromJson<bool>(json['isReading']),
      currency: serializer.fromJson<String>(json['currency']),
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      title: serializer.fromJson<String>(json['title']),
      servicedOn: serializer.fromJson<DateTime>(json['servicedOn']),
      odometer: serializer.fromJson<double?>(json['odometer']),
      totalCost: serializer.fromJson<double>(json['totalCost']),
      workshopName: serializer.fromJson<String?>(json['workshopName']),
      notes: serializer.fromJson<String?>(json['notes']),
      receiptLocalPath: serializer.fromJson<String?>(json['receiptLocalPath']),
      receiptMediaId: serializer.fromJson<String?>(json['receiptMediaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'isReading': serializer.toJson<bool>(isReading),
      'currency': serializer.toJson<String>(currency),
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'title': serializer.toJson<String>(title),
      'servicedOn': serializer.toJson<DateTime>(servicedOn),
      'odometer': serializer.toJson<double?>(odometer),
      'totalCost': serializer.toJson<double>(totalCost),
      'workshopName': serializer.toJson<String?>(workshopName),
      'notes': serializer.toJson<String?>(notes),
      'receiptLocalPath': serializer.toJson<String?>(receiptLocalPath),
      'receiptMediaId': serializer.toJson<String?>(receiptMediaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ServiceRecordRow copyWith({
    bool? isReading,
    String? currency,
    String? id,
    String? vehicleId,
    String? title,
    DateTime? servicedOn,
    Value<double?> odometer = const Value.absent(),
    double? totalCost,
    Value<String?> workshopName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> receiptLocalPath = const Value.absent(),
    Value<String?> receiptMediaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => ServiceRecordRow(
    isReading: isReading ?? this.isReading,
    currency: currency ?? this.currency,
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    title: title ?? this.title,
    servicedOn: servicedOn ?? this.servicedOn,
    odometer: odometer.present ? odometer.value : this.odometer,
    totalCost: totalCost ?? this.totalCost,
    workshopName: workshopName.present ? workshopName.value : this.workshopName,
    notes: notes.present ? notes.value : this.notes,
    receiptLocalPath: receiptLocalPath.present
        ? receiptLocalPath.value
        : this.receiptLocalPath,
    receiptMediaId: receiptMediaId.present
        ? receiptMediaId.value
        : this.receiptMediaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ServiceRecordRow copyWithCompanion(ServiceRecordRowsCompanion data) {
    return ServiceRecordRow(
      isReading: data.isReading.present ? data.isReading.value : this.isReading,
      currency: data.currency.present ? data.currency.value : this.currency,
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      title: data.title.present ? data.title.value : this.title,
      servicedOn: data.servicedOn.present
          ? data.servicedOn.value
          : this.servicedOn,
      odometer: data.odometer.present ? data.odometer.value : this.odometer,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      workshopName: data.workshopName.present
          ? data.workshopName.value
          : this.workshopName,
      notes: data.notes.present ? data.notes.value : this.notes,
      receiptLocalPath: data.receiptLocalPath.present
          ? data.receiptLocalPath.value
          : this.receiptLocalPath,
      receiptMediaId: data.receiptMediaId.present
          ? data.receiptMediaId.value
          : this.receiptMediaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceRecordRow(')
          ..write('isReading: $isReading, ')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('title: $title, ')
          ..write('servicedOn: $servicedOn, ')
          ..write('odometer: $odometer, ')
          ..write('totalCost: $totalCost, ')
          ..write('workshopName: $workshopName, ')
          ..write('notes: $notes, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptMediaId: $receiptMediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    isReading,
    currency,
    id,
    vehicleId,
    title,
    servicedOn,
    odometer,
    totalCost,
    workshopName,
    notes,
    receiptLocalPath,
    receiptMediaId,
    createdBy,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceRecordRow &&
          other.isReading == this.isReading &&
          other.currency == this.currency &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.title == this.title &&
          other.servicedOn == this.servicedOn &&
          other.odometer == this.odometer &&
          other.totalCost == this.totalCost &&
          other.workshopName == this.workshopName &&
          other.notes == this.notes &&
          other.receiptLocalPath == this.receiptLocalPath &&
          other.receiptMediaId == this.receiptMediaId &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class ServiceRecordRowsCompanion extends UpdateCompanion<ServiceRecordRow> {
  final Value<bool> isReading;
  final Value<String> currency;
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> title;
  final Value<DateTime> servicedOn;
  final Value<double?> odometer;
  final Value<double> totalCost;
  final Value<String?> workshopName;
  final Value<String?> notes;
  final Value<String?> receiptLocalPath;
  final Value<String?> receiptMediaId;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ServiceRecordRowsCompanion({
    this.isReading = const Value.absent(),
    this.currency = const Value.absent(),
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.title = const Value.absent(),
    this.servicedOn = const Value.absent(),
    this.odometer = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.workshopName = const Value.absent(),
    this.notes = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptMediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceRecordRowsCompanion.insert({
    this.isReading = const Value.absent(),
    this.currency = const Value.absent(),
    required String id,
    required String vehicleId,
    required String title,
    required DateTime servicedOn,
    this.odometer = const Value.absent(),
    required double totalCost,
    this.workshopName = const Value.absent(),
    this.notes = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptMediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       title = Value(title),
       servicedOn = Value(servicedOn),
       totalCost = Value(totalCost),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<ServiceRecordRow> custom({
    Expression<bool>? isReading,
    Expression<String>? currency,
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? title,
    Expression<DateTime>? servicedOn,
    Expression<double>? odometer,
    Expression<double>? totalCost,
    Expression<String>? workshopName,
    Expression<String>? notes,
    Expression<String>? receiptLocalPath,
    Expression<String>? receiptMediaId,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (isReading != null) 'is_reading': isReading,
      if (currency != null) 'currency': currency,
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (title != null) 'title': title,
      if (servicedOn != null) 'serviced_on': servicedOn,
      if (odometer != null) 'odometer': odometer,
      if (totalCost != null) 'total_cost': totalCost,
      if (workshopName != null) 'workshop_name': workshopName,
      if (notes != null) 'notes': notes,
      if (receiptLocalPath != null) 'receipt_local_path': receiptLocalPath,
      if (receiptMediaId != null) 'receipt_media_id': receiptMediaId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceRecordRowsCompanion copyWith({
    Value<bool>? isReading,
    Value<String>? currency,
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? title,
    Value<DateTime>? servicedOn,
    Value<double?>? odometer,
    Value<double>? totalCost,
    Value<String?>? workshopName,
    Value<String?>? notes,
    Value<String?>? receiptLocalPath,
    Value<String?>? receiptMediaId,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ServiceRecordRowsCompanion(
      isReading: isReading ?? this.isReading,
      currency: currency ?? this.currency,
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      title: title ?? this.title,
      servicedOn: servicedOn ?? this.servicedOn,
      odometer: odometer ?? this.odometer,
      totalCost: totalCost ?? this.totalCost,
      workshopName: workshopName ?? this.workshopName,
      notes: notes ?? this.notes,
      receiptLocalPath: receiptLocalPath ?? this.receiptLocalPath,
      receiptMediaId: receiptMediaId ?? this.receiptMediaId,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (isReading.present) {
      map['is_reading'] = Variable<bool>(isReading.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (servicedOn.present) {
      map['serviced_on'] = Variable<DateTime>(servicedOn.value);
    }
    if (odometer.present) {
      map['odometer'] = Variable<double>(odometer.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (workshopName.present) {
      map['workshop_name'] = Variable<String>(workshopName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (receiptLocalPath.present) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath.value);
    }
    if (receiptMediaId.present) {
      map['receipt_media_id'] = Variable<String>(receiptMediaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('ServiceRecordRowsCompanion(')
          ..write('isReading: $isReading, ')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('title: $title, ')
          ..write('servicedOn: $servicedOn, ')
          ..write('odometer: $odometer, ')
          ..write('totalCost: $totalCost, ')
          ..write('workshopName: $workshopName, ')
          ..write('notes: $notes, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptMediaId: $receiptMediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceLineRecordsTable extends ServiceLineRecords
    with TableInfo<$ServiceLineRecordsTable, ServiceLineRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceLineRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceRecordIdMeta = const VerificationMeta(
    'serviceRecordId',
  );
  @override
  late final GeneratedColumn<String> serviceRecordId = GeneratedColumn<String>(
    'service_record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _lineCostMeta = const VerificationMeta(
    'lineCost',
  );
  @override
  late final GeneratedColumn<double> lineCost = GeneratedColumn<double>(
    'line_cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serviceRecordId,
    planItemId,
    name,
    lineCost,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_record_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServiceLineRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('service_record_id')) {
      context.handle(
        _serviceRecordIdMeta,
        serviceRecordId.isAcceptableOrUnknown(
          data['service_record_id']!,
          _serviceRecordIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceRecordIdMeta);
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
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
    if (data.containsKey('line_cost')) {
      context.handle(
        _lineCostMeta,
        lineCost.isAcceptableOrUnknown(data['line_cost']!, _lineCostMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceLineRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceLineRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serviceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_record_id'],
      )!,
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lineCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}line_cost'],
      ),
    );
  }

  @override
  $ServiceLineRecordsTable createAlias(String alias) {
    return $ServiceLineRecordsTable(attachedDatabase, alias);
  }
}

class ServiceLineRecord extends DataClass
    implements Insertable<ServiceLineRecord> {
  final String id;
  final String serviceRecordId;
  final String? planItemId;
  final String name;
  final double? lineCost;
  const ServiceLineRecord({
    required this.id,
    required this.serviceRecordId,
    this.planItemId,
    required this.name,
    this.lineCost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_record_id'] = Variable<String>(serviceRecordId);
    if (!nullToAbsent || planItemId != null) {
      map['plan_item_id'] = Variable<String>(planItemId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || lineCost != null) {
      map['line_cost'] = Variable<double>(lineCost);
    }
    return map;
  }

  ServiceLineRecordsCompanion toCompanion(bool nullToAbsent) {
    return ServiceLineRecordsCompanion(
      id: Value(id),
      serviceRecordId: Value(serviceRecordId),
      planItemId: planItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(planItemId),
      name: Value(name),
      lineCost: lineCost == null && nullToAbsent
          ? const Value.absent()
          : Value(lineCost),
    );
  }

  factory ServiceLineRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceLineRecord(
      id: serializer.fromJson<String>(json['id']),
      serviceRecordId: serializer.fromJson<String>(json['serviceRecordId']),
      planItemId: serializer.fromJson<String?>(json['planItemId']),
      name: serializer.fromJson<String>(json['name']),
      lineCost: serializer.fromJson<double?>(json['lineCost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serviceRecordId': serializer.toJson<String>(serviceRecordId),
      'planItemId': serializer.toJson<String?>(planItemId),
      'name': serializer.toJson<String>(name),
      'lineCost': serializer.toJson<double?>(lineCost),
    };
  }

  ServiceLineRecord copyWith({
    String? id,
    String? serviceRecordId,
    Value<String?> planItemId = const Value.absent(),
    String? name,
    Value<double?> lineCost = const Value.absent(),
  }) => ServiceLineRecord(
    id: id ?? this.id,
    serviceRecordId: serviceRecordId ?? this.serviceRecordId,
    planItemId: planItemId.present ? planItemId.value : this.planItemId,
    name: name ?? this.name,
    lineCost: lineCost.present ? lineCost.value : this.lineCost,
  );
  ServiceLineRecord copyWithCompanion(ServiceLineRecordsCompanion data) {
    return ServiceLineRecord(
      id: data.id.present ? data.id.value : this.id,
      serviceRecordId: data.serviceRecordId.present
          ? data.serviceRecordId.value
          : this.serviceRecordId,
      planItemId: data.planItemId.present
          ? data.planItemId.value
          : this.planItemId,
      name: data.name.present ? data.name.value : this.name,
      lineCost: data.lineCost.present ? data.lineCost.value : this.lineCost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceLineRecord(')
          ..write('id: $id, ')
          ..write('serviceRecordId: $serviceRecordId, ')
          ..write('planItemId: $planItemId, ')
          ..write('name: $name, ')
          ..write('lineCost: $lineCost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, serviceRecordId, planItemId, name, lineCost);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceLineRecord &&
          other.id == this.id &&
          other.serviceRecordId == this.serviceRecordId &&
          other.planItemId == this.planItemId &&
          other.name == this.name &&
          other.lineCost == this.lineCost);
}

class ServiceLineRecordsCompanion extends UpdateCompanion<ServiceLineRecord> {
  final Value<String> id;
  final Value<String> serviceRecordId;
  final Value<String?> planItemId;
  final Value<String> name;
  final Value<double?> lineCost;
  final Value<int> rowid;
  const ServiceLineRecordsCompanion({
    this.id = const Value.absent(),
    this.serviceRecordId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.name = const Value.absent(),
    this.lineCost = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceLineRecordsCompanion.insert({
    required String id,
    required String serviceRecordId,
    this.planItemId = const Value.absent(),
    required String name,
    this.lineCost = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       serviceRecordId = Value(serviceRecordId),
       name = Value(name);
  static Insertable<ServiceLineRecord> custom({
    Expression<String>? id,
    Expression<String>? serviceRecordId,
    Expression<String>? planItemId,
    Expression<String>? name,
    Expression<double>? lineCost,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serviceRecordId != null) 'service_record_id': serviceRecordId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (name != null) 'name': name,
      if (lineCost != null) 'line_cost': lineCost,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceLineRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? serviceRecordId,
    Value<String?>? planItemId,
    Value<String>? name,
    Value<double?>? lineCost,
    Value<int>? rowid,
  }) {
    return ServiceLineRecordsCompanion(
      id: id ?? this.id,
      serviceRecordId: serviceRecordId ?? this.serviceRecordId,
      planItemId: planItemId ?? this.planItemId,
      name: name ?? this.name,
      lineCost: lineCost ?? this.lineCost,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serviceRecordId.present) {
      map['service_record_id'] = Variable<String>(serviceRecordId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lineCost.present) {
      map['line_cost'] = Variable<double>(lineCost.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceLineRecordsCompanion(')
          ..write('id: $id, ')
          ..write('serviceRecordId: $serviceRecordId, ')
          ..write('planItemId: $planItemId, ')
          ..write('name: $name, ')
          ..write('lineCost: $lineCost, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartRecordsTable extends PartRecords
    with TableInfo<$PartRecordsTable, PartRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partNumberMeta = const VerificationMeta(
    'partNumber',
  );
  @override
  late final GeneratedColumn<String> partNumber = GeneratedColumn<String>(
    'part_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    userId,
    vehicleId,
    name,
    brand,
    partNumber,
    notes,
    createdBy,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('part_number')) {
      context.handle(
        _partNumberMeta,
        partNumber.isAcceptableOrUnknown(data['part_number']!, _partNumberMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  PartRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      partNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_number'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PartRecordsTable createAlias(String alias) {
    return $PartRecordsTable(attachedDatabase, alias);
  }
}

class PartRecord extends DataClass implements Insertable<PartRecord> {
  final String id;
  final String userId;
  final String vehicleId;
  final String name;
  final String? brand;
  final String? partNumber;
  final String? notes;
  final String? createdBy;
  final DateTime updatedAt;
  final DateTime createdAt;
  const PartRecord({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.name,
    this.brand,
    this.partNumber,
    this.notes,
    this.createdBy,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || partNumber != null) {
      map['part_number'] = Variable<String>(partNumber);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PartRecordsCompanion toCompanion(bool nullToAbsent) {
    return PartRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      vehicleId: Value(vehicleId),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      partNumber: partNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(partNumber),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PartRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      partNumber: serializer.fromJson<String?>(json['partNumber']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'partNumber': serializer.toJson<String?>(partNumber),
      'notes': serializer.toJson<String?>(notes),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PartRecord copyWith({
    String? id,
    String? userId,
    String? vehicleId,
    String? name,
    Value<String?> brand = const Value.absent(),
    Value<String?> partNumber = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => PartRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    vehicleId: vehicleId ?? this.vehicleId,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    partNumber: partNumber.present ? partNumber.value : this.partNumber,
    notes: notes.present ? notes.value : this.notes,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PartRecord copyWithCompanion(PartRecordsCompanion data) {
    return PartRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      partNumber: data.partNumber.present
          ? data.partNumber.value
          : this.partNumber,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('partNumber: $partNumber, ')
          ..write('notes: $notes, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    vehicleId,
    name,
    brand,
    partNumber,
    notes,
    createdBy,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.vehicleId == this.vehicleId &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.partNumber == this.partNumber &&
          other.notes == this.notes &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class PartRecordsCompanion extends UpdateCompanion<PartRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> vehicleId;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String?> partNumber;
  final Value<String?> notes;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PartRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.partNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartRecordsCompanion.insert({
    required String id,
    required String userId,
    required String vehicleId,
    required String name,
    this.brand = const Value.absent(),
    this.partNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       vehicleId = Value(vehicleId),
       name = Value(name),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<PartRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? vehicleId,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? partNumber,
    Expression<String>? notes,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (partNumber != null) 'part_number': partNumber,
      if (notes != null) 'notes': notes,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? vehicleId,
    Value<String>? name,
    Value<String?>? brand,
    Value<String?>? partNumber,
    Value<String?>? notes,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PartRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleId: vehicleId ?? this.vehicleId,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      partNumber: partNumber ?? this.partNumber,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (partNumber.present) {
      map['part_number'] = Variable<String>(partNumber.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('PartRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('partNumber: $partNumber, ')
          ..write('notes: $notes, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServicePartRecordsTable extends ServicePartRecords
    with TableInfo<$ServicePartRecordsTable, ServicePartRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServicePartRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serviceRecordIdMeta = const VerificationMeta(
    'serviceRecordId',
  );
  @override
  late final GeneratedColumn<String> serviceRecordId = GeneratedColumn<String>(
    'service_record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  @override
  late final GeneratedColumn<String> partId = GeneratedColumn<String>(
    'part_id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, serviceRecordId, partId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_record_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServicePartRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('service_record_id')) {
      context.handle(
        _serviceRecordIdMeta,
        serviceRecordId.isAcceptableOrUnknown(
          data['service_record_id']!,
          _serviceRecordIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serviceRecordIdMeta);
    }
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServicePartRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServicePartRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      serviceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}service_record_id'],
      )!,
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ServicePartRecordsTable createAlias(String alias) {
    return $ServicePartRecordsTable(attachedDatabase, alias);
  }
}

class ServicePartRecord extends DataClass
    implements Insertable<ServicePartRecord> {
  final String id;
  final String serviceRecordId;
  final String partId;
  final String name;
  const ServicePartRecord({
    required this.id,
    required this.serviceRecordId,
    required this.partId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['service_record_id'] = Variable<String>(serviceRecordId);
    map['part_id'] = Variable<String>(partId);
    map['name'] = Variable<String>(name);
    return map;
  }

  ServicePartRecordsCompanion toCompanion(bool nullToAbsent) {
    return ServicePartRecordsCompanion(
      id: Value(id),
      serviceRecordId: Value(serviceRecordId),
      partId: Value(partId),
      name: Value(name),
    );
  }

  factory ServicePartRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServicePartRecord(
      id: serializer.fromJson<String>(json['id']),
      serviceRecordId: serializer.fromJson<String>(json['serviceRecordId']),
      partId: serializer.fromJson<String>(json['partId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'serviceRecordId': serializer.toJson<String>(serviceRecordId),
      'partId': serializer.toJson<String>(partId),
      'name': serializer.toJson<String>(name),
    };
  }

  ServicePartRecord copyWith({
    String? id,
    String? serviceRecordId,
    String? partId,
    String? name,
  }) => ServicePartRecord(
    id: id ?? this.id,
    serviceRecordId: serviceRecordId ?? this.serviceRecordId,
    partId: partId ?? this.partId,
    name: name ?? this.name,
  );
  ServicePartRecord copyWithCompanion(ServicePartRecordsCompanion data) {
    return ServicePartRecord(
      id: data.id.present ? data.id.value : this.id,
      serviceRecordId: data.serviceRecordId.present
          ? data.serviceRecordId.value
          : this.serviceRecordId,
      partId: data.partId.present ? data.partId.value : this.partId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServicePartRecord(')
          ..write('id: $id, ')
          ..write('serviceRecordId: $serviceRecordId, ')
          ..write('partId: $partId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, serviceRecordId, partId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServicePartRecord &&
          other.id == this.id &&
          other.serviceRecordId == this.serviceRecordId &&
          other.partId == this.partId &&
          other.name == this.name);
}

class ServicePartRecordsCompanion extends UpdateCompanion<ServicePartRecord> {
  final Value<String> id;
  final Value<String> serviceRecordId;
  final Value<String> partId;
  final Value<String> name;
  final Value<int> rowid;
  const ServicePartRecordsCompanion({
    this.id = const Value.absent(),
    this.serviceRecordId = const Value.absent(),
    this.partId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServicePartRecordsCompanion.insert({
    required String id,
    required String serviceRecordId,
    required String partId,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       serviceRecordId = Value(serviceRecordId),
       partId = Value(partId),
       name = Value(name);
  static Insertable<ServicePartRecord> custom({
    Expression<String>? id,
    Expression<String>? serviceRecordId,
    Expression<String>? partId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serviceRecordId != null) 'service_record_id': serviceRecordId,
      if (partId != null) 'part_id': partId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServicePartRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? serviceRecordId,
    Value<String>? partId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ServicePartRecordsCompanion(
      id: id ?? this.id,
      serviceRecordId: serviceRecordId ?? this.serviceRecordId,
      partId: partId ?? this.partId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (serviceRecordId.present) {
      map['service_record_id'] = Variable<String>(serviceRecordId.value);
    }
    if (partId.present) {
      map['part_id'] = Variable<String>(partId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServicePartRecordsCompanion(')
          ..write('id: $id, ')
          ..write('serviceRecordId: $serviceRecordId, ')
          ..write('partId: $partId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FuelTypeRecordsTable extends FuelTypeRecords
    with TableInfo<$FuelTypeRecordsTable, FuelTypeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelTypeRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    userId,
    name,
    kind,
    unit,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelTypeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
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
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  FuelTypeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelTypeRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FuelTypeRecordsTable createAlias(String alias) {
    return $FuelTypeRecordsTable(attachedDatabase, alias);
  }
}

class FuelTypeRecord extends DataClass implements Insertable<FuelTypeRecord> {
  final String id;
  final String userId;
  final String name;
  final String kind;
  final String unit;
  final DateTime updatedAt;
  final DateTime createdAt;
  const FuelTypeRecord({
    required this.id,
    required this.userId,
    required this.name,
    required this.kind,
    required this.unit,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['unit'] = Variable<String>(unit);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FuelTypeRecordsCompanion toCompanion(bool nullToAbsent) {
    return FuelTypeRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      kind: Value(kind),
      unit: Value(unit),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory FuelTypeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelTypeRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      unit: serializer.fromJson<String>(json['unit']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'unit': serializer.toJson<String>(unit),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FuelTypeRecord copyWith({
    String? id,
    String? userId,
    String? name,
    String? kind,
    String? unit,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => FuelTypeRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    unit: unit ?? this.unit,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  FuelTypeRecord copyWithCompanion(FuelTypeRecordsCompanion data) {
    return FuelTypeRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      unit: data.unit.present ? data.unit.value : this.unit,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelTypeRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, name, kind, unit, updatedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelTypeRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.unit == this.unit &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class FuelTypeRecordsCompanion extends UpdateCompanion<FuelTypeRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> unit;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FuelTypeRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.unit = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuelTypeRecordsCompanion.insert({
    required String id,
    required String userId,
    required String name,
    required String kind,
    required String unit,
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       kind = Value(kind),
       unit = Value(unit),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<FuelTypeRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? unit,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (unit != null) 'unit': unit,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuelTypeRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? unit,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FuelTypeRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      unit: unit ?? this.unit,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('FuelTypeRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FuelLogRecordsTable extends FuelLogRecords
    with TableInfo<$FuelLogRecordsTable, FuelLogRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FuelLogRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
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
  static const VerificationMeta _batteryLevelMeta = const VerificationMeta(
    'batteryLevel',
  );
  @override
  late final GeneratedColumn<int> batteryLevel = GeneratedColumn<int>(
    'battery_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batteryLevelBeforeMeta =
      const VerificationMeta('batteryLevelBefore');
  @override
  late final GeneratedColumn<int> batteryLevelBefore = GeneratedColumn<int>(
    'battery_level_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fillStatusMeta = const VerificationMeta(
    'fillStatus',
  );
  @override
  late final GeneratedColumn<String> fillStatus = GeneratedColumn<String>(
    'fill_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _fuelTypeIdMeta = const VerificationMeta(
    'fuelTypeId',
  );
  @override
  late final GeneratedColumn<String> fuelTypeId = GeneratedColumn<String>(
    'fuel_type_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fuelTypeNameMeta = const VerificationMeta(
    'fuelTypeName',
  );
  @override
  late final GeneratedColumn<String> fuelTypeName = GeneratedColumn<String>(
    'fuel_type_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedOnMeta = const VerificationMeta(
    'loggedOn',
  );
  @override
  late final GeneratedColumn<DateTime> loggedOn = GeneratedColumn<DateTime>(
    'logged_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odometerMeta = const VerificationMeta(
    'odometer',
  );
  @override
  late final GeneratedColumn<double> odometer = GeneratedColumn<double>(
    'odometer',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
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
    currency,
    id,
    userId,
    vehicleId,
    kind,
    batteryLevel,
    batteryLevelBefore,
    fillStatus,
    fuelTypeId,
    fuelTypeName,
    unit,
    loggedOn,
    amount,
    cost,
    odometer,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fuel_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FuelLogRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('battery_level')) {
      context.handle(
        _batteryLevelMeta,
        batteryLevel.isAcceptableOrUnknown(
          data['battery_level']!,
          _batteryLevelMeta,
        ),
      );
    }
    if (data.containsKey('battery_level_before')) {
      context.handle(
        _batteryLevelBeforeMeta,
        batteryLevelBefore.isAcceptableOrUnknown(
          data['battery_level_before']!,
          _batteryLevelBeforeMeta,
        ),
      );
    }
    if (data.containsKey('fill_status')) {
      context.handle(
        _fillStatusMeta,
        fillStatus.isAcceptableOrUnknown(data['fill_status']!, _fillStatusMeta),
      );
    }
    if (data.containsKey('fuel_type_id')) {
      context.handle(
        _fuelTypeIdMeta,
        fuelTypeId.isAcceptableOrUnknown(
          data['fuel_type_id']!,
          _fuelTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fuelTypeIdMeta);
    }
    if (data.containsKey('fuel_type_name')) {
      context.handle(
        _fuelTypeNameMeta,
        fuelTypeName.isAcceptableOrUnknown(
          data['fuel_type_name']!,
          _fuelTypeNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fuelTypeNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('logged_on')) {
      context.handle(
        _loggedOnMeta,
        loggedOn.isAcceptableOrUnknown(data['logged_on']!, _loggedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedOnMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    } else if (isInserting) {
      context.missing(_costMeta);
    }
    if (data.containsKey('odometer')) {
      context.handle(
        _odometerMeta,
        odometer.isAcceptableOrUnknown(data['odometer']!, _odometerMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  FuelLogRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FuelLogRecord(
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      batteryLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery_level'],
      ),
      batteryLevelBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery_level_before'],
      ),
      fillStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fill_status'],
      )!,
      fuelTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_type_id'],
      )!,
      fuelTypeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_type_name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      loggedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_on'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      )!,
      odometer: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}odometer'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FuelLogRecordsTable createAlias(String alias) {
    return $FuelLogRecordsTable(attachedDatabase, alias);
  }
}

class FuelLogRecord extends DataClass implements Insertable<FuelLogRecord> {
  final String currency;
  final String id;
  final String userId;
  final String vehicleId;
  final String kind;
  final int? batteryLevel;
  final int? batteryLevelBefore;
  final String fillStatus;
  final String fuelTypeId;
  final String fuelTypeName;
  final String unit;
  final DateTime loggedOn;
  final double amount;
  final double cost;
  final double? odometer;
  final DateTime updatedAt;
  final DateTime createdAt;
  const FuelLogRecord({
    required this.currency,
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.kind,
    this.batteryLevel,
    this.batteryLevelBefore,
    required this.fillStatus,
    required this.fuelTypeId,
    required this.fuelTypeName,
    required this.unit,
    required this.loggedOn,
    required this.amount,
    required this.cost,
    this.odometer,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['currency'] = Variable<String>(currency);
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || batteryLevel != null) {
      map['battery_level'] = Variable<int>(batteryLevel);
    }
    if (!nullToAbsent || batteryLevelBefore != null) {
      map['battery_level_before'] = Variable<int>(batteryLevelBefore);
    }
    map['fill_status'] = Variable<String>(fillStatus);
    map['fuel_type_id'] = Variable<String>(fuelTypeId);
    map['fuel_type_name'] = Variable<String>(fuelTypeName);
    map['unit'] = Variable<String>(unit);
    map['logged_on'] = Variable<DateTime>(loggedOn);
    map['amount'] = Variable<double>(amount);
    map['cost'] = Variable<double>(cost);
    if (!nullToAbsent || odometer != null) {
      map['odometer'] = Variable<double>(odometer);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FuelLogRecordsCompanion toCompanion(bool nullToAbsent) {
    return FuelLogRecordsCompanion(
      currency: Value(currency),
      id: Value(id),
      userId: Value(userId),
      vehicleId: Value(vehicleId),
      kind: Value(kind),
      batteryLevel: batteryLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryLevel),
      batteryLevelBefore: batteryLevelBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryLevelBefore),
      fillStatus: Value(fillStatus),
      fuelTypeId: Value(fuelTypeId),
      fuelTypeName: Value(fuelTypeName),
      unit: Value(unit),
      loggedOn: Value(loggedOn),
      amount: Value(amount),
      cost: Value(cost),
      odometer: odometer == null && nullToAbsent
          ? const Value.absent()
          : Value(odometer),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory FuelLogRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FuelLogRecord(
      currency: serializer.fromJson<String>(json['currency']),
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      kind: serializer.fromJson<String>(json['kind']),
      batteryLevel: serializer.fromJson<int?>(json['batteryLevel']),
      batteryLevelBefore: serializer.fromJson<int?>(json['batteryLevelBefore']),
      fillStatus: serializer.fromJson<String>(json['fillStatus']),
      fuelTypeId: serializer.fromJson<String>(json['fuelTypeId']),
      fuelTypeName: serializer.fromJson<String>(json['fuelTypeName']),
      unit: serializer.fromJson<String>(json['unit']),
      loggedOn: serializer.fromJson<DateTime>(json['loggedOn']),
      amount: serializer.fromJson<double>(json['amount']),
      cost: serializer.fromJson<double>(json['cost']),
      odometer: serializer.fromJson<double?>(json['odometer']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'currency': serializer.toJson<String>(currency),
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'batteryLevel': serializer.toJson<int?>(batteryLevel),
      'batteryLevelBefore': serializer.toJson<int?>(batteryLevelBefore),
      'fillStatus': serializer.toJson<String>(fillStatus),
      'fuelTypeId': serializer.toJson<String>(fuelTypeId),
      'fuelTypeName': serializer.toJson<String>(fuelTypeName),
      'unit': serializer.toJson<String>(unit),
      'loggedOn': serializer.toJson<DateTime>(loggedOn),
      'amount': serializer.toJson<double>(amount),
      'cost': serializer.toJson<double>(cost),
      'odometer': serializer.toJson<double?>(odometer),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FuelLogRecord copyWith({
    String? currency,
    String? id,
    String? userId,
    String? vehicleId,
    String? kind,
    Value<int?> batteryLevel = const Value.absent(),
    Value<int?> batteryLevelBefore = const Value.absent(),
    String? fillStatus,
    String? fuelTypeId,
    String? fuelTypeName,
    String? unit,
    DateTime? loggedOn,
    double? amount,
    double? cost,
    Value<double?> odometer = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => FuelLogRecord(
    currency: currency ?? this.currency,
    id: id ?? this.id,
    userId: userId ?? this.userId,
    vehicleId: vehicleId ?? this.vehicleId,
    kind: kind ?? this.kind,
    batteryLevel: batteryLevel.present ? batteryLevel.value : this.batteryLevel,
    batteryLevelBefore: batteryLevelBefore.present
        ? batteryLevelBefore.value
        : this.batteryLevelBefore,
    fillStatus: fillStatus ?? this.fillStatus,
    fuelTypeId: fuelTypeId ?? this.fuelTypeId,
    fuelTypeName: fuelTypeName ?? this.fuelTypeName,
    unit: unit ?? this.unit,
    loggedOn: loggedOn ?? this.loggedOn,
    amount: amount ?? this.amount,
    cost: cost ?? this.cost,
    odometer: odometer.present ? odometer.value : this.odometer,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  FuelLogRecord copyWithCompanion(FuelLogRecordsCompanion data) {
    return FuelLogRecord(
      currency: data.currency.present ? data.currency.value : this.currency,
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      batteryLevel: data.batteryLevel.present
          ? data.batteryLevel.value
          : this.batteryLevel,
      batteryLevelBefore: data.batteryLevelBefore.present
          ? data.batteryLevelBefore.value
          : this.batteryLevelBefore,
      fillStatus: data.fillStatus.present
          ? data.fillStatus.value
          : this.fillStatus,
      fuelTypeId: data.fuelTypeId.present
          ? data.fuelTypeId.value
          : this.fuelTypeId,
      fuelTypeName: data.fuelTypeName.present
          ? data.fuelTypeName.value
          : this.fuelTypeName,
      unit: data.unit.present ? data.unit.value : this.unit,
      loggedOn: data.loggedOn.present ? data.loggedOn.value : this.loggedOn,
      amount: data.amount.present ? data.amount.value : this.amount,
      cost: data.cost.present ? data.cost.value : this.cost,
      odometer: data.odometer.present ? data.odometer.value : this.odometer,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FuelLogRecord(')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('batteryLevel: $batteryLevel, ')
          ..write('batteryLevelBefore: $batteryLevelBefore, ')
          ..write('fillStatus: $fillStatus, ')
          ..write('fuelTypeId: $fuelTypeId, ')
          ..write('fuelTypeName: $fuelTypeName, ')
          ..write('unit: $unit, ')
          ..write('loggedOn: $loggedOn, ')
          ..write('amount: $amount, ')
          ..write('cost: $cost, ')
          ..write('odometer: $odometer, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    currency,
    id,
    userId,
    vehicleId,
    kind,
    batteryLevel,
    batteryLevelBefore,
    fillStatus,
    fuelTypeId,
    fuelTypeName,
    unit,
    loggedOn,
    amount,
    cost,
    odometer,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FuelLogRecord &&
          other.currency == this.currency &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.batteryLevel == this.batteryLevel &&
          other.batteryLevelBefore == this.batteryLevelBefore &&
          other.fillStatus == this.fillStatus &&
          other.fuelTypeId == this.fuelTypeId &&
          other.fuelTypeName == this.fuelTypeName &&
          other.unit == this.unit &&
          other.loggedOn == this.loggedOn &&
          other.amount == this.amount &&
          other.cost == this.cost &&
          other.odometer == this.odometer &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class FuelLogRecordsCompanion extends UpdateCompanion<FuelLogRecord> {
  final Value<String> currency;
  final Value<String> id;
  final Value<String> userId;
  final Value<String> vehicleId;
  final Value<String> kind;
  final Value<int?> batteryLevel;
  final Value<int?> batteryLevelBefore;
  final Value<String> fillStatus;
  final Value<String> fuelTypeId;
  final Value<String> fuelTypeName;
  final Value<String> unit;
  final Value<DateTime> loggedOn;
  final Value<double> amount;
  final Value<double> cost;
  final Value<double?> odometer;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FuelLogRecordsCompanion({
    this.currency = const Value.absent(),
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.batteryLevel = const Value.absent(),
    this.batteryLevelBefore = const Value.absent(),
    this.fillStatus = const Value.absent(),
    this.fuelTypeId = const Value.absent(),
    this.fuelTypeName = const Value.absent(),
    this.unit = const Value.absent(),
    this.loggedOn = const Value.absent(),
    this.amount = const Value.absent(),
    this.cost = const Value.absent(),
    this.odometer = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FuelLogRecordsCompanion.insert({
    this.currency = const Value.absent(),
    required String id,
    required String userId,
    required String vehicleId,
    required String kind,
    this.batteryLevel = const Value.absent(),
    this.batteryLevelBefore = const Value.absent(),
    this.fillStatus = const Value.absent(),
    required String fuelTypeId,
    required String fuelTypeName,
    required String unit,
    required DateTime loggedOn,
    required double amount,
    required double cost,
    this.odometer = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       vehicleId = Value(vehicleId),
       kind = Value(kind),
       fuelTypeId = Value(fuelTypeId),
       fuelTypeName = Value(fuelTypeName),
       unit = Value(unit),
       loggedOn = Value(loggedOn),
       amount = Value(amount),
       cost = Value(cost),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<FuelLogRecord> custom({
    Expression<String>? currency,
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? vehicleId,
    Expression<String>? kind,
    Expression<int>? batteryLevel,
    Expression<int>? batteryLevelBefore,
    Expression<String>? fillStatus,
    Expression<String>? fuelTypeId,
    Expression<String>? fuelTypeName,
    Expression<String>? unit,
    Expression<DateTime>? loggedOn,
    Expression<double>? amount,
    Expression<double>? cost,
    Expression<double>? odometer,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (currency != null) 'currency': currency,
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (kind != null) 'kind': kind,
      if (batteryLevel != null) 'battery_level': batteryLevel,
      if (batteryLevelBefore != null)
        'battery_level_before': batteryLevelBefore,
      if (fillStatus != null) 'fill_status': fillStatus,
      if (fuelTypeId != null) 'fuel_type_id': fuelTypeId,
      if (fuelTypeName != null) 'fuel_type_name': fuelTypeName,
      if (unit != null) 'unit': unit,
      if (loggedOn != null) 'logged_on': loggedOn,
      if (amount != null) 'amount': amount,
      if (cost != null) 'cost': cost,
      if (odometer != null) 'odometer': odometer,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FuelLogRecordsCompanion copyWith({
    Value<String>? currency,
    Value<String>? id,
    Value<String>? userId,
    Value<String>? vehicleId,
    Value<String>? kind,
    Value<int?>? batteryLevel,
    Value<int?>? batteryLevelBefore,
    Value<String>? fillStatus,
    Value<String>? fuelTypeId,
    Value<String>? fuelTypeName,
    Value<String>? unit,
    Value<DateTime>? loggedOn,
    Value<double>? amount,
    Value<double>? cost,
    Value<double?>? odometer,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FuelLogRecordsCompanion(
      currency: currency ?? this.currency,
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleId: vehicleId ?? this.vehicleId,
      kind: kind ?? this.kind,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      batteryLevelBefore: batteryLevelBefore ?? this.batteryLevelBefore,
      fillStatus: fillStatus ?? this.fillStatus,
      fuelTypeId: fuelTypeId ?? this.fuelTypeId,
      fuelTypeName: fuelTypeName ?? this.fuelTypeName,
      unit: unit ?? this.unit,
      loggedOn: loggedOn ?? this.loggedOn,
      amount: amount ?? this.amount,
      cost: cost ?? this.cost,
      odometer: odometer ?? this.odometer,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (batteryLevel.present) {
      map['battery_level'] = Variable<int>(batteryLevel.value);
    }
    if (batteryLevelBefore.present) {
      map['battery_level_before'] = Variable<int>(batteryLevelBefore.value);
    }
    if (fillStatus.present) {
      map['fill_status'] = Variable<String>(fillStatus.value);
    }
    if (fuelTypeId.present) {
      map['fuel_type_id'] = Variable<String>(fuelTypeId.value);
    }
    if (fuelTypeName.present) {
      map['fuel_type_name'] = Variable<String>(fuelTypeName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (loggedOn.present) {
      map['logged_on'] = Variable<DateTime>(loggedOn.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (odometer.present) {
      map['odometer'] = Variable<double>(odometer.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('FuelLogRecordsCompanion(')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('batteryLevel: $batteryLevel, ')
          ..write('batteryLevelBefore: $batteryLevelBefore, ')
          ..write('fillStatus: $fillStatus, ')
          ..write('fuelTypeId: $fuelTypeId, ')
          ..write('fuelTypeName: $fuelTypeName, ')
          ..write('unit: $unit, ')
          ..write('loggedOn: $loggedOn, ')
          ..write('amount: $amount, ')
          ..write('cost: $cost, ')
          ..write('odometer: $odometer, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseRecordsTable extends ExpenseRecords
    with TableInfo<$ExpenseRecordsTable, ExpenseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('MMK'),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incurredOnMeta = const VerificationMeta(
    'incurredOn',
  );
  @override
  late final GeneratedColumn<DateTime> incurredOn = GeneratedColumn<DateTime>(
    'incurred_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _receiptLocalPathMeta = const VerificationMeta(
    'receiptLocalPath',
  );
  @override
  late final GeneratedColumn<String> receiptLocalPath = GeneratedColumn<String>(
    'receipt_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptMediaIdMeta = const VerificationMeta(
    'receiptMediaId',
  );
  @override
  late final GeneratedColumn<String> receiptMediaId = GeneratedColumn<String>(
    'receipt_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    currency,
    id,
    vehicleId,
    category,
    amount,
    incurredOn,
    notes,
    receiptLocalPath,
    receiptMediaId,
    createdBy,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('incurred_on')) {
      context.handle(
        _incurredOnMeta,
        incurredOn.isAcceptableOrUnknown(data['incurred_on']!, _incurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_incurredOnMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('receipt_local_path')) {
      context.handle(
        _receiptLocalPathMeta,
        receiptLocalPath.isAcceptableOrUnknown(
          data['receipt_local_path']!,
          _receiptLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('receipt_media_id')) {
      context.handle(
        _receiptMediaIdMeta,
        receiptMediaId.isAcceptableOrUnknown(
          data['receipt_media_id']!,
          _receiptMediaIdMeta,
        ),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  ExpenseRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRecord(
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      incurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}incurred_on'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      receiptLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_local_path'],
      ),
      receiptMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_media_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpenseRecordsTable createAlias(String alias) {
    return $ExpenseRecordsTable(attachedDatabase, alias);
  }
}

class ExpenseRecord extends DataClass implements Insertable<ExpenseRecord> {
  final String currency;
  final String id;
  final String vehicleId;
  final String category;
  final double amount;
  final DateTime incurredOn;
  final String? notes;
  final String? receiptLocalPath;
  final String? receiptMediaId;
  final String? createdBy;
  final DateTime updatedAt;
  final DateTime createdAt;
  const ExpenseRecord({
    required this.currency,
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.amount,
    required this.incurredOn,
    this.notes,
    this.receiptLocalPath,
    this.receiptMediaId,
    this.createdBy,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['currency'] = Variable<String>(currency);
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['incurred_on'] = Variable<DateTime>(incurredOn);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || receiptLocalPath != null) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath);
    }
    if (!nullToAbsent || receiptMediaId != null) {
      map['receipt_media_id'] = Variable<String>(receiptMediaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpenseRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExpenseRecordsCompanion(
      currency: Value(currency),
      id: Value(id),
      vehicleId: Value(vehicleId),
      category: Value(category),
      amount: Value(amount),
      incurredOn: Value(incurredOn),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      receiptLocalPath: receiptLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptLocalPath),
      receiptMediaId: receiptMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptMediaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory ExpenseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRecord(
      currency: serializer.fromJson<String>(json['currency']),
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      incurredOn: serializer.fromJson<DateTime>(json['incurredOn']),
      notes: serializer.fromJson<String?>(json['notes']),
      receiptLocalPath: serializer.fromJson<String?>(json['receiptLocalPath']),
      receiptMediaId: serializer.fromJson<String?>(json['receiptMediaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'currency': serializer.toJson<String>(currency),
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'incurredOn': serializer.toJson<DateTime>(incurredOn),
      'notes': serializer.toJson<String?>(notes),
      'receiptLocalPath': serializer.toJson<String?>(receiptLocalPath),
      'receiptMediaId': serializer.toJson<String?>(receiptMediaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ExpenseRecord copyWith({
    String? currency,
    String? id,
    String? vehicleId,
    String? category,
    double? amount,
    DateTime? incurredOn,
    Value<String?> notes = const Value.absent(),
    Value<String?> receiptLocalPath = const Value.absent(),
    Value<String?> receiptMediaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => ExpenseRecord(
    currency: currency ?? this.currency,
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    incurredOn: incurredOn ?? this.incurredOn,
    notes: notes.present ? notes.value : this.notes,
    receiptLocalPath: receiptLocalPath.present
        ? receiptLocalPath.value
        : this.receiptLocalPath,
    receiptMediaId: receiptMediaId.present
        ? receiptMediaId.value
        : this.receiptMediaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  ExpenseRecord copyWithCompanion(ExpenseRecordsCompanion data) {
    return ExpenseRecord(
      currency: data.currency.present ? data.currency.value : this.currency,
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      incurredOn: data.incurredOn.present
          ? data.incurredOn.value
          : this.incurredOn,
      notes: data.notes.present ? data.notes.value : this.notes,
      receiptLocalPath: data.receiptLocalPath.present
          ? data.receiptLocalPath.value
          : this.receiptLocalPath,
      receiptMediaId: data.receiptMediaId.present
          ? data.receiptMediaId.value
          : this.receiptMediaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRecord(')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('incurredOn: $incurredOn, ')
          ..write('notes: $notes, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptMediaId: $receiptMediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    currency,
    id,
    vehicleId,
    category,
    amount,
    incurredOn,
    notes,
    receiptLocalPath,
    receiptMediaId,
    createdBy,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRecord &&
          other.currency == this.currency &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.incurredOn == this.incurredOn &&
          other.notes == this.notes &&
          other.receiptLocalPath == this.receiptLocalPath &&
          other.receiptMediaId == this.receiptMediaId &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class ExpenseRecordsCompanion extends UpdateCompanion<ExpenseRecord> {
  final Value<String> currency;
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> category;
  final Value<double> amount;
  final Value<DateTime> incurredOn;
  final Value<String?> notes;
  final Value<String?> receiptLocalPath;
  final Value<String?> receiptMediaId;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ExpenseRecordsCompanion({
    this.currency = const Value.absent(),
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.incurredOn = const Value.absent(),
    this.notes = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptMediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpenseRecordsCompanion.insert({
    this.currency = const Value.absent(),
    required String id,
    required String vehicleId,
    required String category,
    required double amount,
    required DateTime incurredOn,
    this.notes = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptMediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       category = Value(category),
       amount = Value(amount),
       incurredOn = Value(incurredOn),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<ExpenseRecord> custom({
    Expression<String>? currency,
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<DateTime>? incurredOn,
    Expression<String>? notes,
    Expression<String>? receiptLocalPath,
    Expression<String>? receiptMediaId,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (currency != null) 'currency': currency,
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (incurredOn != null) 'incurred_on': incurredOn,
      if (notes != null) 'notes': notes,
      if (receiptLocalPath != null) 'receipt_local_path': receiptLocalPath,
      if (receiptMediaId != null) 'receipt_media_id': receiptMediaId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpenseRecordsCompanion copyWith({
    Value<String>? currency,
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? category,
    Value<double>? amount,
    Value<DateTime>? incurredOn,
    Value<String?>? notes,
    Value<String?>? receiptLocalPath,
    Value<String?>? receiptMediaId,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ExpenseRecordsCompanion(
      currency: currency ?? this.currency,
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      incurredOn: incurredOn ?? this.incurredOn,
      notes: notes ?? this.notes,
      receiptLocalPath: receiptLocalPath ?? this.receiptLocalPath,
      receiptMediaId: receiptMediaId ?? this.receiptMediaId,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (incurredOn.present) {
      map['incurred_on'] = Variable<DateTime>(incurredOn.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (receiptLocalPath.present) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath.value);
    }
    if (receiptMediaId.present) {
      map['receipt_media_id'] = Variable<String>(receiptMediaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('ExpenseRecordsCompanion(')
          ..write('currency: $currency, ')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('incurredOn: $incurredOn, ')
          ..write('notes: $notes, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptMediaId: $receiptMediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensePartRecordsTable extends ExpensePartRecords
    with TableInfo<$ExpensePartRecordsTable, ExpensePartRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensePartRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseIdMeta = const VerificationMeta(
    'expenseId',
  );
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
    'expense_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  @override
  late final GeneratedColumn<String> partId = GeneratedColumn<String>(
    'part_id',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, expenseId, partId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_parts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpensePartRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(
        _expenseIdMeta,
        expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpensePartRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpensePartRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_id'],
      )!,
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ExpensePartRecordsTable createAlias(String alias) {
    return $ExpensePartRecordsTable(attachedDatabase, alias);
  }
}

class ExpensePartRecord extends DataClass
    implements Insertable<ExpensePartRecord> {
  final String id;
  final String expenseId;
  final String partId;
  final String name;
  const ExpensePartRecord({
    required this.id,
    required this.expenseId,
    required this.partId,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expense_id'] = Variable<String>(expenseId);
    map['part_id'] = Variable<String>(partId);
    map['name'] = Variable<String>(name);
    return map;
  }

  ExpensePartRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExpensePartRecordsCompanion(
      id: Value(id),
      expenseId: Value(expenseId),
      partId: Value(partId),
      name: Value(name),
    );
  }

  factory ExpensePartRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpensePartRecord(
      id: serializer.fromJson<String>(json['id']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      partId: serializer.fromJson<String>(json['partId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expenseId': serializer.toJson<String>(expenseId),
      'partId': serializer.toJson<String>(partId),
      'name': serializer.toJson<String>(name),
    };
  }

  ExpensePartRecord copyWith({
    String? id,
    String? expenseId,
    String? partId,
    String? name,
  }) => ExpensePartRecord(
    id: id ?? this.id,
    expenseId: expenseId ?? this.expenseId,
    partId: partId ?? this.partId,
    name: name ?? this.name,
  );
  ExpensePartRecord copyWithCompanion(ExpensePartRecordsCompanion data) {
    return ExpensePartRecord(
      id: data.id.present ? data.id.value : this.id,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      partId: data.partId.present ? data.partId.value : this.partId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePartRecord(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('partId: $partId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expenseId, partId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpensePartRecord &&
          other.id == this.id &&
          other.expenseId == this.expenseId &&
          other.partId == this.partId &&
          other.name == this.name);
}

class ExpensePartRecordsCompanion extends UpdateCompanion<ExpensePartRecord> {
  final Value<String> id;
  final Value<String> expenseId;
  final Value<String> partId;
  final Value<String> name;
  final Value<int> rowid;
  const ExpensePartRecordsCompanion({
    this.id = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.partId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensePartRecordsCompanion.insert({
    required String id,
    required String expenseId,
    required String partId,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expenseId = Value(expenseId),
       partId = Value(partId),
       name = Value(name);
  static Insertable<ExpensePartRecord> custom({
    Expression<String>? id,
    Expression<String>? expenseId,
    Expression<String>? partId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expenseId != null) 'expense_id': expenseId,
      if (partId != null) 'part_id': partId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensePartRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? expenseId,
    Value<String>? partId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ExpensePartRecordsCompanion(
      id: id ?? this.id,
      expenseId: expenseId ?? this.expenseId,
      partId: partId ?? this.partId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (partId.present) {
      map['part_id'] = Variable<String>(partId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePartRecordsCompanion(')
          ..write('id: $id, ')
          ..write('expenseId: $expenseId, ')
          ..write('partId: $partId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationRecordsTable extends NotificationRecords
    with TableInfo<$NotificationRecordsTable, NotificationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planItemIdMeta = const VerificationMeta(
    'planItemId',
  );
  @override
  late final GeneratedColumn<String> planItemId = GeneratedColumn<String>(
    'plan_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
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
    defaultValue: const Constant('unread'),
  );
  static const VerificationMeta _dueReasonMeta = const VerificationMeta(
    'dueReason',
  );
  @override
  late final GeneratedColumn<String> dueReason = GeneratedColumn<String>(
    'due_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleKeyMeta = const VerificationMeta(
    'cycleKey',
  );
  @override
  late final GeneratedColumn<String> cycleKey = GeneratedColumn<String>(
    'cycle_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    vehicleId,
    planItemId,
    title,
    body,
    status,
    dueReason,
    cycleKey,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    }
    if (data.containsKey('plan_item_id')) {
      context.handle(
        _planItemIdMeta,
        planItemId.isAcceptableOrUnknown(
          data['plan_item_id']!,
          _planItemIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('due_reason')) {
      context.handle(
        _dueReasonMeta,
        dueReason.isAcceptableOrUnknown(data['due_reason']!, _dueReasonMeta),
      );
    }
    if (data.containsKey('cycle_key')) {
      context.handle(
        _cycleKeyMeta,
        cycleKey.isAcceptableOrUnknown(data['cycle_key']!, _cycleKeyMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      ),
      planItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dueReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_reason'],
      ),
      cycleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotificationRecordsTable createAlias(String alias) {
    return $NotificationRecordsTable(attachedDatabase, alias);
  }
}

class NotificationRecord extends DataClass
    implements Insertable<NotificationRecord> {
  final String id;
  final String userId;
  final String? vehicleId;
  final String? planItemId;
  final String title;
  final String body;
  final String status;
  final String? dueReason;
  final String? cycleKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  const NotificationRecord({
    required this.id,
    required this.userId,
    this.vehicleId,
    this.planItemId,
    required this.title,
    required this.body,
    required this.status,
    this.dueReason,
    this.cycleKey,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || vehicleId != null) {
      map['vehicle_id'] = Variable<String>(vehicleId);
    }
    if (!nullToAbsent || planItemId != null) {
      map['plan_item_id'] = Variable<String>(planItemId);
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || dueReason != null) {
      map['due_reason'] = Variable<String>(dueReason);
    }
    if (!nullToAbsent || cycleKey != null) {
      map['cycle_key'] = Variable<String>(cycleKey);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotificationRecordsCompanion toCompanion(bool nullToAbsent) {
    return NotificationRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      vehicleId: vehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(vehicleId),
      planItemId: planItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(planItemId),
      title: Value(title),
      body: Value(body),
      status: Value(status),
      dueReason: dueReason == null && nullToAbsent
          ? const Value.absent()
          : Value(dueReason),
      cycleKey: cycleKey == null && nullToAbsent
          ? const Value.absent()
          : Value(cycleKey),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      vehicleId: serializer.fromJson<String?>(json['vehicleId']),
      planItemId: serializer.fromJson<String?>(json['planItemId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      status: serializer.fromJson<String>(json['status']),
      dueReason: serializer.fromJson<String?>(json['dueReason']),
      cycleKey: serializer.fromJson<String?>(json['cycleKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'vehicleId': serializer.toJson<String?>(vehicleId),
      'planItemId': serializer.toJson<String?>(planItemId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'status': serializer.toJson<String>(status),
      'dueReason': serializer.toJson<String?>(dueReason),
      'cycleKey': serializer.toJson<String?>(cycleKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NotificationRecord copyWith({
    String? id,
    String? userId,
    Value<String?> vehicleId = const Value.absent(),
    Value<String?> planItemId = const Value.absent(),
    String? title,
    String? body,
    String? status,
    Value<String?> dueReason = const Value.absent(),
    Value<String?> cycleKey = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => NotificationRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    vehicleId: vehicleId.present ? vehicleId.value : this.vehicleId,
    planItemId: planItemId.present ? planItemId.value : this.planItemId,
    title: title ?? this.title,
    body: body ?? this.body,
    status: status ?? this.status,
    dueReason: dueReason.present ? dueReason.value : this.dueReason,
    cycleKey: cycleKey.present ? cycleKey.value : this.cycleKey,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NotificationRecord copyWithCompanion(NotificationRecordsCompanion data) {
    return NotificationRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      planItemId: data.planItemId.present
          ? data.planItemId.value
          : this.planItemId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      status: data.status.present ? data.status.value : this.status,
      dueReason: data.dueReason.present ? data.dueReason.value : this.dueReason,
      cycleKey: data.cycleKey.present ? data.cycleKey.value : this.cycleKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('planItemId: $planItemId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('dueReason: $dueReason, ')
          ..write('cycleKey: $cycleKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    vehicleId,
    planItemId,
    title,
    body,
    status,
    dueReason,
    cycleKey,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.vehicleId == this.vehicleId &&
          other.planItemId == this.planItemId &&
          other.title == this.title &&
          other.body == this.body &&
          other.status == this.status &&
          other.dueReason == this.dueReason &&
          other.cycleKey == this.cycleKey &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotificationRecordsCompanion extends UpdateCompanion<NotificationRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String?> vehicleId;
  final Value<String?> planItemId;
  final Value<String> title;
  final Value<String> body;
  final Value<String> status;
  final Value<String?> dueReason;
  final Value<String?> cycleKey;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotificationRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.planItemId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.status = const Value.absent(),
    this.dueReason = const Value.absent(),
    this.cycleKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationRecordsCompanion.insert({
    required String id,
    required String userId,
    this.vehicleId = const Value.absent(),
    this.planItemId = const Value.absent(),
    required String title,
    required String body,
    this.status = const Value.absent(),
    this.dueReason = const Value.absent(),
    this.cycleKey = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title),
       body = Value(body),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NotificationRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? vehicleId,
    Expression<String>? planItemId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? status,
    Expression<String>? dueReason,
    Expression<String>? cycleKey,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (planItemId != null) 'plan_item_id': planItemId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (status != null) 'status': status,
      if (dueReason != null) 'due_reason': dueReason,
      if (cycleKey != null) 'cycle_key': cycleKey,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String?>? vehicleId,
    Value<String?>? planItemId,
    Value<String>? title,
    Value<String>? body,
    Value<String>? status,
    Value<String?>? dueReason,
    Value<String?>? cycleKey,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotificationRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleId: vehicleId ?? this.vehicleId,
      planItemId: planItemId ?? this.planItemId,
      title: title ?? this.title,
      body: body ?? this.body,
      status: status ?? this.status,
      dueReason: dueReason ?? this.dueReason,
      cycleKey: cycleKey ?? this.cycleKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (planItemId.present) {
      map['plan_item_id'] = Variable<String>(planItemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dueReason.present) {
      map['due_reason'] = Variable<String>(dueReason.value);
    }
    if (cycleKey.present) {
      map['cycle_key'] = Variable<String>(cycleKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('planItemId: $planItemId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('status: $status, ')
          ..write('dueReason: $dueReason, ')
          ..write('cycleKey: $cycleKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleShareRecordsTable extends VehicleShareRecords
    with TableInfo<$VehicleShareRecordsTable, VehicleShareRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleShareRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedByMeta = const VerificationMeta(
    'grantedBy',
  );
  @override
  late final GeneratedColumn<String> grantedBy = GeneratedColumn<String>(
    'granted_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessLevelMeta = const VerificationMeta(
    'accessLevel',
  );
  @override
  late final GeneratedColumn<String> accessLevel = GeneratedColumn<String>(
    'access_level',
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
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _invitedEmailMeta = const VerificationMeta(
    'invitedEmail',
  );
  @override
  late final GeneratedColumn<String> invitedEmail = GeneratedColumn<String>(
    'invited_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shareCodeMeta = const VerificationMeta(
    'shareCode',
  );
  @override
  late final GeneratedColumn<String> shareCode = GeneratedColumn<String>(
    'share_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    userId,
    grantedBy,
    accessLevel,
    status,
    invitedEmail,
    shareCode,
    displayName,
    email,
    acceptedAt,
    createdAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleShareRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('granted_by')) {
      context.handle(
        _grantedByMeta,
        grantedBy.isAcceptableOrUnknown(data['granted_by']!, _grantedByMeta),
      );
    }
    if (data.containsKey('access_level')) {
      context.handle(
        _accessLevelMeta,
        accessLevel.isAcceptableOrUnknown(
          data['access_level']!,
          _accessLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessLevelMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('invited_email')) {
      context.handle(
        _invitedEmailMeta,
        invitedEmail.isAcceptableOrUnknown(
          data['invited_email']!,
          _invitedEmailMeta,
        ),
      );
    }
    if (data.containsKey('share_code')) {
      context.handle(
        _shareCodeMeta,
        shareCode.isAcceptableOrUnknown(data['share_code']!, _shareCodeMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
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
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleShareRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleShareRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      grantedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}granted_by'],
      ),
      accessLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_level'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      invitedEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invited_email'],
      ),
      shareCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_code'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $VehicleShareRecordsTable createAlias(String alias) {
    return $VehicleShareRecordsTable(attachedDatabase, alias);
  }
}

class VehicleShareRecord extends DataClass
    implements Insertable<VehicleShareRecord> {
  final String id;
  final String vehicleId;
  final String userId;
  final String? grantedBy;
  final String accessLevel;
  final String status;
  final String? invitedEmail;
  final String? shareCode;
  final String? displayName;
  final String? email;
  final DateTime? acceptedAt;
  final DateTime createdAt;
  final String? syncedAt;
  const VehicleShareRecord({
    required this.id,
    required this.vehicleId,
    required this.userId,
    this.grantedBy,
    required this.accessLevel,
    required this.status,
    this.invitedEmail,
    this.shareCode,
    this.displayName,
    this.email,
    this.acceptedAt,
    required this.createdAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || grantedBy != null) {
      map['granted_by'] = Variable<String>(grantedBy);
    }
    map['access_level'] = Variable<String>(accessLevel);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || invitedEmail != null) {
      map['invited_email'] = Variable<String>(invitedEmail);
    }
    if (!nullToAbsent || shareCode != null) {
      map['share_code'] = Variable<String>(shareCode);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  VehicleShareRecordsCompanion toCompanion(bool nullToAbsent) {
    return VehicleShareRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      userId: Value(userId),
      grantedBy: grantedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(grantedBy),
      accessLevel: Value(accessLevel),
      status: Value(status),
      invitedEmail: invitedEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(invitedEmail),
      shareCode: shareCode == null && nullToAbsent
          ? const Value.absent()
          : Value(shareCode),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
      createdAt: Value(createdAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory VehicleShareRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleShareRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      userId: serializer.fromJson<String>(json['userId']),
      grantedBy: serializer.fromJson<String?>(json['grantedBy']),
      accessLevel: serializer.fromJson<String>(json['accessLevel']),
      status: serializer.fromJson<String>(json['status']),
      invitedEmail: serializer.fromJson<String?>(json['invitedEmail']),
      shareCode: serializer.fromJson<String?>(json['shareCode']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      email: serializer.fromJson<String?>(json['email']),
      acceptedAt: serializer.fromJson<DateTime?>(json['acceptedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'userId': serializer.toJson<String>(userId),
      'grantedBy': serializer.toJson<String?>(grantedBy),
      'accessLevel': serializer.toJson<String>(accessLevel),
      'status': serializer.toJson<String>(status),
      'invitedEmail': serializer.toJson<String?>(invitedEmail),
      'shareCode': serializer.toJson<String?>(shareCode),
      'displayName': serializer.toJson<String?>(displayName),
      'email': serializer.toJson<String?>(email),
      'acceptedAt': serializer.toJson<DateTime?>(acceptedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  VehicleShareRecord copyWith({
    String? id,
    String? vehicleId,
    String? userId,
    Value<String?> grantedBy = const Value.absent(),
    String? accessLevel,
    String? status,
    Value<String?> invitedEmail = const Value.absent(),
    Value<String?> shareCode = const Value.absent(),
    Value<String?> displayName = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<DateTime?> acceptedAt = const Value.absent(),
    DateTime? createdAt,
    Value<String?> syncedAt = const Value.absent(),
  }) => VehicleShareRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    userId: userId ?? this.userId,
    grantedBy: grantedBy.present ? grantedBy.value : this.grantedBy,
    accessLevel: accessLevel ?? this.accessLevel,
    status: status ?? this.status,
    invitedEmail: invitedEmail.present ? invitedEmail.value : this.invitedEmail,
    shareCode: shareCode.present ? shareCode.value : this.shareCode,
    displayName: displayName.present ? displayName.value : this.displayName,
    email: email.present ? email.value : this.email,
    acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
    createdAt: createdAt ?? this.createdAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  VehicleShareRecord copyWithCompanion(VehicleShareRecordsCompanion data) {
    return VehicleShareRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      userId: data.userId.present ? data.userId.value : this.userId,
      grantedBy: data.grantedBy.present ? data.grantedBy.value : this.grantedBy,
      accessLevel: data.accessLevel.present
          ? data.accessLevel.value
          : this.accessLevel,
      status: data.status.present ? data.status.value : this.status,
      invitedEmail: data.invitedEmail.present
          ? data.invitedEmail.value
          : this.invitedEmail,
      shareCode: data.shareCode.present ? data.shareCode.value : this.shareCode,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      email: data.email.present ? data.email.value : this.email,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleShareRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('userId: $userId, ')
          ..write('grantedBy: $grantedBy, ')
          ..write('accessLevel: $accessLevel, ')
          ..write('status: $status, ')
          ..write('invitedEmail: $invitedEmail, ')
          ..write('shareCode: $shareCode, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    userId,
    grantedBy,
    accessLevel,
    status,
    invitedEmail,
    shareCode,
    displayName,
    email,
    acceptedAt,
    createdAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleShareRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.userId == this.userId &&
          other.grantedBy == this.grantedBy &&
          other.accessLevel == this.accessLevel &&
          other.status == this.status &&
          other.invitedEmail == this.invitedEmail &&
          other.shareCode == this.shareCode &&
          other.displayName == this.displayName &&
          other.email == this.email &&
          other.acceptedAt == this.acceptedAt &&
          other.createdAt == this.createdAt &&
          other.syncedAt == this.syncedAt);
}

class VehicleShareRecordsCompanion extends UpdateCompanion<VehicleShareRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> userId;
  final Value<String?> grantedBy;
  final Value<String> accessLevel;
  final Value<String> status;
  final Value<String?> invitedEmail;
  final Value<String?> shareCode;
  final Value<String?> displayName;
  final Value<String?> email;
  final Value<DateTime?> acceptedAt;
  final Value<DateTime> createdAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const VehicleShareRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.userId = const Value.absent(),
    this.grantedBy = const Value.absent(),
    this.accessLevel = const Value.absent(),
    this.status = const Value.absent(),
    this.invitedEmail = const Value.absent(),
    this.shareCode = const Value.absent(),
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleShareRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    required String userId,
    this.grantedBy = const Value.absent(),
    required String accessLevel,
    this.status = const Value.absent(),
    this.invitedEmail = const Value.absent(),
    this.shareCode = const Value.absent(),
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    required DateTime createdAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       userId = Value(userId),
       accessLevel = Value(accessLevel),
       createdAt = Value(createdAt);
  static Insertable<VehicleShareRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? userId,
    Expression<String>? grantedBy,
    Expression<String>? accessLevel,
    Expression<String>? status,
    Expression<String>? invitedEmail,
    Expression<String>? shareCode,
    Expression<String>? displayName,
    Expression<String>? email,
    Expression<DateTime>? acceptedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (userId != null) 'user_id': userId,
      if (grantedBy != null) 'granted_by': grantedBy,
      if (accessLevel != null) 'access_level': accessLevel,
      if (status != null) 'status': status,
      if (invitedEmail != null) 'invited_email': invitedEmail,
      if (shareCode != null) 'share_code': shareCode,
      if (displayName != null) 'display_name': displayName,
      if (email != null) 'email': email,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleShareRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? userId,
    Value<String?>? grantedBy,
    Value<String>? accessLevel,
    Value<String>? status,
    Value<String?>? invitedEmail,
    Value<String?>? shareCode,
    Value<String?>? displayName,
    Value<String?>? email,
    Value<DateTime?>? acceptedAt,
    Value<DateTime>? createdAt,
    Value<String?>? syncedAt,
    Value<int>? rowid,
  }) {
    return VehicleShareRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      userId: userId ?? this.userId,
      grantedBy: grantedBy ?? this.grantedBy,
      accessLevel: accessLevel ?? this.accessLevel,
      status: status ?? this.status,
      invitedEmail: invitedEmail ?? this.invitedEmail,
      shareCode: shareCode ?? this.shareCode,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      createdAt: createdAt ?? this.createdAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (grantedBy.present) {
      map['granted_by'] = Variable<String>(grantedBy.value);
    }
    if (accessLevel.present) {
      map['access_level'] = Variable<String>(accessLevel.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (invitedEmail.present) {
      map['invited_email'] = Variable<String>(invitedEmail.value);
    }
    if (shareCode.present) {
      map['share_code'] = Variable<String>(shareCode.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleShareRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('userId: $userId, ')
          ..write('grantedBy: $grantedBy, ')
          ..write('accessLevel: $accessLevel, ')
          ..write('status: $status, ')
          ..write('invitedEmail: $invitedEmail, ')
          ..write('shareCode: $shareCode, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehicleShareInvitationRecordsTable extends VehicleShareInvitationRecords
    with
        TableInfo<
          $VehicleShareInvitationRecordsTable,
          VehicleShareInvitationRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehicleShareInvitationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invitedEmailMeta = const VerificationMeta(
    'invitedEmail',
  );
  @override
  late final GeneratedColumn<String> invitedEmail = GeneratedColumn<String>(
    'invited_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invitedByMeta = const VerificationMeta(
    'invitedBy',
  );
  @override
  late final GeneratedColumn<String> invitedBy = GeneratedColumn<String>(
    'invited_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accessLevelMeta = const VerificationMeta(
    'accessLevel',
  );
  @override
  late final GeneratedColumn<String> accessLevel = GeneratedColumn<String>(
    'access_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shareCodeMeta = const VerificationMeta(
    'shareCode',
  );
  @override
  late final GeneratedColumn<String> shareCode = GeneratedColumn<String>(
    'share_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    invitedEmail,
    invitedBy,
    accessLevel,
    shareCode,
    expiresAt,
    acceptedAt,
    createdAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_share_invitations';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleShareInvitationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('invited_email')) {
      context.handle(
        _invitedEmailMeta,
        invitedEmail.isAcceptableOrUnknown(
          data['invited_email']!,
          _invitedEmailMeta,
        ),
      );
    }
    if (data.containsKey('invited_by')) {
      context.handle(
        _invitedByMeta,
        invitedBy.isAcceptableOrUnknown(data['invited_by']!, _invitedByMeta),
      );
    } else if (isInserting) {
      context.missing(_invitedByMeta);
    }
    if (data.containsKey('access_level')) {
      context.handle(
        _accessLevelMeta,
        accessLevel.isAcceptableOrUnknown(
          data['access_level']!,
          _accessLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accessLevelMeta);
    }
    if (data.containsKey('share_code')) {
      context.handle(
        _shareCodeMeta,
        shareCode.isAcceptableOrUnknown(data['share_code']!, _shareCodeMeta),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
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
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleShareInvitationRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleShareInvitationRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      invitedEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invited_email'],
      ),
      invitedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invited_by'],
      )!,
      accessLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_level'],
      )!,
      shareCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_code'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $VehicleShareInvitationRecordsTable createAlias(String alias) {
    return $VehicleShareInvitationRecordsTable(attachedDatabase, alias);
  }
}

class VehicleShareInvitationRecord extends DataClass
    implements Insertable<VehicleShareInvitationRecord> {
  final String id;
  final String vehicleId;
  final String? invitedEmail;
  final String invitedBy;
  final String accessLevel;
  final String? shareCode;
  final DateTime expiresAt;
  final DateTime? acceptedAt;
  final DateTime createdAt;
  final String? syncedAt;
  const VehicleShareInvitationRecord({
    required this.id,
    required this.vehicleId,
    this.invitedEmail,
    required this.invitedBy,
    required this.accessLevel,
    this.shareCode,
    required this.expiresAt,
    this.acceptedAt,
    required this.createdAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || invitedEmail != null) {
      map['invited_email'] = Variable<String>(invitedEmail);
    }
    map['invited_by'] = Variable<String>(invitedBy);
    map['access_level'] = Variable<String>(accessLevel);
    if (!nullToAbsent || shareCode != null) {
      map['share_code'] = Variable<String>(shareCode);
    }
    map['expires_at'] = Variable<DateTime>(expiresAt);
    if (!nullToAbsent || acceptedAt != null) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  VehicleShareInvitationRecordsCompanion toCompanion(bool nullToAbsent) {
    return VehicleShareInvitationRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      invitedEmail: invitedEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(invitedEmail),
      invitedBy: Value(invitedBy),
      accessLevel: Value(accessLevel),
      shareCode: shareCode == null && nullToAbsent
          ? const Value.absent()
          : Value(shareCode),
      expiresAt: Value(expiresAt),
      acceptedAt: acceptedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acceptedAt),
      createdAt: Value(createdAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory VehicleShareInvitationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleShareInvitationRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      invitedEmail: serializer.fromJson<String?>(json['invitedEmail']),
      invitedBy: serializer.fromJson<String>(json['invitedBy']),
      accessLevel: serializer.fromJson<String>(json['accessLevel']),
      shareCode: serializer.fromJson<String?>(json['shareCode']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      acceptedAt: serializer.fromJson<DateTime?>(json['acceptedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'invitedEmail': serializer.toJson<String?>(invitedEmail),
      'invitedBy': serializer.toJson<String>(invitedBy),
      'accessLevel': serializer.toJson<String>(accessLevel),
      'shareCode': serializer.toJson<String?>(shareCode),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'acceptedAt': serializer.toJson<DateTime?>(acceptedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  VehicleShareInvitationRecord copyWith({
    String? id,
    String? vehicleId,
    Value<String?> invitedEmail = const Value.absent(),
    String? invitedBy,
    String? accessLevel,
    Value<String?> shareCode = const Value.absent(),
    DateTime? expiresAt,
    Value<DateTime?> acceptedAt = const Value.absent(),
    DateTime? createdAt,
    Value<String?> syncedAt = const Value.absent(),
  }) => VehicleShareInvitationRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    invitedEmail: invitedEmail.present ? invitedEmail.value : this.invitedEmail,
    invitedBy: invitedBy ?? this.invitedBy,
    accessLevel: accessLevel ?? this.accessLevel,
    shareCode: shareCode.present ? shareCode.value : this.shareCode,
    expiresAt: expiresAt ?? this.expiresAt,
    acceptedAt: acceptedAt.present ? acceptedAt.value : this.acceptedAt,
    createdAt: createdAt ?? this.createdAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  VehicleShareInvitationRecord copyWithCompanion(
    VehicleShareInvitationRecordsCompanion data,
  ) {
    return VehicleShareInvitationRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      invitedEmail: data.invitedEmail.present
          ? data.invitedEmail.value
          : this.invitedEmail,
      invitedBy: data.invitedBy.present ? data.invitedBy.value : this.invitedBy,
      accessLevel: data.accessLevel.present
          ? data.accessLevel.value
          : this.accessLevel,
      shareCode: data.shareCode.present ? data.shareCode.value : this.shareCode,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleShareInvitationRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('invitedEmail: $invitedEmail, ')
          ..write('invitedBy: $invitedBy, ')
          ..write('accessLevel: $accessLevel, ')
          ..write('shareCode: $shareCode, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    invitedEmail,
    invitedBy,
    accessLevel,
    shareCode,
    expiresAt,
    acceptedAt,
    createdAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleShareInvitationRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.invitedEmail == this.invitedEmail &&
          other.invitedBy == this.invitedBy &&
          other.accessLevel == this.accessLevel &&
          other.shareCode == this.shareCode &&
          other.expiresAt == this.expiresAt &&
          other.acceptedAt == this.acceptedAt &&
          other.createdAt == this.createdAt &&
          other.syncedAt == this.syncedAt);
}

class VehicleShareInvitationRecordsCompanion
    extends UpdateCompanion<VehicleShareInvitationRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String?> invitedEmail;
  final Value<String> invitedBy;
  final Value<String> accessLevel;
  final Value<String?> shareCode;
  final Value<DateTime> expiresAt;
  final Value<DateTime?> acceptedAt;
  final Value<DateTime> createdAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const VehicleShareInvitationRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.invitedEmail = const Value.absent(),
    this.invitedBy = const Value.absent(),
    this.accessLevel = const Value.absent(),
    this.shareCode = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehicleShareInvitationRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    this.invitedEmail = const Value.absent(),
    required String invitedBy,
    required String accessLevel,
    this.shareCode = const Value.absent(),
    required DateTime expiresAt,
    this.acceptedAt = const Value.absent(),
    required DateTime createdAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       invitedBy = Value(invitedBy),
       accessLevel = Value(accessLevel),
       expiresAt = Value(expiresAt),
       createdAt = Value(createdAt);
  static Insertable<VehicleShareInvitationRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? invitedEmail,
    Expression<String>? invitedBy,
    Expression<String>? accessLevel,
    Expression<String>? shareCode,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? acceptedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (invitedEmail != null) 'invited_email': invitedEmail,
      if (invitedBy != null) 'invited_by': invitedBy,
      if (accessLevel != null) 'access_level': accessLevel,
      if (shareCode != null) 'share_code': shareCode,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehicleShareInvitationRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String?>? invitedEmail,
    Value<String>? invitedBy,
    Value<String>? accessLevel,
    Value<String?>? shareCode,
    Value<DateTime>? expiresAt,
    Value<DateTime?>? acceptedAt,
    Value<DateTime>? createdAt,
    Value<String?>? syncedAt,
    Value<int>? rowid,
  }) {
    return VehicleShareInvitationRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      invitedEmail: invitedEmail ?? this.invitedEmail,
      invitedBy: invitedBy ?? this.invitedBy,
      accessLevel: accessLevel ?? this.accessLevel,
      shareCode: shareCode ?? this.shareCode,
      expiresAt: expiresAt ?? this.expiresAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      createdAt: createdAt ?? this.createdAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (invitedEmail.present) {
      map['invited_email'] = Variable<String>(invitedEmail.value);
    }
    if (invitedBy.present) {
      map['invited_by'] = Variable<String>(invitedBy.value);
    }
    if (accessLevel.present) {
      map['access_level'] = Variable<String>(accessLevel.value);
    }
    if (shareCode.present) {
      map['share_code'] = Variable<String>(shareCode.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehicleShareInvitationRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('invitedEmail: $invitedEmail, ')
          ..write('invitedBy: $invitedBy, ')
          ..write('accessLevel: $accessLevel, ')
          ..write('shareCode: $shareCode, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrivingLicenseRecordsTable extends DrivingLicenseRecords
    with TableInfo<$DrivingLicenseRecordsTable, DrivingLicenseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrivingLicenseRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseNumberMeta = const VerificationMeta(
    'licenseNumber',
  );
  @override
  late final GeneratedColumn<String> licenseNumber = GeneratedColumn<String>(
    'license_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    licenseNumber,
    expiryDate,
    createdAt,
    updatedAt,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'driving_licenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrivingLicenseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('license_number')) {
      context.handle(
        _licenseNumberMeta,
        licenseNumber.isAcceptableOrUnknown(
          data['license_number']!,
          _licenseNumberMeta,
        ),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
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
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DrivingLicenseRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrivingLicenseRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      licenseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_number'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $DrivingLicenseRecordsTable createAlias(String alias) {
    return $DrivingLicenseRecordsTable(attachedDatabase, alias);
  }
}

class DrivingLicenseRecord extends DataClass
    implements Insertable<DrivingLicenseRecord> {
  final String id;
  final String userId;
  final String? licenseNumber;
  final DateTime expiryDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? syncedAt;
  const DrivingLicenseRecord({
    required this.id,
    required this.userId,
    this.licenseNumber,
    required this.expiryDate,
    required this.createdAt,
    required this.updatedAt,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || licenseNumber != null) {
      map['license_number'] = Variable<String>(licenseNumber);
    }
    map['expiry_date'] = Variable<DateTime>(expiryDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  DrivingLicenseRecordsCompanion toCompanion(bool nullToAbsent) {
    return DrivingLicenseRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      licenseNumber: licenseNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(licenseNumber),
      expiryDate: Value(expiryDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory DrivingLicenseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrivingLicenseRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      licenseNumber: serializer.fromJson<String?>(json['licenseNumber']),
      expiryDate: serializer.fromJson<DateTime>(json['expiryDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'licenseNumber': serializer.toJson<String?>(licenseNumber),
      'expiryDate': serializer.toJson<DateTime>(expiryDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  DrivingLicenseRecord copyWith({
    String? id,
    String? userId,
    Value<String?> licenseNumber = const Value.absent(),
    DateTime? expiryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> syncedAt = const Value.absent(),
  }) => DrivingLicenseRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    licenseNumber: licenseNumber.present
        ? licenseNumber.value
        : this.licenseNumber,
    expiryDate: expiryDate ?? this.expiryDate,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  DrivingLicenseRecord copyWithCompanion(DrivingLicenseRecordsCompanion data) {
    return DrivingLicenseRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      licenseNumber: data.licenseNumber.present
          ? data.licenseNumber.value
          : this.licenseNumber,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrivingLicenseRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('licenseNumber: $licenseNumber, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    licenseNumber,
    expiryDate,
    createdAt,
    updatedAt,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrivingLicenseRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.licenseNumber == this.licenseNumber &&
          other.expiryDate == this.expiryDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class DrivingLicenseRecordsCompanion
    extends UpdateCompanion<DrivingLicenseRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String?> licenseNumber;
  final Value<DateTime> expiryDate;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const DrivingLicenseRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.licenseNumber = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrivingLicenseRecordsCompanion.insert({
    required String id,
    required String userId,
    this.licenseNumber = const Value.absent(),
    required DateTime expiryDate,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       expiryDate = Value(expiryDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DrivingLicenseRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? licenseNumber,
    Expression<DateTime>? expiryDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (licenseNumber != null) 'license_number': licenseNumber,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrivingLicenseRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String?>? licenseNumber,
    Value<DateTime>? expiryDate,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? syncedAt,
    Value<int>? rowid,
  }) {
    return DrivingLicenseRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (licenseNumber.present) {
      map['license_number'] = Variable<String>(licenseNumber.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrivingLicenseRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('licenseNumber: $licenseNumber, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentRecordsTable extends DocumentRecords
    with TableInfo<$DocumentRecordsTable, DocumentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _linksJsonMeta = const VerificationMeta(
    'linksJson',
  );
  @override
  late final GeneratedColumn<String> linksJson = GeneratedColumn<String>(
    'links_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _expiresOnMeta = const VerificationMeta(
    'expiresOn',
  );
  @override
  late final GeneratedColumn<DateTime> expiresOn = GeneratedColumn<DateTime>(
    'expires_on',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localFilePathMeta = const VerificationMeta(
    'localFilePath',
  );
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
    'local_file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    vehicleId,
    name,
    category,
    notes,
    linksJson,
    expiresOn,
    localFilePath,
    mediaId,
    createdBy,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('links_json')) {
      context.handle(
        _linksJsonMeta,
        linksJson.isAcceptableOrUnknown(data['links_json']!, _linksJsonMeta),
      );
    }
    if (data.containsKey('expires_on')) {
      context.handle(
        _expiresOnMeta,
        expiresOn.isAcceptableOrUnknown(data['expires_on']!, _expiresOnMeta),
      );
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
        _localFilePathMeta,
        localFilePath.isAcceptableOrUnknown(
          data['local_file_path']!,
          _localFilePathMeta,
        ),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  DocumentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      linksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}links_json'],
      )!,
      expiresOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_on'],
      ),
      localFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_file_path'],
      ),
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DocumentRecordsTable createAlias(String alias) {
    return $DocumentRecordsTable(attachedDatabase, alias);
  }
}

class DocumentRecord extends DataClass implements Insertable<DocumentRecord> {
  final String id;
  final String vehicleId;
  final String name;
  final String category;
  final String? notes;
  final String linksJson;
  final DateTime? expiresOn;
  final String? localFilePath;
  final String? mediaId;
  final String? createdBy;
  final DateTime updatedAt;
  final DateTime createdAt;
  const DocumentRecord({
    required this.id,
    required this.vehicleId,
    required this.name,
    required this.category,
    this.notes,
    required this.linksJson,
    this.expiresOn,
    this.localFilePath,
    this.mediaId,
    this.createdBy,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['links_json'] = Variable<String>(linksJson);
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<DateTime>(expiresOn);
    }
    if (!nullToAbsent || localFilePath != null) {
      map['local_file_path'] = Variable<String>(localFilePath);
    }
    if (!nullToAbsent || mediaId != null) {
      map['media_id'] = Variable<String>(mediaId);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DocumentRecordsCompanion toCompanion(bool nullToAbsent) {
    return DocumentRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      name: Value(name),
      category: Value(category),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      linksJson: Value(linksJson),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      localFilePath: localFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localFilePath),
      mediaId: mediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaId),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory DocumentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      notes: serializer.fromJson<String?>(json['notes']),
      linksJson: serializer.fromJson<String>(json['linksJson']),
      expiresOn: serializer.fromJson<DateTime?>(json['expiresOn']),
      localFilePath: serializer.fromJson<String?>(json['localFilePath']),
      mediaId: serializer.fromJson<String?>(json['mediaId']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'notes': serializer.toJson<String?>(notes),
      'linksJson': serializer.toJson<String>(linksJson),
      'expiresOn': serializer.toJson<DateTime?>(expiresOn),
      'localFilePath': serializer.toJson<String?>(localFilePath),
      'mediaId': serializer.toJson<String?>(mediaId),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DocumentRecord copyWith({
    String? id,
    String? vehicleId,
    String? name,
    String? category,
    Value<String?> notes = const Value.absent(),
    String? linksJson,
    Value<DateTime?> expiresOn = const Value.absent(),
    Value<String?> localFilePath = const Value.absent(),
    Value<String?> mediaId = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => DocumentRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    name: name ?? this.name,
    category: category ?? this.category,
    notes: notes.present ? notes.value : this.notes,
    linksJson: linksJson ?? this.linksJson,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    localFilePath: localFilePath.present
        ? localFilePath.value
        : this.localFilePath,
    mediaId: mediaId.present ? mediaId.value : this.mediaId,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  DocumentRecord copyWithCompanion(DocumentRecordsCompanion data) {
    return DocumentRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      notes: data.notes.present ? data.notes.value : this.notes,
      linksJson: data.linksJson.present ? data.linksJson.value : this.linksJson,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('notes: $notes, ')
          ..write('linksJson: $linksJson, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mediaId: $mediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    name,
    category,
    notes,
    linksJson,
    expiresOn,
    localFilePath,
    mediaId,
    createdBy,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.name == this.name &&
          other.category == this.category &&
          other.notes == this.notes &&
          other.linksJson == this.linksJson &&
          other.expiresOn == this.expiresOn &&
          other.localFilePath == this.localFilePath &&
          other.mediaId == this.mediaId &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class DocumentRecordsCompanion extends UpdateCompanion<DocumentRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> name;
  final Value<String> category;
  final Value<String?> notes;
  final Value<String> linksJson;
  final Value<DateTime?> expiresOn;
  final Value<String?> localFilePath;
  final Value<String?> mediaId;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DocumentRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.notes = const Value.absent(),
    this.linksJson = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    required String name,
    required String category,
    this.notes = const Value.absent(),
    this.linksJson = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.createdBy = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       name = Value(name),
       category = Value(category),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<DocumentRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? notes,
    Expression<String>? linksJson,
    Expression<DateTime>? expiresOn,
    Expression<String>? localFilePath,
    Expression<String>? mediaId,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (notes != null) 'notes': notes,
      if (linksJson != null) 'links_json': linksJson,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (mediaId != null) 'media_id': mediaId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? name,
    Value<String>? category,
    Value<String?>? notes,
    Value<String>? linksJson,
    Value<DateTime?>? expiresOn,
    Value<String?>? localFilePath,
    Value<String?>? mediaId,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DocumentRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      name: name ?? this.name,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      linksJson: linksJson ?? this.linksJson,
      expiresOn: expiresOn ?? this.expiresOn,
      localFilePath: localFilePath ?? this.localFilePath,
      mediaId: mediaId ?? this.mediaId,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (linksJson.present) {
      map['links_json'] = Variable<String>(linksJson.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<DateTime>(expiresOn.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('DocumentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('notes: $notes, ')
          ..write('linksJson: $linksJson, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mediaId: $mediaId, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceCatalogRecordsTable extends MaintenanceCatalogRecords
    with TableInfo<$MaintenanceCatalogRecordsTable, MaintenanceCatalogRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceCatalogRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogKeyMeta = const VerificationMeta(
    'catalogKey',
  );
  @override
  late final GeneratedColumn<String> catalogKey = GeneratedColumn<String>(
    'catalog_key',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalDistanceMeta = const VerificationMeta(
    'intervalDistance',
  );
  @override
  late final GeneratedColumn<double> intervalDistance = GeneratedColumn<double>(
    'interval_distance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fuelTypesMeta = const VerificationMeta(
    'fuelTypes',
  );
  @override
  late final GeneratedColumn<String> fuelTypes = GeneratedColumn<String>(
    'fuel_types',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    defaultValue: const Constant(true),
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
    catalogKey,
    name,
    intervalDays,
    intervalDistance,
    fuelTypes,
    sortOrder,
    enabled,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_catalog';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceCatalogRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('catalog_key')) {
      context.handle(
        _catalogKeyMeta,
        catalogKey.isAcceptableOrUnknown(data['catalog_key']!, _catalogKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_catalogKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('interval_distance')) {
      context.handle(
        _intervalDistanceMeta,
        intervalDistance.isAcceptableOrUnknown(
          data['interval_distance']!,
          _intervalDistanceMeta,
        ),
      );
    }
    if (data.containsKey('fuel_types')) {
      context.handle(
        _fuelTypesMeta,
        fuelTypes.isAcceptableOrUnknown(data['fuel_types']!, _fuelTypesMeta),
      );
    } else if (isInserting) {
      context.missing(_fuelTypesMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  MaintenanceCatalogRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceCatalogRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      catalogKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      ),
      intervalDistance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}interval_distance'],
      ),
      fuelTypes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel_types'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MaintenanceCatalogRecordsTable createAlias(String alias) {
    return $MaintenanceCatalogRecordsTable(attachedDatabase, alias);
  }
}

class MaintenanceCatalogRecord extends DataClass
    implements Insertable<MaintenanceCatalogRecord> {
  final String id;
  final String catalogKey;
  final String name;
  final int? intervalDays;
  final double? intervalDistance;
  final String fuelTypes;
  final int sortOrder;
  final bool enabled;
  final DateTime updatedAt;
  final DateTime createdAt;
  const MaintenanceCatalogRecord({
    required this.id,
    required this.catalogKey,
    required this.name,
    this.intervalDays,
    this.intervalDistance,
    required this.fuelTypes,
    required this.sortOrder,
    required this.enabled,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['catalog_key'] = Variable<String>(catalogKey);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || intervalDays != null) {
      map['interval_days'] = Variable<int>(intervalDays);
    }
    if (!nullToAbsent || intervalDistance != null) {
      map['interval_distance'] = Variable<double>(intervalDistance);
    }
    map['fuel_types'] = Variable<String>(fuelTypes);
    map['sort_order'] = Variable<int>(sortOrder);
    map['enabled'] = Variable<bool>(enabled);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MaintenanceCatalogRecordsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceCatalogRecordsCompanion(
      id: Value(id),
      catalogKey: Value(catalogKey),
      name: Value(name),
      intervalDays: intervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDays),
      intervalDistance: intervalDistance == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalDistance),
      fuelTypes: Value(fuelTypes),
      sortOrder: Value(sortOrder),
      enabled: Value(enabled),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory MaintenanceCatalogRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceCatalogRecord(
      id: serializer.fromJson<String>(json['id']),
      catalogKey: serializer.fromJson<String>(json['catalogKey']),
      name: serializer.fromJson<String>(json['name']),
      intervalDays: serializer.fromJson<int?>(json['intervalDays']),
      intervalDistance: serializer.fromJson<double?>(json['intervalDistance']),
      fuelTypes: serializer.fromJson<String>(json['fuelTypes']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'catalogKey': serializer.toJson<String>(catalogKey),
      'name': serializer.toJson<String>(name),
      'intervalDays': serializer.toJson<int?>(intervalDays),
      'intervalDistance': serializer.toJson<double?>(intervalDistance),
      'fuelTypes': serializer.toJson<String>(fuelTypes),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'enabled': serializer.toJson<bool>(enabled),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MaintenanceCatalogRecord copyWith({
    String? id,
    String? catalogKey,
    String? name,
    Value<int?> intervalDays = const Value.absent(),
    Value<double?> intervalDistance = const Value.absent(),
    String? fuelTypes,
    int? sortOrder,
    bool? enabled,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => MaintenanceCatalogRecord(
    id: id ?? this.id,
    catalogKey: catalogKey ?? this.catalogKey,
    name: name ?? this.name,
    intervalDays: intervalDays.present ? intervalDays.value : this.intervalDays,
    intervalDistance: intervalDistance.present
        ? intervalDistance.value
        : this.intervalDistance,
    fuelTypes: fuelTypes ?? this.fuelTypes,
    sortOrder: sortOrder ?? this.sortOrder,
    enabled: enabled ?? this.enabled,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  MaintenanceCatalogRecord copyWithCompanion(
    MaintenanceCatalogRecordsCompanion data,
  ) {
    return MaintenanceCatalogRecord(
      id: data.id.present ? data.id.value : this.id,
      catalogKey: data.catalogKey.present
          ? data.catalogKey.value
          : this.catalogKey,
      name: data.name.present ? data.name.value : this.name,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      intervalDistance: data.intervalDistance.present
          ? data.intervalDistance.value
          : this.intervalDistance,
      fuelTypes: data.fuelTypes.present ? data.fuelTypes.value : this.fuelTypes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceCatalogRecord(')
          ..write('id: $id, ')
          ..write('catalogKey: $catalogKey, ')
          ..write('name: $name, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalDistance: $intervalDistance, ')
          ..write('fuelTypes: $fuelTypes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    catalogKey,
    name,
    intervalDays,
    intervalDistance,
    fuelTypes,
    sortOrder,
    enabled,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceCatalogRecord &&
          other.id == this.id &&
          other.catalogKey == this.catalogKey &&
          other.name == this.name &&
          other.intervalDays == this.intervalDays &&
          other.intervalDistance == this.intervalDistance &&
          other.fuelTypes == this.fuelTypes &&
          other.sortOrder == this.sortOrder &&
          other.enabled == this.enabled &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class MaintenanceCatalogRecordsCompanion
    extends UpdateCompanion<MaintenanceCatalogRecord> {
  final Value<String> id;
  final Value<String> catalogKey;
  final Value<String> name;
  final Value<int?> intervalDays;
  final Value<double?> intervalDistance;
  final Value<String> fuelTypes;
  final Value<int> sortOrder;
  final Value<bool> enabled;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MaintenanceCatalogRecordsCompanion({
    this.id = const Value.absent(),
    this.catalogKey = const Value.absent(),
    this.name = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.intervalDistance = const Value.absent(),
    this.fuelTypes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.enabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceCatalogRecordsCompanion.insert({
    required String id,
    required String catalogKey,
    required String name,
    this.intervalDays = const Value.absent(),
    this.intervalDistance = const Value.absent(),
    required String fuelTypes,
    this.sortOrder = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       catalogKey = Value(catalogKey),
       name = Value(name),
       fuelTypes = Value(fuelTypes),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<MaintenanceCatalogRecord> custom({
    Expression<String>? id,
    Expression<String>? catalogKey,
    Expression<String>? name,
    Expression<int>? intervalDays,
    Expression<double>? intervalDistance,
    Expression<String>? fuelTypes,
    Expression<int>? sortOrder,
    Expression<bool>? enabled,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catalogKey != null) 'catalog_key': catalogKey,
      if (name != null) 'name': name,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (intervalDistance != null) 'interval_distance': intervalDistance,
      if (fuelTypes != null) 'fuel_types': fuelTypes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (enabled != null) 'enabled': enabled,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceCatalogRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? catalogKey,
    Value<String>? name,
    Value<int?>? intervalDays,
    Value<double?>? intervalDistance,
    Value<String>? fuelTypes,
    Value<int>? sortOrder,
    Value<bool>? enabled,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MaintenanceCatalogRecordsCompanion(
      id: id ?? this.id,
      catalogKey: catalogKey ?? this.catalogKey,
      name: name ?? this.name,
      intervalDays: intervalDays ?? this.intervalDays,
      intervalDistance: intervalDistance ?? this.intervalDistance,
      fuelTypes: fuelTypes ?? this.fuelTypes,
      sortOrder: sortOrder ?? this.sortOrder,
      enabled: enabled ?? this.enabled,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (catalogKey.present) {
      map['catalog_key'] = Variable<String>(catalogKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (intervalDistance.present) {
      map['interval_distance'] = Variable<double>(intervalDistance.value);
    }
    if (fuelTypes.present) {
      map['fuel_types'] = Variable<String>(fuelTypes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('MaintenanceCatalogRecordsCompanion(')
          ..write('id: $id, ')
          ..write('catalogKey: $catalogKey, ')
          ..write('name: $name, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('intervalDistance: $intervalDistance, ')
          ..write('fuelTypes: $fuelTypes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('enabled: $enabled, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteRecordsTable extends NoteRecords
    with TableInfo<$NoteRecordsTable, NoteRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    userId,
    title,
    body,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  NoteRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteRecordsTable createAlias(String alias) {
    return $NoteRecordsTable(attachedDatabase, alias);
  }
}

class NoteRecord extends DataClass implements Insertable<NoteRecord> {
  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime updatedAt;
  final DateTime createdAt;
  const NoteRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NoteRecordsCompanion toCompanion(bool nullToAbsent) {
    return NoteRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      body: Value(body),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory NoteRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NoteRecord copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => NoteRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteRecord copyWithCompanion(NoteRecordsCompanion data) {
    return NoteRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, title, body, updatedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class NoteRecordsCompanion extends UpdateCompanion<NoteRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const NoteRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteRecordsCompanion.insert({
    required String id,
    required String userId,
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<NoteRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return NoteRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('NoteRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WarrantyRecordsTable extends WarrantyRecords
    with TableInfo<$WarrantyRecordsTable, WarrantyRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WarrantyRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleDateMeta = const VerificationMeta(
    'saleDate',
  );
  @override
  late final GeneratedColumn<DateTime> saleDate = GeneratedColumn<DateTime>(
    'sale_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saleMileageKmMeta = const VerificationMeta(
    'saleMileageKm',
  );
  @override
  late final GeneratedColumn<double> saleMileageKm = GeneratedColumn<double>(
    'sale_mileage_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _termsJsonMeta = const VerificationMeta(
    'termsJson',
  );
  @override
  late final GeneratedColumn<String> termsJson = GeneratedColumn<String>(
    'terms_json',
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
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
    vehicleId,
    saleDate,
    saleMileageKm,
    status,
    termsJson,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicle_warranties';
  @override
  VerificationContext validateIntegrity(
    Insertable<WarrantyRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('sale_date')) {
      context.handle(
        _saleDateMeta,
        saleDate.isAcceptableOrUnknown(data['sale_date']!, _saleDateMeta),
      );
    }
    if (data.containsKey('sale_mileage_km')) {
      context.handle(
        _saleMileageKmMeta,
        saleMileageKm.isAcceptableOrUnknown(
          data['sale_mileage_km']!,
          _saleMileageKmMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('terms_json')) {
      context.handle(
        _termsJsonMeta,
        termsJson.isAcceptableOrUnknown(data['terms_json']!, _termsJsonMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  WarrantyRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WarrantyRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      saleDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sale_date'],
      ),
      saleMileageKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sale_mileage_km'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      termsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}terms_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WarrantyRecordsTable createAlias(String alias) {
    return $WarrantyRecordsTable(attachedDatabase, alias);
  }
}

class WarrantyRecord extends DataClass implements Insertable<WarrantyRecord> {
  final String id;
  final String vehicleId;
  final DateTime? saleDate;
  final double? saleMileageKm;
  final String status;
  final String termsJson;
  final DateTime updatedAt;
  final DateTime createdAt;
  const WarrantyRecord({
    required this.id,
    required this.vehicleId,
    this.saleDate,
    this.saleMileageKm,
    required this.status,
    required this.termsJson,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || saleDate != null) {
      map['sale_date'] = Variable<DateTime>(saleDate);
    }
    if (!nullToAbsent || saleMileageKm != null) {
      map['sale_mileage_km'] = Variable<double>(saleMileageKm);
    }
    map['status'] = Variable<String>(status);
    map['terms_json'] = Variable<String>(termsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WarrantyRecordsCompanion toCompanion(bool nullToAbsent) {
    return WarrantyRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      saleDate: saleDate == null && nullToAbsent
          ? const Value.absent()
          : Value(saleDate),
      saleMileageKm: saleMileageKm == null && nullToAbsent
          ? const Value.absent()
          : Value(saleMileageKm),
      status: Value(status),
      termsJson: Value(termsJson),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory WarrantyRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WarrantyRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      saleDate: serializer.fromJson<DateTime?>(json['saleDate']),
      saleMileageKm: serializer.fromJson<double?>(json['saleMileageKm']),
      status: serializer.fromJson<String>(json['status']),
      termsJson: serializer.fromJson<String>(json['termsJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'saleDate': serializer.toJson<DateTime?>(saleDate),
      'saleMileageKm': serializer.toJson<double?>(saleMileageKm),
      'status': serializer.toJson<String>(status),
      'termsJson': serializer.toJson<String>(termsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WarrantyRecord copyWith({
    String? id,
    String? vehicleId,
    Value<DateTime?> saleDate = const Value.absent(),
    Value<double?> saleMileageKm = const Value.absent(),
    String? status,
    String? termsJson,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => WarrantyRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    saleDate: saleDate.present ? saleDate.value : this.saleDate,
    saleMileageKm: saleMileageKm.present
        ? saleMileageKm.value
        : this.saleMileageKm,
    status: status ?? this.status,
    termsJson: termsJson ?? this.termsJson,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  WarrantyRecord copyWithCompanion(WarrantyRecordsCompanion data) {
    return WarrantyRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      saleDate: data.saleDate.present ? data.saleDate.value : this.saleDate,
      saleMileageKm: data.saleMileageKm.present
          ? data.saleMileageKm.value
          : this.saleMileageKm,
      status: data.status.present ? data.status.value : this.status,
      termsJson: data.termsJson.present ? data.termsJson.value : this.termsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WarrantyRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('saleDate: $saleDate, ')
          ..write('saleMileageKm: $saleMileageKm, ')
          ..write('status: $status, ')
          ..write('termsJson: $termsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    saleDate,
    saleMileageKm,
    status,
    termsJson,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WarrantyRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.saleDate == this.saleDate &&
          other.saleMileageKm == this.saleMileageKm &&
          other.status == this.status &&
          other.termsJson == this.termsJson &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class WarrantyRecordsCompanion extends UpdateCompanion<WarrantyRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<DateTime?> saleDate;
  final Value<double?> saleMileageKm;
  final Value<String> status;
  final Value<String> termsJson;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WarrantyRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.saleDate = const Value.absent(),
    this.saleMileageKm = const Value.absent(),
    this.status = const Value.absent(),
    this.termsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WarrantyRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    this.saleDate = const Value.absent(),
    this.saleMileageKm = const Value.absent(),
    this.status = const Value.absent(),
    this.termsJson = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<WarrantyRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<DateTime>? saleDate,
    Expression<double>? saleMileageKm,
    Expression<String>? status,
    Expression<String>? termsJson,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (saleDate != null) 'sale_date': saleDate,
      if (saleMileageKm != null) 'sale_mileage_km': saleMileageKm,
      if (status != null) 'status': status,
      if (termsJson != null) 'terms_json': termsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WarrantyRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<DateTime?>? saleDate,
    Value<double?>? saleMileageKm,
    Value<String>? status,
    Value<String>? termsJson,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WarrantyRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      saleDate: saleDate ?? this.saleDate,
      saleMileageKm: saleMileageKm ?? this.saleMileageKm,
      status: status ?? this.status,
      termsJson: termsJson ?? this.termsJson,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (saleDate.present) {
      map['sale_date'] = Variable<DateTime>(saleDate.value);
    }
    if (saleMileageKm.present) {
      map['sale_mileage_km'] = Variable<double>(saleMileageKm.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (termsJson.present) {
      map['terms_json'] = Variable<String>(termsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('WarrantyRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('saleDate: $saleDate, ')
          ..write('saleMileageKm: $saleMileageKm, ')
          ..write('status: $status, ')
          ..write('termsJson: $termsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HandoverReceiptRecordsTable extends HandoverReceiptRecords
    with TableInfo<$HandoverReceiptRecordsTable, HandoverReceiptRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HandoverReceiptRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buyerUserIdMeta = const VerificationMeta(
    'buyerUserId',
  );
  @override
  late final GeneratedColumn<String> buyerUserId = GeneratedColumn<String>(
    'buyer_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transferredVehicleIdMeta =
      const VerificationMeta('transferredVehicleId');
  @override
  late final GeneratedColumn<String> transferredVehicleId =
      GeneratedColumn<String>(
        'transferred_vehicle_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _saleDateMeta = const VerificationMeta(
    'saleDate',
  );
  @override
  late final GeneratedColumn<DateTime> saleDate = GeneratedColumn<DateTime>(
    'sale_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentMileageKmMeta = const VerificationMeta(
    'currentMileageKm',
  );
  @override
  late final GeneratedColumn<double> currentMileageKm = GeneratedColumn<double>(
    'current_mileage_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planItemIdsJsonMeta = const VerificationMeta(
    'planItemIdsJson',
  );
  @override
  late final GeneratedColumn<String> planItemIdsJson = GeneratedColumn<String>(
    'plan_item_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _warrantyInstanceIdMeta =
      const VerificationMeta('warrantyInstanceId');
  @override
  late final GeneratedColumn<String> warrantyInstanceId =
      GeneratedColumn<String>(
        'warranty_instance_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    vehicleId,
    buyerUserId,
    transferredVehicleId,
    saleDate,
    currentMileageKm,
    planItemIdsJson,
    warrantyInstanceId,
    status,
    completedAt,
    updatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'handover_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<HandoverReceiptRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('buyer_user_id')) {
      context.handle(
        _buyerUserIdMeta,
        buyerUserId.isAcceptableOrUnknown(
          data['buyer_user_id']!,
          _buyerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_buyerUserIdMeta);
    }
    if (data.containsKey('transferred_vehicle_id')) {
      context.handle(
        _transferredVehicleIdMeta,
        transferredVehicleId.isAcceptableOrUnknown(
          data['transferred_vehicle_id']!,
          _transferredVehicleIdMeta,
        ),
      );
    }
    if (data.containsKey('sale_date')) {
      context.handle(
        _saleDateMeta,
        saleDate.isAcceptableOrUnknown(data['sale_date']!, _saleDateMeta),
      );
    }
    if (data.containsKey('current_mileage_km')) {
      context.handle(
        _currentMileageKmMeta,
        currentMileageKm.isAcceptableOrUnknown(
          data['current_mileage_km']!,
          _currentMileageKmMeta,
        ),
      );
    }
    if (data.containsKey('plan_item_ids_json')) {
      context.handle(
        _planItemIdsJsonMeta,
        planItemIdsJson.isAcceptableOrUnknown(
          data['plan_item_ids_json']!,
          _planItemIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('warranty_instance_id')) {
      context.handle(
        _warrantyInstanceIdMeta,
        warrantyInstanceId.isAcceptableOrUnknown(
          data['warranty_instance_id']!,
          _warrantyInstanceIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
  HandoverReceiptRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HandoverReceiptRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      buyerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_user_id'],
      )!,
      transferredVehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transferred_vehicle_id'],
      ),
      saleDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sale_date'],
      ),
      currentMileageKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_mileage_km'],
      ),
      planItemIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_item_ids_json'],
      )!,
      warrantyInstanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warranty_instance_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HandoverReceiptRecordsTable createAlias(String alias) {
    return $HandoverReceiptRecordsTable(attachedDatabase, alias);
  }
}

class HandoverReceiptRecord extends DataClass
    implements Insertable<HandoverReceiptRecord> {
  final String id;
  final String vehicleId;
  final String buyerUserId;
  final String? transferredVehicleId;
  final DateTime? saleDate;
  final double? currentMileageKm;
  final String planItemIdsJson;
  final String? warrantyInstanceId;
  final String status;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final DateTime createdAt;
  const HandoverReceiptRecord({
    required this.id,
    required this.vehicleId,
    required this.buyerUserId,
    this.transferredVehicleId,
    this.saleDate,
    this.currentMileageKm,
    required this.planItemIdsJson,
    this.warrantyInstanceId,
    required this.status,
    this.completedAt,
    required this.updatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['buyer_user_id'] = Variable<String>(buyerUserId);
    if (!nullToAbsent || transferredVehicleId != null) {
      map['transferred_vehicle_id'] = Variable<String>(transferredVehicleId);
    }
    if (!nullToAbsent || saleDate != null) {
      map['sale_date'] = Variable<DateTime>(saleDate);
    }
    if (!nullToAbsent || currentMileageKm != null) {
      map['current_mileage_km'] = Variable<double>(currentMileageKm);
    }
    map['plan_item_ids_json'] = Variable<String>(planItemIdsJson);
    if (!nullToAbsent || warrantyInstanceId != null) {
      map['warranty_instance_id'] = Variable<String>(warrantyInstanceId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HandoverReceiptRecordsCompanion toCompanion(bool nullToAbsent) {
    return HandoverReceiptRecordsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      buyerUserId: Value(buyerUserId),
      transferredVehicleId: transferredVehicleId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferredVehicleId),
      saleDate: saleDate == null && nullToAbsent
          ? const Value.absent()
          : Value(saleDate),
      currentMileageKm: currentMileageKm == null && nullToAbsent
          ? const Value.absent()
          : Value(currentMileageKm),
      planItemIdsJson: Value(planItemIdsJson),
      warrantyInstanceId: warrantyInstanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(warrantyInstanceId),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: Value(updatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory HandoverReceiptRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HandoverReceiptRecord(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      buyerUserId: serializer.fromJson<String>(json['buyerUserId']),
      transferredVehicleId: serializer.fromJson<String?>(
        json['transferredVehicleId'],
      ),
      saleDate: serializer.fromJson<DateTime?>(json['saleDate']),
      currentMileageKm: serializer.fromJson<double?>(json['currentMileageKm']),
      planItemIdsJson: serializer.fromJson<String>(json['planItemIdsJson']),
      warrantyInstanceId: serializer.fromJson<String?>(
        json['warrantyInstanceId'],
      ),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'buyerUserId': serializer.toJson<String>(buyerUserId),
      'transferredVehicleId': serializer.toJson<String?>(transferredVehicleId),
      'saleDate': serializer.toJson<DateTime?>(saleDate),
      'currentMileageKm': serializer.toJson<double?>(currentMileageKm),
      'planItemIdsJson': serializer.toJson<String>(planItemIdsJson),
      'warrantyInstanceId': serializer.toJson<String?>(warrantyInstanceId),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HandoverReceiptRecord copyWith({
    String? id,
    String? vehicleId,
    String? buyerUserId,
    Value<String?> transferredVehicleId = const Value.absent(),
    Value<DateTime?> saleDate = const Value.absent(),
    Value<double?> currentMileageKm = const Value.absent(),
    String? planItemIdsJson,
    Value<String?> warrantyInstanceId = const Value.absent(),
    String? status,
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => HandoverReceiptRecord(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    buyerUserId: buyerUserId ?? this.buyerUserId,
    transferredVehicleId: transferredVehicleId.present
        ? transferredVehicleId.value
        : this.transferredVehicleId,
    saleDate: saleDate.present ? saleDate.value : this.saleDate,
    currentMileageKm: currentMileageKm.present
        ? currentMileageKm.value
        : this.currentMileageKm,
    planItemIdsJson: planItemIdsJson ?? this.planItemIdsJson,
    warrantyInstanceId: warrantyInstanceId.present
        ? warrantyInstanceId.value
        : this.warrantyInstanceId,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  HandoverReceiptRecord copyWithCompanion(
    HandoverReceiptRecordsCompanion data,
  ) {
    return HandoverReceiptRecord(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      buyerUserId: data.buyerUserId.present
          ? data.buyerUserId.value
          : this.buyerUserId,
      transferredVehicleId: data.transferredVehicleId.present
          ? data.transferredVehicleId.value
          : this.transferredVehicleId,
      saleDate: data.saleDate.present ? data.saleDate.value : this.saleDate,
      currentMileageKm: data.currentMileageKm.present
          ? data.currentMileageKm.value
          : this.currentMileageKm,
      planItemIdsJson: data.planItemIdsJson.present
          ? data.planItemIdsJson.value
          : this.planItemIdsJson,
      warrantyInstanceId: data.warrantyInstanceId.present
          ? data.warrantyInstanceId.value
          : this.warrantyInstanceId,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HandoverReceiptRecord(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('buyerUserId: $buyerUserId, ')
          ..write('transferredVehicleId: $transferredVehicleId, ')
          ..write('saleDate: $saleDate, ')
          ..write('currentMileageKm: $currentMileageKm, ')
          ..write('planItemIdsJson: $planItemIdsJson, ')
          ..write('warrantyInstanceId: $warrantyInstanceId, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    buyerUserId,
    transferredVehicleId,
    saleDate,
    currentMileageKm,
    planItemIdsJson,
    warrantyInstanceId,
    status,
    completedAt,
    updatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HandoverReceiptRecord &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.buyerUserId == this.buyerUserId &&
          other.transferredVehicleId == this.transferredVehicleId &&
          other.saleDate == this.saleDate &&
          other.currentMileageKm == this.currentMileageKm &&
          other.planItemIdsJson == this.planItemIdsJson &&
          other.warrantyInstanceId == this.warrantyInstanceId &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt &&
          other.createdAt == this.createdAt);
}

class HandoverReceiptRecordsCompanion
    extends UpdateCompanion<HandoverReceiptRecord> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> buyerUserId;
  final Value<String?> transferredVehicleId;
  final Value<DateTime?> saleDate;
  final Value<double?> currentMileageKm;
  final Value<String> planItemIdsJson;
  final Value<String?> warrantyInstanceId;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HandoverReceiptRecordsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.buyerUserId = const Value.absent(),
    this.transferredVehicleId = const Value.absent(),
    this.saleDate = const Value.absent(),
    this.currentMileageKm = const Value.absent(),
    this.planItemIdsJson = const Value.absent(),
    this.warrantyInstanceId = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HandoverReceiptRecordsCompanion.insert({
    required String id,
    required String vehicleId,
    required String buyerUserId,
    this.transferredVehicleId = const Value.absent(),
    this.saleDate = const Value.absent(),
    this.currentMileageKm = const Value.absent(),
    this.planItemIdsJson = const Value.absent(),
    this.warrantyInstanceId = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    required DateTime updatedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       buyerUserId = Value(buyerUserId),
       updatedAt = Value(updatedAt),
       createdAt = Value(createdAt);
  static Insertable<HandoverReceiptRecord> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? buyerUserId,
    Expression<String>? transferredVehicleId,
    Expression<DateTime>? saleDate,
    Expression<double>? currentMileageKm,
    Expression<String>? planItemIdsJson,
    Expression<String>? warrantyInstanceId,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (buyerUserId != null) 'buyer_user_id': buyerUserId,
      if (transferredVehicleId != null)
        'transferred_vehicle_id': transferredVehicleId,
      if (saleDate != null) 'sale_date': saleDate,
      if (currentMileageKm != null) 'current_mileage_km': currentMileageKm,
      if (planItemIdsJson != null) 'plan_item_ids_json': planItemIdsJson,
      if (warrantyInstanceId != null)
        'warranty_instance_id': warrantyInstanceId,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HandoverReceiptRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? buyerUserId,
    Value<String?>? transferredVehicleId,
    Value<DateTime?>? saleDate,
    Value<double?>? currentMileageKm,
    Value<String>? planItemIdsJson,
    Value<String?>? warrantyInstanceId,
    Value<String>? status,
    Value<DateTime?>? completedAt,
    Value<DateTime>? updatedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HandoverReceiptRecordsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      buyerUserId: buyerUserId ?? this.buyerUserId,
      transferredVehicleId: transferredVehicleId ?? this.transferredVehicleId,
      saleDate: saleDate ?? this.saleDate,
      currentMileageKm: currentMileageKm ?? this.currentMileageKm,
      planItemIdsJson: planItemIdsJson ?? this.planItemIdsJson,
      warrantyInstanceId: warrantyInstanceId ?? this.warrantyInstanceId,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (buyerUserId.present) {
      map['buyer_user_id'] = Variable<String>(buyerUserId.value);
    }
    if (transferredVehicleId.present) {
      map['transferred_vehicle_id'] = Variable<String>(
        transferredVehicleId.value,
      );
    }
    if (saleDate.present) {
      map['sale_date'] = Variable<DateTime>(saleDate.value);
    }
    if (currentMileageKm.present) {
      map['current_mileage_km'] = Variable<double>(currentMileageKm.value);
    }
    if (planItemIdsJson.present) {
      map['plan_item_ids_json'] = Variable<String>(planItemIdsJson.value);
    }
    if (warrantyInstanceId.present) {
      map['warranty_instance_id'] = Variable<String>(warrantyInstanceId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
    return (StringBuffer('HandoverReceiptRecordsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('buyerUserId: $buyerUserId, ')
          ..write('transferredVehicleId: $transferredVehicleId, ')
          ..write('saleDate: $saleDate, ')
          ..write('currentMileageKm: $currentMileageKm, ')
          ..write('planItemIdsJson: $planItemIdsJson, ')
          ..write('warrantyInstanceId: $warrantyInstanceId, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripRecordsTable extends TripRecords
    with TableInfo<$TripRecordsTable, TripRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _driverLabelMeta = const VerificationMeta(
    'driverLabel',
  );
  @override
  late final GeneratedColumn<String> driverLabel = GeneratedColumn<String>(
    'driver_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _destinationMeta = const VerificationMeta(
    'destination',
  );
  @override
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
    'destination',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billableMeta = const VerificationMeta(
    'billable',
  );
  @override
  late final GeneratedColumn<bool> billable = GeneratedColumn<bool>(
    'billable',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("billable" IN (0, 1))',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startOdometerMeta = const VerificationMeta(
    'startOdometer',
  );
  @override
  late final GeneratedColumn<double> startOdometer = GeneratedColumn<double>(
    'start_odometer',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endOdometerMeta = const VerificationMeta(
    'endOdometer',
  );
  @override
  late final GeneratedColumn<double> endOdometer = GeneratedColumn<double>(
    'end_odometer',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _odometerUnitMeta = const VerificationMeta(
    'odometerUnit',
  );
  @override
  late final GeneratedColumn<String> odometerUnit = GeneratedColumn<String>(
    'odometer_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _routeRunIdMeta = const VerificationMeta(
    'routeRunId',
  );
  @override
  late final GeneratedColumn<String> routeRunId = GeneratedColumn<String>(
    'route_run_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routeRunRevisionMeta = const VerificationMeta(
    'routeRunRevision',
  );
  @override
  late final GeneratedColumn<int> routeRunRevision = GeneratedColumn<int>(
    'route_run_revision',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expenseLinksMeta = const VerificationMeta(
    'expenseLinks',
  );
  @override
  late final GeneratedColumn<String> expenseLinks = GeneratedColumn<String>(
    'expense_links',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _voidedAtMeta = const VerificationMeta(
    'voidedAt',
  );
  @override
  late final GeneratedColumn<DateTime> voidedAt = GeneratedColumn<DateTime>(
    'voided_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    vehicleId,
    origin,
    driverLabel,
    note,
    destination,
    purpose,
    billable,
    startedAt,
    endedAt,
    startOdometer,
    endOdometer,
    odometerUnit,
    revision,
    routeRunId,
    routeRunRevision,
    expenseLinks,
    voidedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('driver_label')) {
      context.handle(
        _driverLabelMeta,
        driverLabel.isAcceptableOrUnknown(
          data['driver_label']!,
          _driverLabelMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('destination')) {
      context.handle(
        _destinationMeta,
        destination.isAcceptableOrUnknown(
          data['destination']!,
          _destinationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('billable')) {
      context.handle(
        _billableMeta,
        billable.isAcceptableOrUnknown(data['billable']!, _billableMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('start_odometer')) {
      context.handle(
        _startOdometerMeta,
        startOdometer.isAcceptableOrUnknown(
          data['start_odometer']!,
          _startOdometerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startOdometerMeta);
    }
    if (data.containsKey('end_odometer')) {
      context.handle(
        _endOdometerMeta,
        endOdometer.isAcceptableOrUnknown(
          data['end_odometer']!,
          _endOdometerMeta,
        ),
      );
    }
    if (data.containsKey('odometer_unit')) {
      context.handle(
        _odometerUnitMeta,
        odometerUnit.isAcceptableOrUnknown(
          data['odometer_unit']!,
          _odometerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_odometerUnitMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('route_run_id')) {
      context.handle(
        _routeRunIdMeta,
        routeRunId.isAcceptableOrUnknown(
          data['route_run_id']!,
          _routeRunIdMeta,
        ),
      );
    }
    if (data.containsKey('route_run_revision')) {
      context.handle(
        _routeRunRevisionMeta,
        routeRunRevision.isAcceptableOrUnknown(
          data['route_run_revision']!,
          _routeRunRevisionMeta,
        ),
      );
    }
    if (data.containsKey('expense_links')) {
      context.handle(
        _expenseLinksMeta,
        expenseLinks.isAcceptableOrUnknown(
          data['expense_links']!,
          _expenseLinksMeta,
        ),
      );
    }
    if (data.containsKey('voided_at')) {
      context.handle(
        _voidedAtMeta,
        voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      driverLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}driver_label'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      destination: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      billable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}billable'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      startOdometer: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_odometer'],
      )!,
      endOdometer: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_odometer'],
      ),
      odometerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}odometer_unit'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      routeRunId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_run_id'],
      ),
      routeRunRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}route_run_revision'],
      ),
      expenseLinks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_links'],
      )!,
      voidedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}voided_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $TripRecordsTable createAlias(String alias) {
    return $TripRecordsTable(attachedDatabase, alias);
  }
}

class TripRecord extends DataClass implements Insertable<TripRecord> {
  final String id;
  final String userId;
  final String vehicleId;
  final String? origin;
  final String? driverLabel;
  final String? note;
  final String destination;
  final String purpose;
  final bool? billable;
  final DateTime startedAt;
  final DateTime? endedAt;
  final double startOdometer;
  final double? endOdometer;
  final String odometerUnit;
  final int revision;
  final String? routeRunId;
  final int? routeRunRevision;
  final String expenseLinks;
  final DateTime? voidedAt;
  final String syncStatus;
  const TripRecord({
    required this.id,
    required this.userId,
    required this.vehicleId,
    this.origin,
    this.driverLabel,
    this.note,
    required this.destination,
    required this.purpose,
    this.billable,
    required this.startedAt,
    this.endedAt,
    required this.startOdometer,
    this.endOdometer,
    required this.odometerUnit,
    required this.revision,
    this.routeRunId,
    this.routeRunRevision,
    required this.expenseLinks,
    this.voidedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['vehicle_id'] = Variable<String>(vehicleId);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    if (!nullToAbsent || driverLabel != null) {
      map['driver_label'] = Variable<String>(driverLabel);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['destination'] = Variable<String>(destination);
    map['purpose'] = Variable<String>(purpose);
    if (!nullToAbsent || billable != null) {
      map['billable'] = Variable<bool>(billable);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['start_odometer'] = Variable<double>(startOdometer);
    if (!nullToAbsent || endOdometer != null) {
      map['end_odometer'] = Variable<double>(endOdometer);
    }
    map['odometer_unit'] = Variable<String>(odometerUnit);
    map['revision'] = Variable<int>(revision);
    if (!nullToAbsent || routeRunId != null) {
      map['route_run_id'] = Variable<String>(routeRunId);
    }
    if (!nullToAbsent || routeRunRevision != null) {
      map['route_run_revision'] = Variable<int>(routeRunRevision);
    }
    map['expense_links'] = Variable<String>(expenseLinks);
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<DateTime>(voidedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  TripRecordsCompanion toCompanion(bool nullToAbsent) {
    return TripRecordsCompanion(
      id: Value(id),
      userId: Value(userId),
      vehicleId: Value(vehicleId),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      driverLabel: driverLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(driverLabel),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      destination: Value(destination),
      purpose: Value(purpose),
      billable: billable == null && nullToAbsent
          ? const Value.absent()
          : Value(billable),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      startOdometer: Value(startOdometer),
      endOdometer: endOdometer == null && nullToAbsent
          ? const Value.absent()
          : Value(endOdometer),
      odometerUnit: Value(odometerUnit),
      revision: Value(revision),
      routeRunId: routeRunId == null && nullToAbsent
          ? const Value.absent()
          : Value(routeRunId),
      routeRunRevision: routeRunRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(routeRunRevision),
      expenseLinks: Value(expenseLinks),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory TripRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRecord(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      origin: serializer.fromJson<String?>(json['origin']),
      driverLabel: serializer.fromJson<String?>(json['driverLabel']),
      note: serializer.fromJson<String?>(json['note']),
      destination: serializer.fromJson<String>(json['destination']),
      purpose: serializer.fromJson<String>(json['purpose']),
      billable: serializer.fromJson<bool?>(json['billable']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      startOdometer: serializer.fromJson<double>(json['startOdometer']),
      endOdometer: serializer.fromJson<double?>(json['endOdometer']),
      odometerUnit: serializer.fromJson<String>(json['odometerUnit']),
      revision: serializer.fromJson<int>(json['revision']),
      routeRunId: serializer.fromJson<String?>(json['routeRunId']),
      routeRunRevision: serializer.fromJson<int?>(json['routeRunRevision']),
      expenseLinks: serializer.fromJson<String>(json['expenseLinks']),
      voidedAt: serializer.fromJson<DateTime?>(json['voidedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'origin': serializer.toJson<String?>(origin),
      'driverLabel': serializer.toJson<String?>(driverLabel),
      'note': serializer.toJson<String?>(note),
      'destination': serializer.toJson<String>(destination),
      'purpose': serializer.toJson<String>(purpose),
      'billable': serializer.toJson<bool?>(billable),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'startOdometer': serializer.toJson<double>(startOdometer),
      'endOdometer': serializer.toJson<double?>(endOdometer),
      'odometerUnit': serializer.toJson<String>(odometerUnit),
      'revision': serializer.toJson<int>(revision),
      'routeRunId': serializer.toJson<String?>(routeRunId),
      'routeRunRevision': serializer.toJson<int?>(routeRunRevision),
      'expenseLinks': serializer.toJson<String>(expenseLinks),
      'voidedAt': serializer.toJson<DateTime?>(voidedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  TripRecord copyWith({
    String? id,
    String? userId,
    String? vehicleId,
    Value<String?> origin = const Value.absent(),
    Value<String?> driverLabel = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? destination,
    String? purpose,
    Value<bool?> billable = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    double? startOdometer,
    Value<double?> endOdometer = const Value.absent(),
    String? odometerUnit,
    int? revision,
    Value<String?> routeRunId = const Value.absent(),
    Value<int?> routeRunRevision = const Value.absent(),
    String? expenseLinks,
    Value<DateTime?> voidedAt = const Value.absent(),
    String? syncStatus,
  }) => TripRecord(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    vehicleId: vehicleId ?? this.vehicleId,
    origin: origin.present ? origin.value : this.origin,
    driverLabel: driverLabel.present ? driverLabel.value : this.driverLabel,
    note: note.present ? note.value : this.note,
    destination: destination ?? this.destination,
    purpose: purpose ?? this.purpose,
    billable: billable.present ? billable.value : this.billable,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    startOdometer: startOdometer ?? this.startOdometer,
    endOdometer: endOdometer.present ? endOdometer.value : this.endOdometer,
    odometerUnit: odometerUnit ?? this.odometerUnit,
    revision: revision ?? this.revision,
    routeRunId: routeRunId.present ? routeRunId.value : this.routeRunId,
    routeRunRevision: routeRunRevision.present
        ? routeRunRevision.value
        : this.routeRunRevision,
    expenseLinks: expenseLinks ?? this.expenseLinks,
    voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  TripRecord copyWithCompanion(TripRecordsCompanion data) {
    return TripRecord(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      origin: data.origin.present ? data.origin.value : this.origin,
      driverLabel: data.driverLabel.present
          ? data.driverLabel.value
          : this.driverLabel,
      note: data.note.present ? data.note.value : this.note,
      destination: data.destination.present
          ? data.destination.value
          : this.destination,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      billable: data.billable.present ? data.billable.value : this.billable,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      startOdometer: data.startOdometer.present
          ? data.startOdometer.value
          : this.startOdometer,
      endOdometer: data.endOdometer.present
          ? data.endOdometer.value
          : this.endOdometer,
      odometerUnit: data.odometerUnit.present
          ? data.odometerUnit.value
          : this.odometerUnit,
      revision: data.revision.present ? data.revision.value : this.revision,
      routeRunId: data.routeRunId.present
          ? data.routeRunId.value
          : this.routeRunId,
      routeRunRevision: data.routeRunRevision.present
          ? data.routeRunRevision.value
          : this.routeRunRevision,
      expenseLinks: data.expenseLinks.present
          ? data.expenseLinks.value
          : this.expenseLinks,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRecord(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('origin: $origin, ')
          ..write('driverLabel: $driverLabel, ')
          ..write('note: $note, ')
          ..write('destination: $destination, ')
          ..write('purpose: $purpose, ')
          ..write('billable: $billable, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('startOdometer: $startOdometer, ')
          ..write('endOdometer: $endOdometer, ')
          ..write('odometerUnit: $odometerUnit, ')
          ..write('revision: $revision, ')
          ..write('routeRunId: $routeRunId, ')
          ..write('routeRunRevision: $routeRunRevision, ')
          ..write('expenseLinks: $expenseLinks, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    vehicleId,
    origin,
    driverLabel,
    note,
    destination,
    purpose,
    billable,
    startedAt,
    endedAt,
    startOdometer,
    endOdometer,
    odometerUnit,
    revision,
    routeRunId,
    routeRunRevision,
    expenseLinks,
    voidedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRecord &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.vehicleId == this.vehicleId &&
          other.origin == this.origin &&
          other.driverLabel == this.driverLabel &&
          other.note == this.note &&
          other.destination == this.destination &&
          other.purpose == this.purpose &&
          other.billable == this.billable &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.startOdometer == this.startOdometer &&
          other.endOdometer == this.endOdometer &&
          other.odometerUnit == this.odometerUnit &&
          other.revision == this.revision &&
          other.routeRunId == this.routeRunId &&
          other.routeRunRevision == this.routeRunRevision &&
          other.expenseLinks == this.expenseLinks &&
          other.voidedAt == this.voidedAt &&
          other.syncStatus == this.syncStatus);
}

class TripRecordsCompanion extends UpdateCompanion<TripRecord> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> vehicleId;
  final Value<String?> origin;
  final Value<String?> driverLabel;
  final Value<String?> note;
  final Value<String> destination;
  final Value<String> purpose;
  final Value<bool?> billable;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<double> startOdometer;
  final Value<double?> endOdometer;
  final Value<String> odometerUnit;
  final Value<int> revision;
  final Value<String?> routeRunId;
  final Value<int?> routeRunRevision;
  final Value<String> expenseLinks;
  final Value<DateTime?> voidedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const TripRecordsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.origin = const Value.absent(),
    this.driverLabel = const Value.absent(),
    this.note = const Value.absent(),
    this.destination = const Value.absent(),
    this.purpose = const Value.absent(),
    this.billable = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.startOdometer = const Value.absent(),
    this.endOdometer = const Value.absent(),
    this.odometerUnit = const Value.absent(),
    this.revision = const Value.absent(),
    this.routeRunId = const Value.absent(),
    this.routeRunRevision = const Value.absent(),
    this.expenseLinks = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripRecordsCompanion.insert({
    required String id,
    required String userId,
    required String vehicleId,
    this.origin = const Value.absent(),
    this.driverLabel = const Value.absent(),
    this.note = const Value.absent(),
    required String destination,
    required String purpose,
    this.billable = const Value.absent(),
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    required double startOdometer,
    this.endOdometer = const Value.absent(),
    required String odometerUnit,
    this.revision = const Value.absent(),
    this.routeRunId = const Value.absent(),
    this.routeRunRevision = const Value.absent(),
    this.expenseLinks = const Value.absent(),
    this.voidedAt = const Value.absent(),
    required String syncStatus,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       vehicleId = Value(vehicleId),
       destination = Value(destination),
       purpose = Value(purpose),
       startedAt = Value(startedAt),
       startOdometer = Value(startOdometer),
       odometerUnit = Value(odometerUnit),
       syncStatus = Value(syncStatus);
  static Insertable<TripRecord> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? vehicleId,
    Expression<String>? origin,
    Expression<String>? driverLabel,
    Expression<String>? note,
    Expression<String>? destination,
    Expression<String>? purpose,
    Expression<bool>? billable,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? startOdometer,
    Expression<double>? endOdometer,
    Expression<String>? odometerUnit,
    Expression<int>? revision,
    Expression<String>? routeRunId,
    Expression<int>? routeRunRevision,
    Expression<String>? expenseLinks,
    Expression<DateTime>? voidedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (origin != null) 'origin': origin,
      if (driverLabel != null) 'driver_label': driverLabel,
      if (note != null) 'note': note,
      if (destination != null) 'destination': destination,
      if (purpose != null) 'purpose': purpose,
      if (billable != null) 'billable': billable,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (startOdometer != null) 'start_odometer': startOdometer,
      if (endOdometer != null) 'end_odometer': endOdometer,
      if (odometerUnit != null) 'odometer_unit': odometerUnit,
      if (revision != null) 'revision': revision,
      if (routeRunId != null) 'route_run_id': routeRunId,
      if (routeRunRevision != null) 'route_run_revision': routeRunRevision,
      if (expenseLinks != null) 'expense_links': expenseLinks,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? vehicleId,
    Value<String?>? origin,
    Value<String?>? driverLabel,
    Value<String?>? note,
    Value<String>? destination,
    Value<String>? purpose,
    Value<bool?>? billable,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<double>? startOdometer,
    Value<double?>? endOdometer,
    Value<String>? odometerUnit,
    Value<int>? revision,
    Value<String?>? routeRunId,
    Value<int?>? routeRunRevision,
    Value<String>? expenseLinks,
    Value<DateTime?>? voidedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return TripRecordsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleId: vehicleId ?? this.vehicleId,
      origin: origin ?? this.origin,
      driverLabel: driverLabel ?? this.driverLabel,
      note: note ?? this.note,
      destination: destination ?? this.destination,
      purpose: purpose ?? this.purpose,
      billable: billable ?? this.billable,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      startOdometer: startOdometer ?? this.startOdometer,
      endOdometer: endOdometer ?? this.endOdometer,
      odometerUnit: odometerUnit ?? this.odometerUnit,
      revision: revision ?? this.revision,
      routeRunId: routeRunId ?? this.routeRunId,
      routeRunRevision: routeRunRevision ?? this.routeRunRevision,
      expenseLinks: expenseLinks ?? this.expenseLinks,
      voidedAt: voidedAt ?? this.voidedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (driverLabel.present) {
      map['driver_label'] = Variable<String>(driverLabel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (billable.present) {
      map['billable'] = Variable<bool>(billable.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (startOdometer.present) {
      map['start_odometer'] = Variable<double>(startOdometer.value);
    }
    if (endOdometer.present) {
      map['end_odometer'] = Variable<double>(endOdometer.value);
    }
    if (odometerUnit.present) {
      map['odometer_unit'] = Variable<String>(odometerUnit.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (routeRunId.present) {
      map['route_run_id'] = Variable<String>(routeRunId.value);
    }
    if (routeRunRevision.present) {
      map['route_run_revision'] = Variable<int>(routeRunRevision.value);
    }
    if (expenseLinks.present) {
      map['expense_links'] = Variable<String>(expenseLinks.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<DateTime>(voidedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripRecordsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('origin: $origin, ')
          ..write('driverLabel: $driverLabel, ')
          ..write('note: $note, ')
          ..write('destination: $destination, ')
          ..write('purpose: $purpose, ')
          ..write('billable: $billable, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('startOdometer: $startOdometer, ')
          ..write('endOdometer: $endOdometer, ')
          ..write('odometerUnit: $odometerUnit, ')
          ..write('revision: $revision, ')
          ..write('routeRunId: $routeRunId, ')
          ..write('routeRunRevision: $routeRunRevision, ')
          ..write('expenseLinks: $expenseLinks, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripGpsJobsTable extends TripGpsJobs
    with TableInfo<$TripGpsJobsTable, TripGpsJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripGpsJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interruptedMeta = const VerificationMeta(
    'interrupted',
  );
  @override
  late final GeneratedColumn<bool> interrupted = GeneratedColumn<bool>(
    'interrupted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("interrupted" IN (0, 1))',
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tripId,
    userId,
    state,
    interrupted,
    createdAt,
    summary,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_gps_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripGpsJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('interrupted')) {
      context.handle(
        _interruptedMeta,
        interrupted.isAcceptableOrUnknown(
          data['interrupted']!,
          _interruptedMeta,
        ),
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
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tripId};
  @override
  TripGpsJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripGpsJob(
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      interrupted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}interrupted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
    );
  }

  @override
  $TripGpsJobsTable createAlias(String alias) {
    return $TripGpsJobsTable(attachedDatabase, alias);
  }
}

class TripGpsJob extends DataClass implements Insertable<TripGpsJob> {
  final String tripId;
  final String userId;
  final String state;
  final bool interrupted;
  final DateTime createdAt;
  final String? summary;
  const TripGpsJob({
    required this.tripId,
    required this.userId,
    required this.state,
    required this.interrupted,
    required this.createdAt,
    this.summary,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trip_id'] = Variable<String>(tripId);
    map['user_id'] = Variable<String>(userId);
    map['state'] = Variable<String>(state);
    map['interrupted'] = Variable<bool>(interrupted);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    return map;
  }

  TripGpsJobsCompanion toCompanion(bool nullToAbsent) {
    return TripGpsJobsCompanion(
      tripId: Value(tripId),
      userId: Value(userId),
      state: Value(state),
      interrupted: Value(interrupted),
      createdAt: Value(createdAt),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
    );
  }

  factory TripGpsJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripGpsJob(
      tripId: serializer.fromJson<String>(json['tripId']),
      userId: serializer.fromJson<String>(json['userId']),
      state: serializer.fromJson<String>(json['state']),
      interrupted: serializer.fromJson<bool>(json['interrupted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      summary: serializer.fromJson<String?>(json['summary']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tripId': serializer.toJson<String>(tripId),
      'userId': serializer.toJson<String>(userId),
      'state': serializer.toJson<String>(state),
      'interrupted': serializer.toJson<bool>(interrupted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'summary': serializer.toJson<String?>(summary),
    };
  }

  TripGpsJob copyWith({
    String? tripId,
    String? userId,
    String? state,
    bool? interrupted,
    DateTime? createdAt,
    Value<String?> summary = const Value.absent(),
  }) => TripGpsJob(
    tripId: tripId ?? this.tripId,
    userId: userId ?? this.userId,
    state: state ?? this.state,
    interrupted: interrupted ?? this.interrupted,
    createdAt: createdAt ?? this.createdAt,
    summary: summary.present ? summary.value : this.summary,
  );
  TripGpsJob copyWithCompanion(TripGpsJobsCompanion data) {
    return TripGpsJob(
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      userId: data.userId.present ? data.userId.value : this.userId,
      state: data.state.present ? data.state.value : this.state,
      interrupted: data.interrupted.present
          ? data.interrupted.value
          : this.interrupted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      summary: data.summary.present ? data.summary.value : this.summary,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripGpsJob(')
          ..write('tripId: $tripId, ')
          ..write('userId: $userId, ')
          ..write('state: $state, ')
          ..write('interrupted: $interrupted, ')
          ..write('createdAt: $createdAt, ')
          ..write('summary: $summary')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(tripId, userId, state, interrupted, createdAt, summary);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripGpsJob &&
          other.tripId == this.tripId &&
          other.userId == this.userId &&
          other.state == this.state &&
          other.interrupted == this.interrupted &&
          other.createdAt == this.createdAt &&
          other.summary == this.summary);
}

class TripGpsJobsCompanion extends UpdateCompanion<TripGpsJob> {
  final Value<String> tripId;
  final Value<String> userId;
  final Value<String> state;
  final Value<bool> interrupted;
  final Value<DateTime> createdAt;
  final Value<String?> summary;
  final Value<int> rowid;
  const TripGpsJobsCompanion({
    this.tripId = const Value.absent(),
    this.userId = const Value.absent(),
    this.state = const Value.absent(),
    this.interrupted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripGpsJobsCompanion.insert({
    required String tripId,
    required String userId,
    required String state,
    this.interrupted = const Value.absent(),
    required DateTime createdAt,
    this.summary = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tripId = Value(tripId),
       userId = Value(userId),
       state = Value(state),
       createdAt = Value(createdAt);
  static Insertable<TripGpsJob> custom({
    Expression<String>? tripId,
    Expression<String>? userId,
    Expression<String>? state,
    Expression<bool>? interrupted,
    Expression<DateTime>? createdAt,
    Expression<String>? summary,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tripId != null) 'trip_id': tripId,
      if (userId != null) 'user_id': userId,
      if (state != null) 'state': state,
      if (interrupted != null) 'interrupted': interrupted,
      if (createdAt != null) 'created_at': createdAt,
      if (summary != null) 'summary': summary,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripGpsJobsCompanion copyWith({
    Value<String>? tripId,
    Value<String>? userId,
    Value<String>? state,
    Value<bool>? interrupted,
    Value<DateTime>? createdAt,
    Value<String?>? summary,
    Value<int>? rowid,
  }) {
    return TripGpsJobsCompanion(
      tripId: tripId ?? this.tripId,
      userId: userId ?? this.userId,
      state: state ?? this.state,
      interrupted: interrupted ?? this.interrupted,
      createdAt: createdAt ?? this.createdAt,
      summary: summary ?? this.summary,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (interrupted.present) {
      map['interrupted'] = Variable<bool>(interrupted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripGpsJobsCompanion(')
          ..write('tripId: $tripId, ')
          ..write('userId: $userId, ')
          ..write('state: $state, ')
          ..write('interrupted: $interrupted, ')
          ..write('createdAt: $createdAt, ')
          ..write('summary: $summary, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripGpsPointsTable extends TripGpsPoints
    with TableInfo<$TripGpsPointsTable, TripGpsPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripGpsPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capturedMillisMeta = const VerificationMeta(
    'capturedMillis',
  );
  @override
  late final GeneratedColumn<int> capturedMillis = GeneratedColumn<int>(
    'captured_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    capturedMillis,
    latitude,
    longitude,
    accuracy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_gps_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripGpsPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('captured_millis')) {
      context.handle(
        _capturedMillisMeta,
        capturedMillis.isAcceptableOrUnknown(
          data['captured_millis']!,
          _capturedMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_capturedMillisMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripGpsPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripGpsPoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      capturedMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}captured_millis'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      )!,
    );
  }

  @override
  $TripGpsPointsTable createAlias(String alias) {
    return $TripGpsPointsTable(attachedDatabase, alias);
  }
}

class TripGpsPoint extends DataClass implements Insertable<TripGpsPoint> {
  final int id;
  final String tripId;
  final int capturedMillis;
  final double latitude;
  final double longitude;
  final double accuracy;
  const TripGpsPoint({
    required this.id,
    required this.tripId,
    required this.capturedMillis,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['captured_millis'] = Variable<int>(capturedMillis);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy'] = Variable<double>(accuracy);
    return map;
  }

  TripGpsPointsCompanion toCompanion(bool nullToAbsent) {
    return TripGpsPointsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      capturedMillis: Value(capturedMillis),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracy: Value(accuracy),
    );
  }

  factory TripGpsPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripGpsPoint(
      id: serializer.fromJson<int>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      capturedMillis: serializer.fromJson<int>(json['capturedMillis']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracy: serializer.fromJson<double>(json['accuracy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tripId': serializer.toJson<String>(tripId),
      'capturedMillis': serializer.toJson<int>(capturedMillis),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy': serializer.toJson<double>(accuracy),
    };
  }

  TripGpsPoint copyWith({
    int? id,
    String? tripId,
    int? capturedMillis,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) => TripGpsPoint(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    capturedMillis: capturedMillis ?? this.capturedMillis,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracy: accuracy ?? this.accuracy,
  );
  TripGpsPoint copyWithCompanion(TripGpsPointsCompanion data) {
    return TripGpsPoint(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      capturedMillis: data.capturedMillis.present
          ? data.capturedMillis.value
          : this.capturedMillis,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripGpsPoint(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('capturedMillis: $capturedMillis, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tripId, capturedMillis, latitude, longitude, accuracy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripGpsPoint &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.capturedMillis == this.capturedMillis &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy);
}

class TripGpsPointsCompanion extends UpdateCompanion<TripGpsPoint> {
  final Value<int> id;
  final Value<String> tripId;
  final Value<int> capturedMillis;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracy;
  const TripGpsPointsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.capturedMillis = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
  });
  TripGpsPointsCompanion.insert({
    this.id = const Value.absent(),
    required String tripId,
    required int capturedMillis,
    required double latitude,
    required double longitude,
    required double accuracy,
  }) : tripId = Value(tripId),
       capturedMillis = Value(capturedMillis),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracy = Value(accuracy);
  static Insertable<TripGpsPoint> custom({
    Expression<int>? id,
    Expression<String>? tripId,
    Expression<int>? capturedMillis,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (capturedMillis != null) 'captured_millis': capturedMillis,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
    });
  }

  TripGpsPointsCompanion copyWith({
    Value<int>? id,
    Value<String>? tripId,
    Value<int>? capturedMillis,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracy,
  }) {
    return TripGpsPointsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      capturedMillis: capturedMillis ?? this.capturedMillis,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (capturedMillis.present) {
      map['captured_millis'] = Variable<int>(capturedMillis.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripGpsPointsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('capturedMillis: $capturedMillis, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $VehicleRecordsTable vehicleRecords = $VehicleRecordsTable(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $PlanItemRecordsTable planItemRecords = $PlanItemRecordsTable(
    this,
  );
  late final $ServiceRecordRowsTable serviceRecordRows =
      $ServiceRecordRowsTable(this);
  late final $ServiceLineRecordsTable serviceLineRecords =
      $ServiceLineRecordsTable(this);
  late final $PartRecordsTable partRecords = $PartRecordsTable(this);
  late final $ServicePartRecordsTable servicePartRecords =
      $ServicePartRecordsTable(this);
  late final $FuelTypeRecordsTable fuelTypeRecords = $FuelTypeRecordsTable(
    this,
  );
  late final $FuelLogRecordsTable fuelLogRecords = $FuelLogRecordsTable(this);
  late final $ExpenseRecordsTable expenseRecords = $ExpenseRecordsTable(this);
  late final $ExpensePartRecordsTable expensePartRecords =
      $ExpensePartRecordsTable(this);
  late final $NotificationRecordsTable notificationRecords =
      $NotificationRecordsTable(this);
  late final $VehicleShareRecordsTable vehicleShareRecords =
      $VehicleShareRecordsTable(this);
  late final $VehicleShareInvitationRecordsTable vehicleShareInvitationRecords =
      $VehicleShareInvitationRecordsTable(this);
  late final $DrivingLicenseRecordsTable drivingLicenseRecords =
      $DrivingLicenseRecordsTable(this);
  late final $DocumentRecordsTable documentRecords = $DocumentRecordsTable(
    this,
  );
  late final $MaintenanceCatalogRecordsTable maintenanceCatalogRecords =
      $MaintenanceCatalogRecordsTable(this);
  late final $NoteRecordsTable noteRecords = $NoteRecordsTable(this);
  late final $WarrantyRecordsTable warrantyRecords = $WarrantyRecordsTable(
    this,
  );
  late final $HandoverReceiptRecordsTable handoverReceiptRecords =
      $HandoverReceiptRecordsTable(this);
  late final $TripRecordsTable tripRecords = $TripRecordsTable(this);
  late final $TripGpsJobsTable tripGpsJobs = $TripGpsJobsTable(this);
  late final $TripGpsPointsTable tripGpsPoints = $TripGpsPointsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMeta,
    vehicleRecords,
    userProfiles,
    outboxEntries,
    planItemRecords,
    serviceRecordRows,
    serviceLineRecords,
    partRecords,
    servicePartRecords,
    fuelTypeRecords,
    fuelLogRecords,
    expenseRecords,
    expensePartRecords,
    notificationRecords,
    vehicleShareRecords,
    vehicleShareInvitationRecords,
    drivingLicenseRecords,
    documentRecords,
    maintenanceCatalogRecords,
    noteRecords,
    warrantyRecords,
    handoverReceiptRecords,
    tripRecords,
    tripGpsJobs,
    tripGpsPoints,
  ];
}

typedef $$AppMetaTableCreateCompanionBuilder =
    AppMetaCompanion Function({
      Value<int> id,
      required String key,
      Value<String?> value,
    });
typedef $$AppMetaTableUpdateCompanionBuilder =
    AppMetaCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String?> value,
    });

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
              }) => AppMetaCompanion(id: id, key: key, value: value),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                Value<String?> value = const Value.absent(),
              }) => AppMetaCompanion.insert(id: id, key: key, value: value),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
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

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$VehicleRecordsTableCreateCompanionBuilder =
    VehicleRecordsCompanion Function({
      Value<bool> transferLimitExempt,
      Value<String> purchaseCurrency,
      required String id,
      required String userId,
      required String name,
      Value<String?> nickname,
      required String make,
      required String model,
      required int year,
      required String licensePlate,
      Value<String?> vin,
      Value<String?> color,
      required String fuelType,
      required double mileage,
      Value<String> mileageUnit,
      Value<DateTime?> purchaseDate,
      Value<double?> purchasePrice,
      Value<String?> photoLocalPath,
      Value<String?> photoMediaId,
      Value<bool> archived,
      Value<DateTime?> archivedAt,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<String> source,
      Value<String?> permission,
      Value<int> rowid,
    });
typedef $$VehicleRecordsTableUpdateCompanionBuilder =
    VehicleRecordsCompanion Function({
      Value<bool> transferLimitExempt,
      Value<String> purchaseCurrency,
      Value<String> id,
      Value<String> userId,
      Value<String> name,
      Value<String?> nickname,
      Value<String> make,
      Value<String> model,
      Value<int> year,
      Value<String> licensePlate,
      Value<String?> vin,
      Value<String?> color,
      Value<String> fuelType,
      Value<double> mileage,
      Value<String> mileageUnit,
      Value<DateTime?> purchaseDate,
      Value<double?> purchasePrice,
      Value<String?> photoLocalPath,
      Value<String?> photoMediaId,
      Value<bool> archived,
      Value<DateTime?> archivedAt,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<String> source,
      Value<String?> permission,
      Value<int> rowid,
    });

class $$VehicleRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleRecordsTable> {
  $$VehicleRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get transferLimitExempt => $composableBuilder(
    column: $table.transferLimitExempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mileageUnit => $composableBuilder(
    column: $table.mileageUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoLocalPath => $composableBuilder(
    column: $table.photoLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoMediaId => $composableBuilder(
    column: $table.photoMediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permission => $composableBuilder(
    column: $table.permission,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleRecordsTable> {
  $$VehicleRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get transferLimitExempt => $composableBuilder(
    column: $table.transferLimitExempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelType => $composableBuilder(
    column: $table.fuelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mileageUnit => $composableBuilder(
    column: $table.mileageUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoLocalPath => $composableBuilder(
    column: $table.photoLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoMediaId => $composableBuilder(
    column: $table.photoMediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permission => $composableBuilder(
    column: $table.permission,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleRecordsTable> {
  $$VehicleRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get transferLimitExempt => $composableBuilder(
    column: $table.transferLimitExempt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purchaseCurrency => $composableBuilder(
    column: $table.purchaseCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get licensePlate => $composableBuilder(
    column: $table.licensePlate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vin =>
      $composableBuilder(column: $table.vin, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get fuelType =>
      $composableBuilder(column: $table.fuelType, builder: (column) => column);

  GeneratedColumn<double> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumn<String> get mileageUnit => $composableBuilder(
    column: $table.mileageUnit,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoLocalPath => $composableBuilder(
    column: $table.photoLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoMediaId => $composableBuilder(
    column: $table.photoMediaId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get permission => $composableBuilder(
    column: $table.permission,
    builder: (column) => column,
  );
}

class $$VehicleRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleRecordsTable,
          VehicleRecord,
          $$VehicleRecordsTableFilterComposer,
          $$VehicleRecordsTableOrderingComposer,
          $$VehicleRecordsTableAnnotationComposer,
          $$VehicleRecordsTableCreateCompanionBuilder,
          $$VehicleRecordsTableUpdateCompanionBuilder,
          (
            VehicleRecord,
            BaseReferences<_$AppDatabase, $VehicleRecordsTable, VehicleRecord>,
          ),
          VehicleRecord,
          PrefetchHooks Function()
        > {
  $$VehicleRecordsTableTableManager(
    _$AppDatabase db,
    $VehicleRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehicleRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> transferLimitExempt = const Value.absent(),
                Value<String> purchaseCurrency = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> nickname = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String> licensePlate = const Value.absent(),
                Value<String?> vin = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String> fuelType = const Value.absent(),
                Value<double> mileage = const Value.absent(),
                Value<String> mileageUnit = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<double?> purchasePrice = const Value.absent(),
                Value<String?> photoLocalPath = const Value.absent(),
                Value<String?> photoMediaId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> permission = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleRecordsCompanion(
                transferLimitExempt: transferLimitExempt,
                purchaseCurrency: purchaseCurrency,
                id: id,
                userId: userId,
                name: name,
                nickname: nickname,
                make: make,
                model: model,
                year: year,
                licensePlate: licensePlate,
                vin: vin,
                color: color,
                fuelType: fuelType,
                mileage: mileage,
                mileageUnit: mileageUnit,
                purchaseDate: purchaseDate,
                purchasePrice: purchasePrice,
                photoLocalPath: photoLocalPath,
                photoMediaId: photoMediaId,
                archived: archived,
                archivedAt: archivedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                source: source,
                permission: permission,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> transferLimitExempt = const Value.absent(),
                Value<String> purchaseCurrency = const Value.absent(),
                required String id,
                required String userId,
                required String name,
                Value<String?> nickname = const Value.absent(),
                required String make,
                required String model,
                required int year,
                required String licensePlate,
                Value<String?> vin = const Value.absent(),
                Value<String?> color = const Value.absent(),
                required String fuelType,
                required double mileage,
                Value<String> mileageUnit = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<double?> purchasePrice = const Value.absent(),
                Value<String?> photoLocalPath = const Value.absent(),
                Value<String?> photoMediaId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<String> source = const Value.absent(),
                Value<String?> permission = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleRecordsCompanion.insert(
                transferLimitExempt: transferLimitExempt,
                purchaseCurrency: purchaseCurrency,
                id: id,
                userId: userId,
                name: name,
                nickname: nickname,
                make: make,
                model: model,
                year: year,
                licensePlate: licensePlate,
                vin: vin,
                color: color,
                fuelType: fuelType,
                mileage: mileage,
                mileageUnit: mileageUnit,
                purchaseDate: purchaseDate,
                purchasePrice: purchasePrice,
                photoLocalPath: photoLocalPath,
                photoMediaId: photoMediaId,
                archived: archived,
                archivedAt: archivedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                source: source,
                permission: permission,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleRecordsTable, VehicleRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleRecordsTable,
                    VehicleRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleRecordsTable,
      VehicleRecord,
      $$VehicleRecordsTableFilterComposer,
      $$VehicleRecordsTableOrderingComposer,
      $$VehicleRecordsTableAnnotationComposer,
      $$VehicleRecordsTableCreateCompanionBuilder,
      $$VehicleRecordsTableUpdateCompanionBuilder,
      (
        VehicleRecord,
        BaseReferences<_$AppDatabase, $VehicleRecordsTable, VehicleRecord>,
      ),
      VehicleRecord,
      PrefetchHooks Function()
    >;
typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String userId,
      Value<String?> activeVehicleId,
      Value<String> language,
      Value<String> currency,
      Value<String> lengthUnit,
      Value<String> themeMode,
      Value<int> soonDays,
      Value<double> soonDistanceKm,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> userId,
      Value<String?> activeVehicleId,
      Value<String> language,
      Value<String> currency,
      Value<String> lengthUnit,
      Value<String> themeMode,
      Value<int> soonDays,
      Value<double> soonDistanceKm,
      Value<int> rowid,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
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

  ColumnFilters<String> get activeVehicleId => $composableBuilder(
    column: $table.activeVehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lengthUnit => $composableBuilder(
    column: $table.lengthUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get soonDays => $composableBuilder(
    column: $table.soonDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get soonDistanceKm => $composableBuilder(
    column: $table.soonDistanceKm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get activeVehicleId => $composableBuilder(
    column: $table.activeVehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lengthUnit => $composableBuilder(
    column: $table.lengthUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get soonDays => $composableBuilder(
    column: $table.soonDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get soonDistanceKm => $composableBuilder(
    column: $table.soonDistanceKm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get activeVehicleId => $composableBuilder(
    column: $table.activeVehicleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get lengthUnit => $composableBuilder(
    column: $table.lengthUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<int> get soonDays =>
      $composableBuilder(column: $table.soonDays, builder: (column) => column);

  GeneratedColumn<double> get soonDistanceKm => $composableBuilder(
    column: $table.soonDistanceKm,
    builder: (column) => column,
  );
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String?> activeVehicleId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> lengthUnit = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<int> soonDays = const Value.absent(),
                Value<double> soonDistanceKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                userId: userId,
                activeVehicleId: activeVehicleId,
                language: language,
                currency: currency,
                lengthUnit: lengthUnit,
                themeMode: themeMode,
                soonDays: soonDays,
                soonDistanceKm: soonDistanceKm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<String?> activeVehicleId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> lengthUnit = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<int> soonDays = const Value.absent(),
                Value<double> soonDistanceKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                userId: userId,
                activeVehicleId: activeVehicleId,
                language: language,
                currency: currency,
                lengthUnit: lengthUnit,
                themeMode: themeMode,
                soonDays: soonDays,
                soonDistanceKm: soonDistanceKm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfilesTable,
                    UserProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required String userId,
      required String entityType,
      required String entityId,
      required String op,
      required String payload,
      required DateTime clientTs,
      Value<int> attemptCount,
      Value<String?> errorCode,
      Value<String?> errorDetails,
      Value<String?> lastError,
      Value<bool> parked,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> op,
      Value<String> payload,
      Value<DateTime> clientTs,
      Value<int> attemptCount,
      Value<String?> errorCode,
      Value<String?> errorDetails,
      Value<String?> lastError,
      Value<bool> parked,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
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

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorDetails => $composableBuilder(
    column: $table.errorDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get parked => $composableBuilder(
    column: $table.parked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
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

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientTs => $composableBuilder(
    column: $table.clientTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorDetails => $composableBuilder(
    column: $table.errorDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get parked => $composableBuilder(
    column: $table.parked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get clientTs =>
      $composableBuilder(column: $table.clientTs, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get errorDetails => $composableBuilder(
    column: $table.errorDetails,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<bool> get parked =>
      $composableBuilder(column: $table.parked, builder: (column) => column);
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxEntry,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxEntry,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
          ),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> clientTs = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorDetails = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<bool> parked = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                userId: userId,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payload: payload,
                clientTs: clientTs,
                attemptCount: attemptCount,
                errorCode: errorCode,
                errorDetails: errorDetails,
                lastError: lastError,
                parked: parked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String entityType,
                required String entityId,
                required String op,
                required String payload,
                required DateTime clientTs,
                Value<int> attemptCount = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> errorDetails = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<bool> parked = const Value.absent(),
              }) => OutboxEntriesCompanion.insert(
                id: id,
                userId: userId,
                entityType: entityType,
                entityId: entityId,
                op: op,
                payload: payload,
                clientTs: clientTs,
                attemptCount: attemptCount,
                errorCode: errorCode,
                errorDetails: errorDetails,
                lastError: lastError,
                parked: parked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEntriesTable, OutboxEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxEntriesTable,
                    OutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxEntry,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxEntry,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxEntry>,
      ),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$PlanItemRecordsTableCreateCompanionBuilder =
    PlanItemRecordsCompanion Function({
      required String id,
      required String vehicleId,
      required String name,
      Value<DateTime?> baselineDueOn,
      Value<double?> baselineDueMileage,
      Value<DateTime?> manualOn,
      Value<String?> manualServiceId,
      Value<bool> baselineEnabled,
      Value<int?> timeCount,
      Value<String?> timeUnit,
      Value<int?> warningDays,
      Value<double?> warningDistance,
      Value<int?> intervalDays,
      Value<double?> intervalDistance,
      Value<double?> nextDueMileage,
      Value<DateTime?> nextDueOn,
      Value<bool> enabled,
      Value<bool> initialServiceRequired,
      Value<String?> notes,
      Value<String?> catalogKey,
      Value<String?> createdBy,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PlanItemRecordsTableUpdateCompanionBuilder =
    PlanItemRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> name,
      Value<DateTime?> baselineDueOn,
      Value<double?> baselineDueMileage,
      Value<DateTime?> manualOn,
      Value<String?> manualServiceId,
      Value<bool> baselineEnabled,
      Value<int?> timeCount,
      Value<String?> timeUnit,
      Value<int?> warningDays,
      Value<double?> warningDistance,
      Value<int?> intervalDays,
      Value<double?> intervalDistance,
      Value<double?> nextDueMileage,
      Value<DateTime?> nextDueOn,
      Value<bool> enabled,
      Value<bool> initialServiceRequired,
      Value<String?> notes,
      Value<String?> catalogKey,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PlanItemRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanItemRecordsTable> {
  $$PlanItemRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get baselineDueOn => $composableBuilder(
    column: $table.baselineDueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineDueMileage => $composableBuilder(
    column: $table.baselineDueMileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get manualOn => $composableBuilder(
    column: $table.manualOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualServiceId => $composableBuilder(
    column: $table.manualServiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get baselineEnabled => $composableBuilder(
    column: $table.baselineEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeCount => $composableBuilder(
    column: $table.timeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeUnit => $composableBuilder(
    column: $table.timeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warningDays => $composableBuilder(
    column: $table.warningDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get warningDistance => $composableBuilder(
    column: $table.warningDistance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get nextDueMileage => $composableBuilder(
    column: $table.nextDueMileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueOn => $composableBuilder(
    column: $table.nextDueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get initialServiceRequired => $composableBuilder(
    column: $table.initialServiceRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanItemRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanItemRecordsTable> {
  $$PlanItemRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get baselineDueOn => $composableBuilder(
    column: $table.baselineDueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineDueMileage => $composableBuilder(
    column: $table.baselineDueMileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get manualOn => $composableBuilder(
    column: $table.manualOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualServiceId => $composableBuilder(
    column: $table.manualServiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get baselineEnabled => $composableBuilder(
    column: $table.baselineEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeCount => $composableBuilder(
    column: $table.timeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeUnit => $composableBuilder(
    column: $table.timeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warningDays => $composableBuilder(
    column: $table.warningDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get warningDistance => $composableBuilder(
    column: $table.warningDistance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get nextDueMileage => $composableBuilder(
    column: $table.nextDueMileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueOn => $composableBuilder(
    column: $table.nextDueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get initialServiceRequired => $composableBuilder(
    column: $table.initialServiceRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanItemRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanItemRecordsTable> {
  $$PlanItemRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get baselineDueOn => $composableBuilder(
    column: $table.baselineDueOn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineDueMileage => $composableBuilder(
    column: $table.baselineDueMileage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get manualOn =>
      $composableBuilder(column: $table.manualOn, builder: (column) => column);

  GeneratedColumn<String> get manualServiceId => $composableBuilder(
    column: $table.manualServiceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get baselineEnabled => $composableBuilder(
    column: $table.baselineEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeCount =>
      $composableBuilder(column: $table.timeCount, builder: (column) => column);

  GeneratedColumn<String> get timeUnit =>
      $composableBuilder(column: $table.timeUnit, builder: (column) => column);

  GeneratedColumn<int> get warningDays => $composableBuilder(
    column: $table.warningDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get warningDistance => $composableBuilder(
    column: $table.warningDistance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get nextDueMileage => $composableBuilder(
    column: $table.nextDueMileage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueOn =>
      $composableBuilder(column: $table.nextDueOn, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get initialServiceRequired => $composableBuilder(
    column: $table.initialServiceRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlanItemRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanItemRecordsTable,
          PlanItemRecord,
          $$PlanItemRecordsTableFilterComposer,
          $$PlanItemRecordsTableOrderingComposer,
          $$PlanItemRecordsTableAnnotationComposer,
          $$PlanItemRecordsTableCreateCompanionBuilder,
          $$PlanItemRecordsTableUpdateCompanionBuilder,
          (
            PlanItemRecord,
            BaseReferences<
              _$AppDatabase,
              $PlanItemRecordsTable,
              PlanItemRecord
            >,
          ),
          PlanItemRecord,
          PrefetchHooks Function()
        > {
  $$PlanItemRecordsTableTableManager(
    _$AppDatabase db,
    $PlanItemRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanItemRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanItemRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanItemRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> baselineDueOn = const Value.absent(),
                Value<double?> baselineDueMileage = const Value.absent(),
                Value<DateTime?> manualOn = const Value.absent(),
                Value<String?> manualServiceId = const Value.absent(),
                Value<bool> baselineEnabled = const Value.absent(),
                Value<int?> timeCount = const Value.absent(),
                Value<String?> timeUnit = const Value.absent(),
                Value<int?> warningDays = const Value.absent(),
                Value<double?> warningDistance = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<double?> intervalDistance = const Value.absent(),
                Value<double?> nextDueMileage = const Value.absent(),
                Value<DateTime?> nextDueOn = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> initialServiceRequired = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> catalogKey = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanItemRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                name: name,
                baselineDueOn: baselineDueOn,
                baselineDueMileage: baselineDueMileage,
                manualOn: manualOn,
                manualServiceId: manualServiceId,
                baselineEnabled: baselineEnabled,
                timeCount: timeCount,
                timeUnit: timeUnit,
                warningDays: warningDays,
                warningDistance: warningDistance,
                intervalDays: intervalDays,
                intervalDistance: intervalDistance,
                nextDueMileage: nextDueMileage,
                nextDueOn: nextDueOn,
                enabled: enabled,
                initialServiceRequired: initialServiceRequired,
                notes: notes,
                catalogKey: catalogKey,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String name,
                Value<DateTime?> baselineDueOn = const Value.absent(),
                Value<double?> baselineDueMileage = const Value.absent(),
                Value<DateTime?> manualOn = const Value.absent(),
                Value<String?> manualServiceId = const Value.absent(),
                Value<bool> baselineEnabled = const Value.absent(),
                Value<int?> timeCount = const Value.absent(),
                Value<String?> timeUnit = const Value.absent(),
                Value<int?> warningDays = const Value.absent(),
                Value<double?> warningDistance = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<double?> intervalDistance = const Value.absent(),
                Value<double?> nextDueMileage = const Value.absent(),
                Value<DateTime?> nextDueOn = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> initialServiceRequired = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> catalogKey = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanItemRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                name: name,
                baselineDueOn: baselineDueOn,
                baselineDueMileage: baselineDueMileage,
                manualOn: manualOn,
                manualServiceId: manualServiceId,
                baselineEnabled: baselineEnabled,
                timeCount: timeCount,
                timeUnit: timeUnit,
                warningDays: warningDays,
                warningDistance: warningDistance,
                intervalDays: intervalDays,
                intervalDistance: intervalDistance,
                nextDueMileage: nextDueMileage,
                nextDueOn: nextDueOn,
                enabled: enabled,
                initialServiceRequired: initialServiceRequired,
                notes: notes,
                catalogKey: catalogKey,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanItemRecordsTable, PlanItemRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlanItemRecordsTable,
                    PlanItemRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanItemRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanItemRecordsTable,
      PlanItemRecord,
      $$PlanItemRecordsTableFilterComposer,
      $$PlanItemRecordsTableOrderingComposer,
      $$PlanItemRecordsTableAnnotationComposer,
      $$PlanItemRecordsTableCreateCompanionBuilder,
      $$PlanItemRecordsTableUpdateCompanionBuilder,
      (
        PlanItemRecord,
        BaseReferences<_$AppDatabase, $PlanItemRecordsTable, PlanItemRecord>,
      ),
      PlanItemRecord,
      PrefetchHooks Function()
    >;
typedef $$ServiceRecordRowsTableCreateCompanionBuilder =
    ServiceRecordRowsCompanion Function({
      Value<bool> isReading,
      Value<String> currency,
      required String id,
      required String vehicleId,
      required String title,
      required DateTime servicedOn,
      Value<double?> odometer,
      required double totalCost,
      Value<String?> workshopName,
      Value<String?> notes,
      Value<String?> receiptLocalPath,
      Value<String?> receiptMediaId,
      Value<String?> createdBy,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ServiceRecordRowsTableUpdateCompanionBuilder =
    ServiceRecordRowsCompanion Function({
      Value<bool> isReading,
      Value<String> currency,
      Value<String> id,
      Value<String> vehicleId,
      Value<String> title,
      Value<DateTime> servicedOn,
      Value<double?> odometer,
      Value<double> totalCost,
      Value<String?> workshopName,
      Value<String?> notes,
      Value<String?> receiptLocalPath,
      Value<String?> receiptMediaId,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ServiceRecordRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceRecordRowsTable> {
  $$ServiceRecordRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get isReading => $composableBuilder(
    column: $table.isReading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get servicedOn => $composableBuilder(
    column: $table.servicedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workshopName => $composableBuilder(
    column: $table.workshopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServiceRecordRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceRecordRowsTable> {
  $$ServiceRecordRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get isReading => $composableBuilder(
    column: $table.isReading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get servicedOn => $composableBuilder(
    column: $table.servicedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workshopName => $composableBuilder(
    column: $table.workshopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServiceRecordRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceRecordRowsTable> {
  $$ServiceRecordRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get isReading =>
      $composableBuilder(column: $table.isReading, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get servicedOn => $composableBuilder(
    column: $table.servicedOn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get odometer =>
      $composableBuilder(column: $table.odometer, builder: (column) => column);

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<String> get workshopName => $composableBuilder(
    column: $table.workshopName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ServiceRecordRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServiceRecordRowsTable,
          ServiceRecordRow,
          $$ServiceRecordRowsTableFilterComposer,
          $$ServiceRecordRowsTableOrderingComposer,
          $$ServiceRecordRowsTableAnnotationComposer,
          $$ServiceRecordRowsTableCreateCompanionBuilder,
          $$ServiceRecordRowsTableUpdateCompanionBuilder,
          (
            ServiceRecordRow,
            BaseReferences<
              _$AppDatabase,
              $ServiceRecordRowsTable,
              ServiceRecordRow
            >,
          ),
          ServiceRecordRow,
          PrefetchHooks Function()
        > {
  $$ServiceRecordRowsTableTableManager(
    _$AppDatabase db,
    $ServiceRecordRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceRecordRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceRecordRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceRecordRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<bool> isReading = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> servicedOn = const Value.absent(),
                Value<double?> odometer = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<String?> workshopName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptMediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceRecordRowsCompanion(
                isReading: isReading,
                currency: currency,
                id: id,
                vehicleId: vehicleId,
                title: title,
                servicedOn: servicedOn,
                odometer: odometer,
                totalCost: totalCost,
                workshopName: workshopName,
                notes: notes,
                receiptLocalPath: receiptLocalPath,
                receiptMediaId: receiptMediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> isReading = const Value.absent(),
                Value<String> currency = const Value.absent(),
                required String id,
                required String vehicleId,
                required String title,
                required DateTime servicedOn,
                Value<double?> odometer = const Value.absent(),
                required double totalCost,
                Value<String?> workshopName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptMediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ServiceRecordRowsCompanion.insert(
                isReading: isReading,
                currency: currency,
                id: id,
                vehicleId: vehicleId,
                title: title,
                servicedOn: servicedOn,
                odometer: odometer,
                totalCost: totalCost,
                workshopName: workshopName,
                notes: notes,
                receiptLocalPath: receiptLocalPath,
                receiptMediaId: receiptMediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceRecordRowsTable, ServiceRecordRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ServiceRecordRowsTable,
                    ServiceRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServiceRecordRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServiceRecordRowsTable,
      ServiceRecordRow,
      $$ServiceRecordRowsTableFilterComposer,
      $$ServiceRecordRowsTableOrderingComposer,
      $$ServiceRecordRowsTableAnnotationComposer,
      $$ServiceRecordRowsTableCreateCompanionBuilder,
      $$ServiceRecordRowsTableUpdateCompanionBuilder,
      (
        ServiceRecordRow,
        BaseReferences<
          _$AppDatabase,
          $ServiceRecordRowsTable,
          ServiceRecordRow
        >,
      ),
      ServiceRecordRow,
      PrefetchHooks Function()
    >;
typedef $$ServiceLineRecordsTableCreateCompanionBuilder =
    ServiceLineRecordsCompanion Function({
      required String id,
      required String serviceRecordId,
      Value<String?> planItemId,
      required String name,
      Value<double?> lineCost,
      Value<int> rowid,
    });
typedef $$ServiceLineRecordsTableUpdateCompanionBuilder =
    ServiceLineRecordsCompanion Function({
      Value<String> id,
      Value<String> serviceRecordId,
      Value<String?> planItemId,
      Value<String> name,
      Value<double?> lineCost,
      Value<int> rowid,
    });

class $$ServiceLineRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceLineRecordsTable> {
  $$ServiceLineRecordsTableFilterComposer({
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

  ColumnFilters<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lineCost => $composableBuilder(
    column: $table.lineCost,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServiceLineRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceLineRecordsTable> {
  $$ServiceLineRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lineCost => $composableBuilder(
    column: $table.lineCost,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServiceLineRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceLineRecordsTable> {
  $$ServiceLineRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get lineCost =>
      $composableBuilder(column: $table.lineCost, builder: (column) => column);
}

class $$ServiceLineRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServiceLineRecordsTable,
          ServiceLineRecord,
          $$ServiceLineRecordsTableFilterComposer,
          $$ServiceLineRecordsTableOrderingComposer,
          $$ServiceLineRecordsTableAnnotationComposer,
          $$ServiceLineRecordsTableCreateCompanionBuilder,
          $$ServiceLineRecordsTableUpdateCompanionBuilder,
          (
            ServiceLineRecord,
            BaseReferences<
              _$AppDatabase,
              $ServiceLineRecordsTable,
              ServiceLineRecord
            >,
          ),
          ServiceLineRecord,
          PrefetchHooks Function()
        > {
  $$ServiceLineRecordsTableTableManager(
    _$AppDatabase db,
    $ServiceLineRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceLineRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceLineRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceLineRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> serviceRecordId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> lineCost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceLineRecordsCompanion(
                id: id,
                serviceRecordId: serviceRecordId,
                planItemId: planItemId,
                name: name,
                lineCost: lineCost,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String serviceRecordId,
                Value<String?> planItemId = const Value.absent(),
                required String name,
                Value<double?> lineCost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceLineRecordsCompanion.insert(
                id: id,
                serviceRecordId: serviceRecordId,
                planItemId: planItemId,
                name: name,
                lineCost: lineCost,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceLineRecordsTable, ServiceLineRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ServiceLineRecordsTable,
                    ServiceLineRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServiceLineRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServiceLineRecordsTable,
      ServiceLineRecord,
      $$ServiceLineRecordsTableFilterComposer,
      $$ServiceLineRecordsTableOrderingComposer,
      $$ServiceLineRecordsTableAnnotationComposer,
      $$ServiceLineRecordsTableCreateCompanionBuilder,
      $$ServiceLineRecordsTableUpdateCompanionBuilder,
      (
        ServiceLineRecord,
        BaseReferences<
          _$AppDatabase,
          $ServiceLineRecordsTable,
          ServiceLineRecord
        >,
      ),
      ServiceLineRecord,
      PrefetchHooks Function()
    >;
typedef $$PartRecordsTableCreateCompanionBuilder =
    PartRecordsCompanion Function({
      required String id,
      required String userId,
      required String vehicleId,
      required String name,
      Value<String?> brand,
      Value<String?> partNumber,
      Value<String?> notes,
      Value<String?> createdBy,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PartRecordsTableUpdateCompanionBuilder =
    PartRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> vehicleId,
      Value<String> name,
      Value<String?> brand,
      Value<String?> partNumber,
      Value<String?> notes,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PartRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PartRecordsTable> {
  $$PartRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PartRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PartRecordsTable> {
  $$PartRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PartRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartRecordsTable> {
  $$PartRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get partNumber => $composableBuilder(
    column: $table.partNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PartRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartRecordsTable,
          PartRecord,
          $$PartRecordsTableFilterComposer,
          $$PartRecordsTableOrderingComposer,
          $$PartRecordsTableAnnotationComposer,
          $$PartRecordsTableCreateCompanionBuilder,
          $$PartRecordsTableUpdateCompanionBuilder,
          (
            PartRecord,
            BaseReferences<_$AppDatabase, $PartRecordsTable, PartRecord>,
          ),
          PartRecord,
          PrefetchHooks Function()
        > {
  $$PartRecordsTableTableManager(_$AppDatabase db, $PartRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> partNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartRecordsCompanion(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                name: name,
                brand: brand,
                partNumber: partNumber,
                notes: notes,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String vehicleId,
                required String name,
                Value<String?> brand = const Value.absent(),
                Value<String?> partNumber = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PartRecordsCompanion.insert(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                name: name,
                brand: brand,
                partNumber: partNumber,
                notes: notes,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartRecordsTable, PartRecord>(table),
                  BaseReferences<_$AppDatabase, $PartRecordsTable, PartRecord>(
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

typedef $$PartRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartRecordsTable,
      PartRecord,
      $$PartRecordsTableFilterComposer,
      $$PartRecordsTableOrderingComposer,
      $$PartRecordsTableAnnotationComposer,
      $$PartRecordsTableCreateCompanionBuilder,
      $$PartRecordsTableUpdateCompanionBuilder,
      (
        PartRecord,
        BaseReferences<_$AppDatabase, $PartRecordsTable, PartRecord>,
      ),
      PartRecord,
      PrefetchHooks Function()
    >;
typedef $$ServicePartRecordsTableCreateCompanionBuilder =
    ServicePartRecordsCompanion Function({
      required String id,
      required String serviceRecordId,
      required String partId,
      required String name,
      Value<int> rowid,
    });
typedef $$ServicePartRecordsTableUpdateCompanionBuilder =
    ServicePartRecordsCompanion Function({
      Value<String> id,
      Value<String> serviceRecordId,
      Value<String> partId,
      Value<String> name,
      Value<int> rowid,
    });

class $$ServicePartRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ServicePartRecordsTable> {
  $$ServicePartRecordsTableFilterComposer({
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

  ColumnFilters<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServicePartRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServicePartRecordsTable> {
  $$ServicePartRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServicePartRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServicePartRecordsTable> {
  $$ServicePartRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serviceRecordId => $composableBuilder(
    column: $table.serviceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partId =>
      $composableBuilder(column: $table.partId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$ServicePartRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServicePartRecordsTable,
          ServicePartRecord,
          $$ServicePartRecordsTableFilterComposer,
          $$ServicePartRecordsTableOrderingComposer,
          $$ServicePartRecordsTableAnnotationComposer,
          $$ServicePartRecordsTableCreateCompanionBuilder,
          $$ServicePartRecordsTableUpdateCompanionBuilder,
          (
            ServicePartRecord,
            BaseReferences<
              _$AppDatabase,
              $ServicePartRecordsTable,
              ServicePartRecord
            >,
          ),
          ServicePartRecord,
          PrefetchHooks Function()
        > {
  $$ServicePartRecordsTableTableManager(
    _$AppDatabase db,
    $ServicePartRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServicePartRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServicePartRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServicePartRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> serviceRecordId = const Value.absent(),
                Value<String> partId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServicePartRecordsCompanion(
                id: id,
                serviceRecordId: serviceRecordId,
                partId: partId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String serviceRecordId,
                required String partId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ServicePartRecordsCompanion.insert(
                id: id,
                serviceRecordId: serviceRecordId,
                partId: partId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServicePartRecordsTable, ServicePartRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ServicePartRecordsTable,
                    ServicePartRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServicePartRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServicePartRecordsTable,
      ServicePartRecord,
      $$ServicePartRecordsTableFilterComposer,
      $$ServicePartRecordsTableOrderingComposer,
      $$ServicePartRecordsTableAnnotationComposer,
      $$ServicePartRecordsTableCreateCompanionBuilder,
      $$ServicePartRecordsTableUpdateCompanionBuilder,
      (
        ServicePartRecord,
        BaseReferences<
          _$AppDatabase,
          $ServicePartRecordsTable,
          ServicePartRecord
        >,
      ),
      ServicePartRecord,
      PrefetchHooks Function()
    >;
typedef $$FuelTypeRecordsTableCreateCompanionBuilder =
    FuelTypeRecordsCompanion Function({
      required String id,
      required String userId,
      required String name,
      required String kind,
      required String unit,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$FuelTypeRecordsTableUpdateCompanionBuilder =
    FuelTypeRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> name,
      Value<String> kind,
      Value<String> unit,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$FuelTypeRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FuelTypeRecordsTable> {
  $$FuelTypeRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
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

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FuelTypeRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelTypeRecordsTable> {
  $$FuelTypeRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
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

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FuelTypeRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelTypeRecordsTable> {
  $$FuelTypeRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FuelTypeRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelTypeRecordsTable,
          FuelTypeRecord,
          $$FuelTypeRecordsTableFilterComposer,
          $$FuelTypeRecordsTableOrderingComposer,
          $$FuelTypeRecordsTableAnnotationComposer,
          $$FuelTypeRecordsTableCreateCompanionBuilder,
          $$FuelTypeRecordsTableUpdateCompanionBuilder,
          (
            FuelTypeRecord,
            BaseReferences<
              _$AppDatabase,
              $FuelTypeRecordsTable,
              FuelTypeRecord
            >,
          ),
          FuelTypeRecord,
          PrefetchHooks Function()
        > {
  $$FuelTypeRecordsTableTableManager(
    _$AppDatabase db,
    $FuelTypeRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelTypeRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelTypeRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelTypeRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelTypeRecordsCompanion(
                id: id,
                userId: userId,
                name: name,
                kind: kind,
                unit: unit,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String name,
                required String kind,
                required String unit,
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FuelTypeRecordsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                kind: kind,
                unit: unit,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FuelTypeRecordsTable, FuelTypeRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FuelTypeRecordsTable,
                    FuelTypeRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FuelTypeRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelTypeRecordsTable,
      FuelTypeRecord,
      $$FuelTypeRecordsTableFilterComposer,
      $$FuelTypeRecordsTableOrderingComposer,
      $$FuelTypeRecordsTableAnnotationComposer,
      $$FuelTypeRecordsTableCreateCompanionBuilder,
      $$FuelTypeRecordsTableUpdateCompanionBuilder,
      (
        FuelTypeRecord,
        BaseReferences<_$AppDatabase, $FuelTypeRecordsTable, FuelTypeRecord>,
      ),
      FuelTypeRecord,
      PrefetchHooks Function()
    >;
typedef $$FuelLogRecordsTableCreateCompanionBuilder =
    FuelLogRecordsCompanion Function({
      Value<String> currency,
      required String id,
      required String userId,
      required String vehicleId,
      required String kind,
      Value<int?> batteryLevel,
      Value<int?> batteryLevelBefore,
      Value<String> fillStatus,
      required String fuelTypeId,
      required String fuelTypeName,
      required String unit,
      required DateTime loggedOn,
      required double amount,
      required double cost,
      Value<double?> odometer,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$FuelLogRecordsTableUpdateCompanionBuilder =
    FuelLogRecordsCompanion Function({
      Value<String> currency,
      Value<String> id,
      Value<String> userId,
      Value<String> vehicleId,
      Value<String> kind,
      Value<int?> batteryLevel,
      Value<int?> batteryLevelBefore,
      Value<String> fillStatus,
      Value<String> fuelTypeId,
      Value<String> fuelTypeName,
      Value<String> unit,
      Value<DateTime> loggedOn,
      Value<double> amount,
      Value<double> cost,
      Value<double?> odometer,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$FuelLogRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FuelLogRecordsTable> {
  $$FuelLogRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batteryLevel => $composableBuilder(
    column: $table.batteryLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batteryLevelBefore => $composableBuilder(
    column: $table.batteryLevelBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fillStatus => $composableBuilder(
    column: $table.fillStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelTypeId => $composableBuilder(
    column: $table.fuelTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelTypeName => $composableBuilder(
    column: $table.fuelTypeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedOn => $composableBuilder(
    column: $table.loggedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FuelLogRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FuelLogRecordsTable> {
  $$FuelLogRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batteryLevel => $composableBuilder(
    column: $table.batteryLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batteryLevelBefore => $composableBuilder(
    column: $table.batteryLevelBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fillStatus => $composableBuilder(
    column: $table.fillStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelTypeId => $composableBuilder(
    column: $table.fuelTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelTypeName => $composableBuilder(
    column: $table.fuelTypeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedOn => $composableBuilder(
    column: $table.loggedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get odometer => $composableBuilder(
    column: $table.odometer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FuelLogRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FuelLogRecordsTable> {
  $$FuelLogRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get batteryLevel => $composableBuilder(
    column: $table.batteryLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get batteryLevelBefore => $composableBuilder(
    column: $table.batteryLevelBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fillStatus => $composableBuilder(
    column: $table.fillStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelTypeId => $composableBuilder(
    column: $table.fuelTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelTypeName => $composableBuilder(
    column: $table.fuelTypeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedOn =>
      $composableBuilder(column: $table.loggedOn, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<double> get odometer =>
      $composableBuilder(column: $table.odometer, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FuelLogRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FuelLogRecordsTable,
          FuelLogRecord,
          $$FuelLogRecordsTableFilterComposer,
          $$FuelLogRecordsTableOrderingComposer,
          $$FuelLogRecordsTableAnnotationComposer,
          $$FuelLogRecordsTableCreateCompanionBuilder,
          $$FuelLogRecordsTableUpdateCompanionBuilder,
          (
            FuelLogRecord,
            BaseReferences<_$AppDatabase, $FuelLogRecordsTable, FuelLogRecord>,
          ),
          FuelLogRecord,
          PrefetchHooks Function()
        > {
  $$FuelLogRecordsTableTableManager(
    _$AppDatabase db,
    $FuelLogRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FuelLogRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FuelLogRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FuelLogRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> currency = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> batteryLevel = const Value.absent(),
                Value<int?> batteryLevelBefore = const Value.absent(),
                Value<String> fillStatus = const Value.absent(),
                Value<String> fuelTypeId = const Value.absent(),
                Value<String> fuelTypeName = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<DateTime> loggedOn = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double> cost = const Value.absent(),
                Value<double?> odometer = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FuelLogRecordsCompanion(
                currency: currency,
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                kind: kind,
                batteryLevel: batteryLevel,
                batteryLevelBefore: batteryLevelBefore,
                fillStatus: fillStatus,
                fuelTypeId: fuelTypeId,
                fuelTypeName: fuelTypeName,
                unit: unit,
                loggedOn: loggedOn,
                amount: amount,
                cost: cost,
                odometer: odometer,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> currency = const Value.absent(),
                required String id,
                required String userId,
                required String vehicleId,
                required String kind,
                Value<int?> batteryLevel = const Value.absent(),
                Value<int?> batteryLevelBefore = const Value.absent(),
                Value<String> fillStatus = const Value.absent(),
                required String fuelTypeId,
                required String fuelTypeName,
                required String unit,
                required DateTime loggedOn,
                required double amount,
                required double cost,
                Value<double?> odometer = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FuelLogRecordsCompanion.insert(
                currency: currency,
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                kind: kind,
                batteryLevel: batteryLevel,
                batteryLevelBefore: batteryLevelBefore,
                fillStatus: fillStatus,
                fuelTypeId: fuelTypeId,
                fuelTypeName: fuelTypeName,
                unit: unit,
                loggedOn: loggedOn,
                amount: amount,
                cost: cost,
                odometer: odometer,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FuelLogRecordsTable, FuelLogRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FuelLogRecordsTable,
                    FuelLogRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FuelLogRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FuelLogRecordsTable,
      FuelLogRecord,
      $$FuelLogRecordsTableFilterComposer,
      $$FuelLogRecordsTableOrderingComposer,
      $$FuelLogRecordsTableAnnotationComposer,
      $$FuelLogRecordsTableCreateCompanionBuilder,
      $$FuelLogRecordsTableUpdateCompanionBuilder,
      (
        FuelLogRecord,
        BaseReferences<_$AppDatabase, $FuelLogRecordsTable, FuelLogRecord>,
      ),
      FuelLogRecord,
      PrefetchHooks Function()
    >;
typedef $$ExpenseRecordsTableCreateCompanionBuilder =
    ExpenseRecordsCompanion Function({
      Value<String> currency,
      required String id,
      required String vehicleId,
      required String category,
      required double amount,
      required DateTime incurredOn,
      Value<String?> notes,
      Value<String?> receiptLocalPath,
      Value<String?> receiptMediaId,
      Value<String?> createdBy,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ExpenseRecordsTableUpdateCompanionBuilder =
    ExpenseRecordsCompanion Function({
      Value<String> currency,
      Value<String> id,
      Value<String> vehicleId,
      Value<String> category,
      Value<double> amount,
      Value<DateTime> incurredOn,
      Value<String?> notes,
      Value<String?> receiptLocalPath,
      Value<String?> receiptMediaId,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ExpenseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get incurredOn => $composableBuilder(
    column: $table.incurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpenseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get incurredOn => $composableBuilder(
    column: $table.incurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseRecordsTable> {
  $$ExpenseRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get incurredOn => $composableBuilder(
    column: $table.incurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptMediaId => $composableBuilder(
    column: $table.receiptMediaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpenseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseRecordsTable,
          ExpenseRecord,
          $$ExpenseRecordsTableFilterComposer,
          $$ExpenseRecordsTableOrderingComposer,
          $$ExpenseRecordsTableAnnotationComposer,
          $$ExpenseRecordsTableCreateCompanionBuilder,
          $$ExpenseRecordsTableUpdateCompanionBuilder,
          (
            ExpenseRecord,
            BaseReferences<_$AppDatabase, $ExpenseRecordsTable, ExpenseRecord>,
          ),
          ExpenseRecord,
          PrefetchHooks Function()
        > {
  $$ExpenseRecordsTableTableManager(
    _$AppDatabase db,
    $ExpenseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> currency = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<DateTime> incurredOn = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptMediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpenseRecordsCompanion(
                currency: currency,
                id: id,
                vehicleId: vehicleId,
                category: category,
                amount: amount,
                incurredOn: incurredOn,
                notes: notes,
                receiptLocalPath: receiptLocalPath,
                receiptMediaId: receiptMediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> currency = const Value.absent(),
                required String id,
                required String vehicleId,
                required String category,
                required double amount,
                required DateTime incurredOn,
                Value<String?> notes = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptMediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpenseRecordsCompanion.insert(
                currency: currency,
                id: id,
                vehicleId: vehicleId,
                category: category,
                amount: amount,
                incurredOn: incurredOn,
                notes: notes,
                receiptLocalPath: receiptLocalPath,
                receiptMediaId: receiptMediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseRecordsTable, ExpenseRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpenseRecordsTable,
                    ExpenseRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpenseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseRecordsTable,
      ExpenseRecord,
      $$ExpenseRecordsTableFilterComposer,
      $$ExpenseRecordsTableOrderingComposer,
      $$ExpenseRecordsTableAnnotationComposer,
      $$ExpenseRecordsTableCreateCompanionBuilder,
      $$ExpenseRecordsTableUpdateCompanionBuilder,
      (
        ExpenseRecord,
        BaseReferences<_$AppDatabase, $ExpenseRecordsTable, ExpenseRecord>,
      ),
      ExpenseRecord,
      PrefetchHooks Function()
    >;
typedef $$ExpensePartRecordsTableCreateCompanionBuilder =
    ExpensePartRecordsCompanion Function({
      required String id,
      required String expenseId,
      required String partId,
      required String name,
      Value<int> rowid,
    });
typedef $$ExpensePartRecordsTableUpdateCompanionBuilder =
    ExpensePartRecordsCompanion Function({
      Value<String> id,
      Value<String> expenseId,
      Value<String> partId,
      Value<String> name,
      Value<int> rowid,
    });

class $$ExpensePartRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensePartRecordsTable> {
  $$ExpensePartRecordsTableFilterComposer({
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

  ColumnFilters<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensePartRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensePartRecordsTable> {
  $$ExpensePartRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partId => $composableBuilder(
    column: $table.partId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensePartRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensePartRecordsTable> {
  $$ExpensePartRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<String> get partId =>
      $composableBuilder(column: $table.partId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$ExpensePartRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensePartRecordsTable,
          ExpensePartRecord,
          $$ExpensePartRecordsTableFilterComposer,
          $$ExpensePartRecordsTableOrderingComposer,
          $$ExpensePartRecordsTableAnnotationComposer,
          $$ExpensePartRecordsTableCreateCompanionBuilder,
          $$ExpensePartRecordsTableUpdateCompanionBuilder,
          (
            ExpensePartRecord,
            BaseReferences<
              _$AppDatabase,
              $ExpensePartRecordsTable,
              ExpensePartRecord
            >,
          ),
          ExpensePartRecord,
          PrefetchHooks Function()
        > {
  $$ExpensePartRecordsTableTableManager(
    _$AppDatabase db,
    $ExpensePartRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensePartRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensePartRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensePartRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> expenseId = const Value.absent(),
                Value<String> partId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensePartRecordsCompanion(
                id: id,
                expenseId: expenseId,
                partId: partId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String expenseId,
                required String partId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ExpensePartRecordsCompanion.insert(
                id: id,
                expenseId: expenseId,
                partId: partId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensePartRecordsTable, ExpensePartRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpensePartRecordsTable,
                    ExpensePartRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensePartRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensePartRecordsTable,
      ExpensePartRecord,
      $$ExpensePartRecordsTableFilterComposer,
      $$ExpensePartRecordsTableOrderingComposer,
      $$ExpensePartRecordsTableAnnotationComposer,
      $$ExpensePartRecordsTableCreateCompanionBuilder,
      $$ExpensePartRecordsTableUpdateCompanionBuilder,
      (
        ExpensePartRecord,
        BaseReferences<
          _$AppDatabase,
          $ExpensePartRecordsTable,
          ExpensePartRecord
        >,
      ),
      ExpensePartRecord,
      PrefetchHooks Function()
    >;
typedef $$NotificationRecordsTableCreateCompanionBuilder =
    NotificationRecordsCompanion Function({
      required String id,
      required String userId,
      Value<String?> vehicleId,
      Value<String?> planItemId,
      required String title,
      required String body,
      Value<String> status,
      Value<String?> dueReason,
      Value<String?> cycleKey,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NotificationRecordsTableUpdateCompanionBuilder =
    NotificationRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String?> vehicleId,
      Value<String?> planItemId,
      Value<String> title,
      Value<String> body,
      Value<String> status,
      Value<String?> dueReason,
      Value<String?> cycleKey,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NotificationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueReason => $composableBuilder(
    column: $table.dueReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleKey => $composableBuilder(
    column: $table.cycleKey,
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
}

class $$NotificationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueReason => $composableBuilder(
    column: $table.dueReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleKey => $composableBuilder(
    column: $table.cycleKey,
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
}

class $$NotificationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get planItemId => $composableBuilder(
    column: $table.planItemId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dueReason =>
      $composableBuilder(column: $table.dueReason, builder: (column) => column);

  GeneratedColumn<String> get cycleKey =>
      $composableBuilder(column: $table.cycleKey, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotificationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationRecordsTable,
          NotificationRecord,
          $$NotificationRecordsTableFilterComposer,
          $$NotificationRecordsTableOrderingComposer,
          $$NotificationRecordsTableAnnotationComposer,
          $$NotificationRecordsTableCreateCompanionBuilder,
          $$NotificationRecordsTableUpdateCompanionBuilder,
          (
            NotificationRecord,
            BaseReferences<
              _$AppDatabase,
              $NotificationRecordsTable,
              NotificationRecord
            >,
          ),
          NotificationRecord,
          PrefetchHooks Function()
        > {
  $$NotificationRecordsTableTableManager(
    _$AppDatabase db,
    $NotificationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> vehicleId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> dueReason = const Value.absent(),
                Value<String?> cycleKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordsCompanion(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                planItemId: planItemId,
                title: title,
                body: body,
                status: status,
                dueReason: dueReason,
                cycleKey: cycleKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String?> vehicleId = const Value.absent(),
                Value<String?> planItemId = const Value.absent(),
                required String title,
                required String body,
                Value<String> status = const Value.absent(),
                Value<String?> dueReason = const Value.absent(),
                Value<String?> cycleKey = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordsCompanion.insert(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                planItemId: planItemId,
                title: title,
                body: body,
                status: status,
                dueReason: dueReason,
                cycleKey: cycleKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationRecordsTable, NotificationRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $NotificationRecordsTable,
                    NotificationRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationRecordsTable,
      NotificationRecord,
      $$NotificationRecordsTableFilterComposer,
      $$NotificationRecordsTableOrderingComposer,
      $$NotificationRecordsTableAnnotationComposer,
      $$NotificationRecordsTableCreateCompanionBuilder,
      $$NotificationRecordsTableUpdateCompanionBuilder,
      (
        NotificationRecord,
        BaseReferences<
          _$AppDatabase,
          $NotificationRecordsTable,
          NotificationRecord
        >,
      ),
      NotificationRecord,
      PrefetchHooks Function()
    >;
typedef $$VehicleShareRecordsTableCreateCompanionBuilder =
    VehicleShareRecordsCompanion Function({
      required String id,
      required String vehicleId,
      required String userId,
      Value<String?> grantedBy,
      required String accessLevel,
      Value<String> status,
      Value<String?> invitedEmail,
      Value<String?> shareCode,
      Value<String?> displayName,
      Value<String?> email,
      Value<DateTime?> acceptedAt,
      required DateTime createdAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });
typedef $$VehicleShareRecordsTableUpdateCompanionBuilder =
    VehicleShareRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> userId,
      Value<String?> grantedBy,
      Value<String> accessLevel,
      Value<String> status,
      Value<String?> invitedEmail,
      Value<String?> shareCode,
      Value<String?> displayName,
      Value<String?> email,
      Value<DateTime?> acceptedAt,
      Value<DateTime> createdAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });

class $$VehicleShareRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleShareRecordsTable> {
  $$VehicleShareRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grantedBy => $composableBuilder(
    column: $table.grantedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareCode => $composableBuilder(
    column: $table.shareCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleShareRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleShareRecordsTable> {
  $$VehicleShareRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grantedBy => $composableBuilder(
    column: $table.grantedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareCode => $composableBuilder(
    column: $table.shareCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleShareRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleShareRecordsTable> {
  $$VehicleShareRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get grantedBy =>
      $composableBuilder(column: $table.grantedBy, builder: (column) => column);

  GeneratedColumn<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shareCode =>
      $composableBuilder(column: $table.shareCode, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$VehicleShareRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleShareRecordsTable,
          VehicleShareRecord,
          $$VehicleShareRecordsTableFilterComposer,
          $$VehicleShareRecordsTableOrderingComposer,
          $$VehicleShareRecordsTableAnnotationComposer,
          $$VehicleShareRecordsTableCreateCompanionBuilder,
          $$VehicleShareRecordsTableUpdateCompanionBuilder,
          (
            VehicleShareRecord,
            BaseReferences<
              _$AppDatabase,
              $VehicleShareRecordsTable,
              VehicleShareRecord
            >,
          ),
          VehicleShareRecord,
          PrefetchHooks Function()
        > {
  $$VehicleShareRecordsTableTableManager(
    _$AppDatabase db,
    $VehicleShareRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleShareRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehicleShareRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VehicleShareRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> grantedBy = const Value.absent(),
                Value<String> accessLevel = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> invitedEmail = const Value.absent(),
                Value<String?> shareCode = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleShareRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                userId: userId,
                grantedBy: grantedBy,
                accessLevel: accessLevel,
                status: status,
                invitedEmail: invitedEmail,
                shareCode: shareCode,
                displayName: displayName,
                email: email,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String userId,
                Value<String?> grantedBy = const Value.absent(),
                required String accessLevel,
                Value<String> status = const Value.absent(),
                Value<String?> invitedEmail = const Value.absent(),
                Value<String?> shareCode = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                required DateTime createdAt,
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleShareRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                userId: userId,
                grantedBy: grantedBy,
                accessLevel: accessLevel,
                status: status,
                invitedEmail: invitedEmail,
                shareCode: shareCode,
                displayName: displayName,
                email: email,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehicleShareRecordsTable, VehicleShareRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleShareRecordsTable,
                    VehicleShareRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleShareRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleShareRecordsTable,
      VehicleShareRecord,
      $$VehicleShareRecordsTableFilterComposer,
      $$VehicleShareRecordsTableOrderingComposer,
      $$VehicleShareRecordsTableAnnotationComposer,
      $$VehicleShareRecordsTableCreateCompanionBuilder,
      $$VehicleShareRecordsTableUpdateCompanionBuilder,
      (
        VehicleShareRecord,
        BaseReferences<
          _$AppDatabase,
          $VehicleShareRecordsTable,
          VehicleShareRecord
        >,
      ),
      VehicleShareRecord,
      PrefetchHooks Function()
    >;
typedef $$VehicleShareInvitationRecordsTableCreateCompanionBuilder =
    VehicleShareInvitationRecordsCompanion Function({
      required String id,
      required String vehicleId,
      Value<String?> invitedEmail,
      required String invitedBy,
      required String accessLevel,
      Value<String?> shareCode,
      required DateTime expiresAt,
      Value<DateTime?> acceptedAt,
      required DateTime createdAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });
typedef $$VehicleShareInvitationRecordsTableUpdateCompanionBuilder =
    VehicleShareInvitationRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String?> invitedEmail,
      Value<String> invitedBy,
      Value<String> accessLevel,
      Value<String?> shareCode,
      Value<DateTime> expiresAt,
      Value<DateTime?> acceptedAt,
      Value<DateTime> createdAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });

class $$VehicleShareInvitationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $VehicleShareInvitationRecordsTable> {
  $$VehicleShareInvitationRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invitedBy => $composableBuilder(
    column: $table.invitedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareCode => $composableBuilder(
    column: $table.shareCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehicleShareInvitationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $VehicleShareInvitationRecordsTable> {
  $$VehicleShareInvitationRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invitedBy => $composableBuilder(
    column: $table.invitedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareCode => $composableBuilder(
    column: $table.shareCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehicleShareInvitationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehicleShareInvitationRecordsTable> {
  $$VehicleShareInvitationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get invitedEmail => $composableBuilder(
    column: $table.invitedEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invitedBy =>
      $composableBuilder(column: $table.invitedBy, builder: (column) => column);

  GeneratedColumn<String> get accessLevel => $composableBuilder(
    column: $table.accessLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shareCode =>
      $composableBuilder(column: $table.shareCode, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$VehicleShareInvitationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehicleShareInvitationRecordsTable,
          VehicleShareInvitationRecord,
          $$VehicleShareInvitationRecordsTableFilterComposer,
          $$VehicleShareInvitationRecordsTableOrderingComposer,
          $$VehicleShareInvitationRecordsTableAnnotationComposer,
          $$VehicleShareInvitationRecordsTableCreateCompanionBuilder,
          $$VehicleShareInvitationRecordsTableUpdateCompanionBuilder,
          (
            VehicleShareInvitationRecord,
            BaseReferences<
              _$AppDatabase,
              $VehicleShareInvitationRecordsTable,
              VehicleShareInvitationRecord
            >,
          ),
          VehicleShareInvitationRecord,
          PrefetchHooks Function()
        > {
  $$VehicleShareInvitationRecordsTableTableManager(
    _$AppDatabase db,
    $VehicleShareInvitationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehicleShareInvitationRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VehicleShareInvitationRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VehicleShareInvitationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String?> invitedEmail = const Value.absent(),
                Value<String> invitedBy = const Value.absent(),
                Value<String> accessLevel = const Value.absent(),
                Value<String?> shareCode = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<DateTime?> acceptedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleShareInvitationRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                invitedEmail: invitedEmail,
                invitedBy: invitedBy,
                accessLevel: accessLevel,
                shareCode: shareCode,
                expiresAt: expiresAt,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                Value<String?> invitedEmail = const Value.absent(),
                required String invitedBy,
                required String accessLevel,
                Value<String?> shareCode = const Value.absent(),
                required DateTime expiresAt,
                Value<DateTime?> acceptedAt = const Value.absent(),
                required DateTime createdAt,
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehicleShareInvitationRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                invitedEmail: invitedEmail,
                invitedBy: invitedBy,
                accessLevel: accessLevel,
                shareCode: shareCode,
                expiresAt: expiresAt,
                acceptedAt: acceptedAt,
                createdAt: createdAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VehicleShareInvitationRecordsTable,
                    VehicleShareInvitationRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VehicleShareInvitationRecordsTable,
                    VehicleShareInvitationRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehicleShareInvitationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehicleShareInvitationRecordsTable,
      VehicleShareInvitationRecord,
      $$VehicleShareInvitationRecordsTableFilterComposer,
      $$VehicleShareInvitationRecordsTableOrderingComposer,
      $$VehicleShareInvitationRecordsTableAnnotationComposer,
      $$VehicleShareInvitationRecordsTableCreateCompanionBuilder,
      $$VehicleShareInvitationRecordsTableUpdateCompanionBuilder,
      (
        VehicleShareInvitationRecord,
        BaseReferences<
          _$AppDatabase,
          $VehicleShareInvitationRecordsTable,
          VehicleShareInvitationRecord
        >,
      ),
      VehicleShareInvitationRecord,
      PrefetchHooks Function()
    >;
typedef $$DrivingLicenseRecordsTableCreateCompanionBuilder =
    DrivingLicenseRecordsCompanion Function({
      required String id,
      required String userId,
      Value<String?> licenseNumber,
      required DateTime expiryDate,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });
typedef $$DrivingLicenseRecordsTableUpdateCompanionBuilder =
    DrivingLicenseRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String?> licenseNumber,
      Value<DateTime> expiryDate,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String?> syncedAt,
      Value<int> rowid,
    });

class $$DrivingLicenseRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DrivingLicenseRecordsTable> {
  $$DrivingLicenseRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseNumber => $composableBuilder(
    column: $table.licenseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrivingLicenseRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrivingLicenseRecordsTable> {
  $$DrivingLicenseRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseNumber => $composableBuilder(
    column: $table.licenseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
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

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrivingLicenseRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrivingLicenseRecordsTable> {
  $$DrivingLicenseRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get licenseNumber => $composableBuilder(
    column: $table.licenseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$DrivingLicenseRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrivingLicenseRecordsTable,
          DrivingLicenseRecord,
          $$DrivingLicenseRecordsTableFilterComposer,
          $$DrivingLicenseRecordsTableOrderingComposer,
          $$DrivingLicenseRecordsTableAnnotationComposer,
          $$DrivingLicenseRecordsTableCreateCompanionBuilder,
          $$DrivingLicenseRecordsTableUpdateCompanionBuilder,
          (
            DrivingLicenseRecord,
            BaseReferences<
              _$AppDatabase,
              $DrivingLicenseRecordsTable,
              DrivingLicenseRecord
            >,
          ),
          DrivingLicenseRecord,
          PrefetchHooks Function()
        > {
  $$DrivingLicenseRecordsTableTableManager(
    _$AppDatabase db,
    $DrivingLicenseRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrivingLicenseRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DrivingLicenseRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DrivingLicenseRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> licenseNumber = const Value.absent(),
                Value<DateTime> expiryDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrivingLicenseRecordsCompanion(
                id: id,
                userId: userId,
                licenseNumber: licenseNumber,
                expiryDate: expiryDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String?> licenseNumber = const Value.absent(),
                required DateTime expiryDate,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrivingLicenseRecordsCompanion.insert(
                id: id,
                userId: userId,
                licenseNumber: licenseNumber,
                expiryDate: expiryDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DrivingLicenseRecordsTable,
                    DrivingLicenseRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DrivingLicenseRecordsTable,
                    DrivingLicenseRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrivingLicenseRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrivingLicenseRecordsTable,
      DrivingLicenseRecord,
      $$DrivingLicenseRecordsTableFilterComposer,
      $$DrivingLicenseRecordsTableOrderingComposer,
      $$DrivingLicenseRecordsTableAnnotationComposer,
      $$DrivingLicenseRecordsTableCreateCompanionBuilder,
      $$DrivingLicenseRecordsTableUpdateCompanionBuilder,
      (
        DrivingLicenseRecord,
        BaseReferences<
          _$AppDatabase,
          $DrivingLicenseRecordsTable,
          DrivingLicenseRecord
        >,
      ),
      DrivingLicenseRecord,
      PrefetchHooks Function()
    >;
typedef $$DocumentRecordsTableCreateCompanionBuilder =
    DocumentRecordsCompanion Function({
      required String id,
      required String vehicleId,
      required String name,
      required String category,
      Value<String?> notes,
      Value<String> linksJson,
      Value<DateTime?> expiresOn,
      Value<String?> localFilePath,
      Value<String?> mediaId,
      Value<String?> createdBy,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DocumentRecordsTableUpdateCompanionBuilder =
    DocumentRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> name,
      Value<String> category,
      Value<String?> notes,
      Value<String> linksJson,
      Value<DateTime?> expiresOn,
      Value<String?> localFilePath,
      Value<String?> mediaId,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DocumentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentRecordsTable> {
  $$DocumentRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linksJson => $composableBuilder(
    column: $table.linksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DocumentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentRecordsTable> {
  $$DocumentRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linksJson => $composableBuilder(
    column: $table.linksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentRecordsTable> {
  $$DocumentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get linksJson =>
      $composableBuilder(column: $table.linksJson, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get localFilePath => $composableBuilder(
    column: $table.localFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DocumentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentRecordsTable,
          DocumentRecord,
          $$DocumentRecordsTableFilterComposer,
          $$DocumentRecordsTableOrderingComposer,
          $$DocumentRecordsTableAnnotationComposer,
          $$DocumentRecordsTableCreateCompanionBuilder,
          $$DocumentRecordsTableUpdateCompanionBuilder,
          (
            DocumentRecord,
            BaseReferences<
              _$AppDatabase,
              $DocumentRecordsTable,
              DocumentRecord
            >,
          ),
          DocumentRecord,
          PrefetchHooks Function()
        > {
  $$DocumentRecordsTableTableManager(
    _$AppDatabase db,
    $DocumentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> linksJson = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                name: name,
                category: category,
                notes: notes,
                linksJson: linksJson,
                expiresOn: expiresOn,
                localFilePath: localFilePath,
                mediaId: mediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String name,
                required String category,
                Value<String?> notes = const Value.absent(),
                Value<String> linksJson = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String?> localFilePath = const Value.absent(),
                Value<String?> mediaId = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                name: name,
                category: category,
                notes: notes,
                linksJson: linksJson,
                expiresOn: expiresOn,
                localFilePath: localFilePath,
                mediaId: mediaId,
                createdBy: createdBy,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentRecordsTable, DocumentRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DocumentRecordsTable,
                    DocumentRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DocumentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentRecordsTable,
      DocumentRecord,
      $$DocumentRecordsTableFilterComposer,
      $$DocumentRecordsTableOrderingComposer,
      $$DocumentRecordsTableAnnotationComposer,
      $$DocumentRecordsTableCreateCompanionBuilder,
      $$DocumentRecordsTableUpdateCompanionBuilder,
      (
        DocumentRecord,
        BaseReferences<_$AppDatabase, $DocumentRecordsTable, DocumentRecord>,
      ),
      DocumentRecord,
      PrefetchHooks Function()
    >;
typedef $$MaintenanceCatalogRecordsTableCreateCompanionBuilder =
    MaintenanceCatalogRecordsCompanion Function({
      required String id,
      required String catalogKey,
      required String name,
      Value<int?> intervalDays,
      Value<double?> intervalDistance,
      required String fuelTypes,
      Value<int> sortOrder,
      Value<bool> enabled,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MaintenanceCatalogRecordsTableUpdateCompanionBuilder =
    MaintenanceCatalogRecordsCompanion Function({
      Value<String> id,
      Value<String> catalogKey,
      Value<String> name,
      Value<int?> intervalDays,
      Value<double?> intervalDistance,
      Value<String> fuelTypes,
      Value<int> sortOrder,
      Value<bool> enabled,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$MaintenanceCatalogRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceCatalogRecordsTable> {
  $$MaintenanceCatalogRecordsTableFilterComposer({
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

  ColumnFilters<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelTypes => $composableBuilder(
    column: $table.fuelTypes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaintenanceCatalogRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceCatalogRecordsTable> {
  $$MaintenanceCatalogRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelTypes => $composableBuilder(
    column: $table.fuelTypes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaintenanceCatalogRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceCatalogRecordsTable> {
  $$MaintenanceCatalogRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get catalogKey => $composableBuilder(
    column: $table.catalogKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get intervalDistance => $composableBuilder(
    column: $table.intervalDistance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelTypes =>
      $composableBuilder(column: $table.fuelTypes, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MaintenanceCatalogRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaintenanceCatalogRecordsTable,
          MaintenanceCatalogRecord,
          $$MaintenanceCatalogRecordsTableFilterComposer,
          $$MaintenanceCatalogRecordsTableOrderingComposer,
          $$MaintenanceCatalogRecordsTableAnnotationComposer,
          $$MaintenanceCatalogRecordsTableCreateCompanionBuilder,
          $$MaintenanceCatalogRecordsTableUpdateCompanionBuilder,
          (
            MaintenanceCatalogRecord,
            BaseReferences<
              _$AppDatabase,
              $MaintenanceCatalogRecordsTable,
              MaintenanceCatalogRecord
            >,
          ),
          MaintenanceCatalogRecord,
          PrefetchHooks Function()
        > {
  $$MaintenanceCatalogRecordsTableTableManager(
    _$AppDatabase db,
    $MaintenanceCatalogRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceCatalogRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MaintenanceCatalogRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MaintenanceCatalogRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> catalogKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> intervalDays = const Value.absent(),
                Value<double?> intervalDistance = const Value.absent(),
                Value<String> fuelTypes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceCatalogRecordsCompanion(
                id: id,
                catalogKey: catalogKey,
                name: name,
                intervalDays: intervalDays,
                intervalDistance: intervalDistance,
                fuelTypes: fuelTypes,
                sortOrder: sortOrder,
                enabled: enabled,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String catalogKey,
                required String name,
                Value<int?> intervalDays = const Value.absent(),
                Value<double?> intervalDistance = const Value.absent(),
                required String fuelTypes,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceCatalogRecordsCompanion.insert(
                id: id,
                catalogKey: catalogKey,
                name: name,
                intervalDays: intervalDays,
                intervalDistance: intervalDistance,
                fuelTypes: fuelTypes,
                sortOrder: sortOrder,
                enabled: enabled,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MaintenanceCatalogRecordsTable,
                    MaintenanceCatalogRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MaintenanceCatalogRecordsTable,
                    MaintenanceCatalogRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaintenanceCatalogRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaintenanceCatalogRecordsTable,
      MaintenanceCatalogRecord,
      $$MaintenanceCatalogRecordsTableFilterComposer,
      $$MaintenanceCatalogRecordsTableOrderingComposer,
      $$MaintenanceCatalogRecordsTableAnnotationComposer,
      $$MaintenanceCatalogRecordsTableCreateCompanionBuilder,
      $$MaintenanceCatalogRecordsTableUpdateCompanionBuilder,
      (
        MaintenanceCatalogRecord,
        BaseReferences<
          _$AppDatabase,
          $MaintenanceCatalogRecordsTable,
          MaintenanceCatalogRecord
        >,
      ),
      MaintenanceCatalogRecord,
      PrefetchHooks Function()
    >;
typedef $$NoteRecordsTableCreateCompanionBuilder =
    NoteRecordsCompanion Function({
      required String id,
      required String userId,
      Value<String> title,
      Value<String> body,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$NoteRecordsTableUpdateCompanionBuilder =
    NoteRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> title,
      Value<String> body,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$NoteRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteRecordsTable> {
  $$NoteRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteRecordsTable> {
  $$NoteRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteRecordsTable> {
  $$NoteRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NoteRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteRecordsTable,
          NoteRecord,
          $$NoteRecordsTableFilterComposer,
          $$NoteRecordsTableOrderingComposer,
          $$NoteRecordsTableAnnotationComposer,
          $$NoteRecordsTableCreateCompanionBuilder,
          $$NoteRecordsTableUpdateCompanionBuilder,
          (
            NoteRecord,
            BaseReferences<_$AppDatabase, $NoteRecordsTable, NoteRecord>,
          ),
          NoteRecord,
          PrefetchHooks Function()
        > {
  $$NoteRecordsTableTableManager(_$AppDatabase db, $NoteRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteRecordsCompanion(
                id: id,
                userId: userId,
                title: title,
                body: body,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteRecordsCompanion.insert(
                id: id,
                userId: userId,
                title: title,
                body: body,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteRecordsTable, NoteRecord>(table),
                  BaseReferences<_$AppDatabase, $NoteRecordsTable, NoteRecord>(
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

typedef $$NoteRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteRecordsTable,
      NoteRecord,
      $$NoteRecordsTableFilterComposer,
      $$NoteRecordsTableOrderingComposer,
      $$NoteRecordsTableAnnotationComposer,
      $$NoteRecordsTableCreateCompanionBuilder,
      $$NoteRecordsTableUpdateCompanionBuilder,
      (
        NoteRecord,
        BaseReferences<_$AppDatabase, $NoteRecordsTable, NoteRecord>,
      ),
      NoteRecord,
      PrefetchHooks Function()
    >;
typedef $$WarrantyRecordsTableCreateCompanionBuilder =
    WarrantyRecordsCompanion Function({
      required String id,
      required String vehicleId,
      Value<DateTime?> saleDate,
      Value<double?> saleMileageKm,
      Value<String> status,
      Value<String> termsJson,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$WarrantyRecordsTableUpdateCompanionBuilder =
    WarrantyRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<DateTime?> saleDate,
      Value<double?> saleMileageKm,
      Value<String> status,
      Value<String> termsJson,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$WarrantyRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $WarrantyRecordsTable> {
  $$WarrantyRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saleMileageKm => $composableBuilder(
    column: $table.saleMileageKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termsJson => $composableBuilder(
    column: $table.termsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WarrantyRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WarrantyRecordsTable> {
  $$WarrantyRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saleMileageKm => $composableBuilder(
    column: $table.saleMileageKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termsJson => $composableBuilder(
    column: $table.termsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WarrantyRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WarrantyRecordsTable> {
  $$WarrantyRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<DateTime> get saleDate =>
      $composableBuilder(column: $table.saleDate, builder: (column) => column);

  GeneratedColumn<double> get saleMileageKm => $composableBuilder(
    column: $table.saleMileageKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get termsJson =>
      $composableBuilder(column: $table.termsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WarrantyRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WarrantyRecordsTable,
          WarrantyRecord,
          $$WarrantyRecordsTableFilterComposer,
          $$WarrantyRecordsTableOrderingComposer,
          $$WarrantyRecordsTableAnnotationComposer,
          $$WarrantyRecordsTableCreateCompanionBuilder,
          $$WarrantyRecordsTableUpdateCompanionBuilder,
          (
            WarrantyRecord,
            BaseReferences<
              _$AppDatabase,
              $WarrantyRecordsTable,
              WarrantyRecord
            >,
          ),
          WarrantyRecord,
          PrefetchHooks Function()
        > {
  $$WarrantyRecordsTableTableManager(
    _$AppDatabase db,
    $WarrantyRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WarrantyRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WarrantyRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WarrantyRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<DateTime?> saleDate = const Value.absent(),
                Value<double?> saleMileageKm = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> termsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WarrantyRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                saleDate: saleDate,
                saleMileageKm: saleMileageKm,
                status: status,
                termsJson: termsJson,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                Value<DateTime?> saleDate = const Value.absent(),
                Value<double?> saleMileageKm = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> termsJson = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WarrantyRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                saleDate: saleDate,
                saleMileageKm: saleMileageKm,
                status: status,
                termsJson: termsJson,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WarrantyRecordsTable, WarrantyRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WarrantyRecordsTable,
                    WarrantyRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WarrantyRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WarrantyRecordsTable,
      WarrantyRecord,
      $$WarrantyRecordsTableFilterComposer,
      $$WarrantyRecordsTableOrderingComposer,
      $$WarrantyRecordsTableAnnotationComposer,
      $$WarrantyRecordsTableCreateCompanionBuilder,
      $$WarrantyRecordsTableUpdateCompanionBuilder,
      (
        WarrantyRecord,
        BaseReferences<_$AppDatabase, $WarrantyRecordsTable, WarrantyRecord>,
      ),
      WarrantyRecord,
      PrefetchHooks Function()
    >;
typedef $$HandoverReceiptRecordsTableCreateCompanionBuilder =
    HandoverReceiptRecordsCompanion Function({
      required String id,
      required String vehicleId,
      required String buyerUserId,
      Value<String?> transferredVehicleId,
      Value<DateTime?> saleDate,
      Value<double?> currentMileageKm,
      Value<String> planItemIdsJson,
      Value<String?> warrantyInstanceId,
      Value<String> status,
      Value<DateTime?> completedAt,
      required DateTime updatedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$HandoverReceiptRecordsTableUpdateCompanionBuilder =
    HandoverReceiptRecordsCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> buyerUserId,
      Value<String?> transferredVehicleId,
      Value<DateTime?> saleDate,
      Value<double?> currentMileageKm,
      Value<String> planItemIdsJson,
      Value<String?> warrantyInstanceId,
      Value<String> status,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$HandoverReceiptRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $HandoverReceiptRecordsTable> {
  $$HandoverReceiptRecordsTableFilterComposer({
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

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerUserId => $composableBuilder(
    column: $table.buyerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transferredVehicleId => $composableBuilder(
    column: $table.transferredVehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentMileageKm => $composableBuilder(
    column: $table.currentMileageKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planItemIdsJson => $composableBuilder(
    column: $table.planItemIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warrantyInstanceId => $composableBuilder(
    column: $table.warrantyInstanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HandoverReceiptRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $HandoverReceiptRecordsTable> {
  $$HandoverReceiptRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerUserId => $composableBuilder(
    column: $table.buyerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transferredVehicleId => $composableBuilder(
    column: $table.transferredVehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentMileageKm => $composableBuilder(
    column: $table.currentMileageKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planItemIdsJson => $composableBuilder(
    column: $table.planItemIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warrantyInstanceId => $composableBuilder(
    column: $table.warrantyInstanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HandoverReceiptRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HandoverReceiptRecordsTable> {
  $$HandoverReceiptRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get buyerUserId => $composableBuilder(
    column: $table.buyerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transferredVehicleId => $composableBuilder(
    column: $table.transferredVehicleId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get saleDate =>
      $composableBuilder(column: $table.saleDate, builder: (column) => column);

  GeneratedColumn<double> get currentMileageKm => $composableBuilder(
    column: $table.currentMileageKm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planItemIdsJson => $composableBuilder(
    column: $table.planItemIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get warrantyInstanceId => $composableBuilder(
    column: $table.warrantyInstanceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HandoverReceiptRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HandoverReceiptRecordsTable,
          HandoverReceiptRecord,
          $$HandoverReceiptRecordsTableFilterComposer,
          $$HandoverReceiptRecordsTableOrderingComposer,
          $$HandoverReceiptRecordsTableAnnotationComposer,
          $$HandoverReceiptRecordsTableCreateCompanionBuilder,
          $$HandoverReceiptRecordsTableUpdateCompanionBuilder,
          (
            HandoverReceiptRecord,
            BaseReferences<
              _$AppDatabase,
              $HandoverReceiptRecordsTable,
              HandoverReceiptRecord
            >,
          ),
          HandoverReceiptRecord,
          PrefetchHooks Function()
        > {
  $$HandoverReceiptRecordsTableTableManager(
    _$AppDatabase db,
    $HandoverReceiptRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HandoverReceiptRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HandoverReceiptRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HandoverReceiptRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> buyerUserId = const Value.absent(),
                Value<String?> transferredVehicleId = const Value.absent(),
                Value<DateTime?> saleDate = const Value.absent(),
                Value<double?> currentMileageKm = const Value.absent(),
                Value<String> planItemIdsJson = const Value.absent(),
                Value<String?> warrantyInstanceId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HandoverReceiptRecordsCompanion(
                id: id,
                vehicleId: vehicleId,
                buyerUserId: buyerUserId,
                transferredVehicleId: transferredVehicleId,
                saleDate: saleDate,
                currentMileageKm: currentMileageKm,
                planItemIdsJson: planItemIdsJson,
                warrantyInstanceId: warrantyInstanceId,
                status: status,
                completedAt: completedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String buyerUserId,
                Value<String?> transferredVehicleId = const Value.absent(),
                Value<DateTime?> saleDate = const Value.absent(),
                Value<double?> currentMileageKm = const Value.absent(),
                Value<String> planItemIdsJson = const Value.absent(),
                Value<String?> warrantyInstanceId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime updatedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HandoverReceiptRecordsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                buyerUserId: buyerUserId,
                transferredVehicleId: transferredVehicleId,
                saleDate: saleDate,
                currentMileageKm: currentMileageKm,
                planItemIdsJson: planItemIdsJson,
                warrantyInstanceId: warrantyInstanceId,
                status: status,
                completedAt: completedAt,
                updatedAt: updatedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $HandoverReceiptRecordsTable,
                    HandoverReceiptRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HandoverReceiptRecordsTable,
                    HandoverReceiptRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HandoverReceiptRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HandoverReceiptRecordsTable,
      HandoverReceiptRecord,
      $$HandoverReceiptRecordsTableFilterComposer,
      $$HandoverReceiptRecordsTableOrderingComposer,
      $$HandoverReceiptRecordsTableAnnotationComposer,
      $$HandoverReceiptRecordsTableCreateCompanionBuilder,
      $$HandoverReceiptRecordsTableUpdateCompanionBuilder,
      (
        HandoverReceiptRecord,
        BaseReferences<
          _$AppDatabase,
          $HandoverReceiptRecordsTable,
          HandoverReceiptRecord
        >,
      ),
      HandoverReceiptRecord,
      PrefetchHooks Function()
    >;
typedef $$TripRecordsTableCreateCompanionBuilder =
    TripRecordsCompanion Function({
      required String id,
      required String userId,
      required String vehicleId,
      Value<String?> origin,
      Value<String?> driverLabel,
      Value<String?> note,
      required String destination,
      required String purpose,
      Value<bool?> billable,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      required double startOdometer,
      Value<double?> endOdometer,
      required String odometerUnit,
      Value<int> revision,
      Value<String?> routeRunId,
      Value<int?> routeRunRevision,
      Value<String> expenseLinks,
      Value<DateTime?> voidedAt,
      required String syncStatus,
      Value<int> rowid,
    });
typedef $$TripRecordsTableUpdateCompanionBuilder =
    TripRecordsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> vehicleId,
      Value<String?> origin,
      Value<String?> driverLabel,
      Value<String?> note,
      Value<String> destination,
      Value<String> purpose,
      Value<bool?> billable,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<double> startOdometer,
      Value<double?> endOdometer,
      Value<String> odometerUnit,
      Value<int> revision,
      Value<String?> routeRunId,
      Value<int?> routeRunRevision,
      Value<String> expenseLinks,
      Value<DateTime?> voidedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$TripRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driverLabel => $composableBuilder(
    column: $table.driverLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get billable => $composableBuilder(
    column: $table.billable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startOdometer => $composableBuilder(
    column: $table.startOdometer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endOdometer => $composableBuilder(
    column: $table.endOdometer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get odometerUnit => $composableBuilder(
    column: $table.odometerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeRunId => $composableBuilder(
    column: $table.routeRunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get routeRunRevision => $composableBuilder(
    column: $table.routeRunRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseLinks => $composableBuilder(
    column: $table.expenseLinks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driverLabel => $composableBuilder(
    column: $table.driverLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get billable => $composableBuilder(
    column: $table.billable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startOdometer => $composableBuilder(
    column: $table.startOdometer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endOdometer => $composableBuilder(
    column: $table.endOdometer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get odometerUnit => $composableBuilder(
    column: $table.odometerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeRunId => $composableBuilder(
    column: $table.routeRunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get routeRunRevision => $composableBuilder(
    column: $table.routeRunRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseLinks => $composableBuilder(
    column: $table.expenseLinks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get voidedAt => $composableBuilder(
    column: $table.voidedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripRecordsTable> {
  $$TripRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get driverLabel => $composableBuilder(
    column: $table.driverLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<bool> get billable =>
      $composableBuilder(column: $table.billable, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get startOdometer => $composableBuilder(
    column: $table.startOdometer,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endOdometer => $composableBuilder(
    column: $table.endOdometer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get odometerUnit => $composableBuilder(
    column: $table.odometerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get routeRunId => $composableBuilder(
    column: $table.routeRunId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get routeRunRevision => $composableBuilder(
    column: $table.routeRunRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expenseLinks => $composableBuilder(
    column: $table.expenseLinks,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$TripRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripRecordsTable,
          TripRecord,
          $$TripRecordsTableFilterComposer,
          $$TripRecordsTableOrderingComposer,
          $$TripRecordsTableAnnotationComposer,
          $$TripRecordsTableCreateCompanionBuilder,
          $$TripRecordsTableUpdateCompanionBuilder,
          (
            TripRecord,
            BaseReferences<_$AppDatabase, $TripRecordsTable, TripRecord>,
          ),
          TripRecord,
          PrefetchHooks Function()
        > {
  $$TripRecordsTableTableManager(_$AppDatabase db, $TripRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String?> driverLabel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> destination = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<bool?> billable = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> startOdometer = const Value.absent(),
                Value<double?> endOdometer = const Value.absent(),
                Value<String> odometerUnit = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<String?> routeRunId = const Value.absent(),
                Value<int?> routeRunRevision = const Value.absent(),
                Value<String> expenseLinks = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripRecordsCompanion(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                origin: origin,
                driverLabel: driverLabel,
                note: note,
                destination: destination,
                purpose: purpose,
                billable: billable,
                startedAt: startedAt,
                endedAt: endedAt,
                startOdometer: startOdometer,
                endOdometer: endOdometer,
                odometerUnit: odometerUnit,
                revision: revision,
                routeRunId: routeRunId,
                routeRunRevision: routeRunRevision,
                expenseLinks: expenseLinks,
                voidedAt: voidedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String vehicleId,
                Value<String?> origin = const Value.absent(),
                Value<String?> driverLabel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String destination,
                required String purpose,
                Value<bool?> billable = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                required double startOdometer,
                Value<double?> endOdometer = const Value.absent(),
                required String odometerUnit,
                Value<int> revision = const Value.absent(),
                Value<String?> routeRunId = const Value.absent(),
                Value<int?> routeRunRevision = const Value.absent(),
                Value<String> expenseLinks = const Value.absent(),
                Value<DateTime?> voidedAt = const Value.absent(),
                required String syncStatus,
                Value<int> rowid = const Value.absent(),
              }) => TripRecordsCompanion.insert(
                id: id,
                userId: userId,
                vehicleId: vehicleId,
                origin: origin,
                driverLabel: driverLabel,
                note: note,
                destination: destination,
                purpose: purpose,
                billable: billable,
                startedAt: startedAt,
                endedAt: endedAt,
                startOdometer: startOdometer,
                endOdometer: endOdometer,
                odometerUnit: odometerUnit,
                revision: revision,
                routeRunId: routeRunId,
                routeRunRevision: routeRunRevision,
                expenseLinks: expenseLinks,
                voidedAt: voidedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripRecordsTable, TripRecord>(table),
                  BaseReferences<_$AppDatabase, $TripRecordsTable, TripRecord>(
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

typedef $$TripRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripRecordsTable,
      TripRecord,
      $$TripRecordsTableFilterComposer,
      $$TripRecordsTableOrderingComposer,
      $$TripRecordsTableAnnotationComposer,
      $$TripRecordsTableCreateCompanionBuilder,
      $$TripRecordsTableUpdateCompanionBuilder,
      (
        TripRecord,
        BaseReferences<_$AppDatabase, $TripRecordsTable, TripRecord>,
      ),
      TripRecord,
      PrefetchHooks Function()
    >;
typedef $$TripGpsJobsTableCreateCompanionBuilder =
    TripGpsJobsCompanion Function({
      required String tripId,
      required String userId,
      required String state,
      Value<bool> interrupted,
      required DateTime createdAt,
      Value<String?> summary,
      Value<int> rowid,
    });
typedef $$TripGpsJobsTableUpdateCompanionBuilder =
    TripGpsJobsCompanion Function({
      Value<String> tripId,
      Value<String> userId,
      Value<String> state,
      Value<bool> interrupted,
      Value<DateTime> createdAt,
      Value<String?> summary,
      Value<int> rowid,
    });

class $$TripGpsJobsTableFilterComposer
    extends Composer<_$AppDatabase, $TripGpsJobsTable> {
  $$TripGpsJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripGpsJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripGpsJobsTable> {
  $$TripGpsJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripGpsJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripGpsJobsTable> {
  $$TripGpsJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);
}

class $$TripGpsJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripGpsJobsTable,
          TripGpsJob,
          $$TripGpsJobsTableFilterComposer,
          $$TripGpsJobsTableOrderingComposer,
          $$TripGpsJobsTableAnnotationComposer,
          $$TripGpsJobsTableCreateCompanionBuilder,
          $$TripGpsJobsTableUpdateCompanionBuilder,
          (
            TripGpsJob,
            BaseReferences<_$AppDatabase, $TripGpsJobsTable, TripGpsJob>,
          ),
          TripGpsJob,
          PrefetchHooks Function()
        > {
  $$TripGpsJobsTableTableManager(_$AppDatabase db, $TripGpsJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripGpsJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripGpsJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripGpsJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tripId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<bool> interrupted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripGpsJobsCompanion(
                tripId: tripId,
                userId: userId,
                state: state,
                interrupted: interrupted,
                createdAt: createdAt,
                summary: summary,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tripId,
                required String userId,
                required String state,
                Value<bool> interrupted = const Value.absent(),
                required DateTime createdAt,
                Value<String?> summary = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripGpsJobsCompanion.insert(
                tripId: tripId,
                userId: userId,
                state: state,
                interrupted: interrupted,
                createdAt: createdAt,
                summary: summary,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripGpsJobsTable, TripGpsJob>(table),
                  BaseReferences<_$AppDatabase, $TripGpsJobsTable, TripGpsJob>(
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

typedef $$TripGpsJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripGpsJobsTable,
      TripGpsJob,
      $$TripGpsJobsTableFilterComposer,
      $$TripGpsJobsTableOrderingComposer,
      $$TripGpsJobsTableAnnotationComposer,
      $$TripGpsJobsTableCreateCompanionBuilder,
      $$TripGpsJobsTableUpdateCompanionBuilder,
      (
        TripGpsJob,
        BaseReferences<_$AppDatabase, $TripGpsJobsTable, TripGpsJob>,
      ),
      TripGpsJob,
      PrefetchHooks Function()
    >;
typedef $$TripGpsPointsTableCreateCompanionBuilder =
    TripGpsPointsCompanion Function({
      Value<int> id,
      required String tripId,
      required int capturedMillis,
      required double latitude,
      required double longitude,
      required double accuracy,
    });
typedef $$TripGpsPointsTableUpdateCompanionBuilder =
    TripGpsPointsCompanion Function({
      Value<int> id,
      Value<String> tripId,
      Value<int> capturedMillis,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> accuracy,
    });

class $$TripGpsPointsTableFilterComposer
    extends Composer<_$AppDatabase, $TripGpsPointsTable> {
  $$TripGpsPointsTableFilterComposer({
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

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capturedMillis => $composableBuilder(
    column: $table.capturedMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripGpsPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripGpsPointsTable> {
  $$TripGpsPointsTableOrderingComposer({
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

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedMillis => $composableBuilder(
    column: $table.capturedMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripGpsPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripGpsPointsTable> {
  $$TripGpsPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<int> get capturedMillis => $composableBuilder(
    column: $table.capturedMillis,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);
}

class $$TripGpsPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripGpsPointsTable,
          TripGpsPoint,
          $$TripGpsPointsTableFilterComposer,
          $$TripGpsPointsTableOrderingComposer,
          $$TripGpsPointsTableAnnotationComposer,
          $$TripGpsPointsTableCreateCompanionBuilder,
          $$TripGpsPointsTableUpdateCompanionBuilder,
          (
            TripGpsPoint,
            BaseReferences<_$AppDatabase, $TripGpsPointsTable, TripGpsPoint>,
          ),
          TripGpsPoint,
          PrefetchHooks Function()
        > {
  $$TripGpsPointsTableTableManager(_$AppDatabase db, $TripGpsPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripGpsPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripGpsPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripGpsPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<int> capturedMillis = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> accuracy = const Value.absent(),
              }) => TripGpsPointsCompanion(
                id: id,
                tripId: tripId,
                capturedMillis: capturedMillis,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tripId,
                required int capturedMillis,
                required double latitude,
                required double longitude,
                required double accuracy,
              }) => TripGpsPointsCompanion.insert(
                id: id,
                tripId: tripId,
                capturedMillis: capturedMillis,
                latitude: latitude,
                longitude: longitude,
                accuracy: accuracy,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripGpsPointsTable, TripGpsPoint>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TripGpsPointsTable,
                    TripGpsPoint
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripGpsPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripGpsPointsTable,
      TripGpsPoint,
      $$TripGpsPointsTableFilterComposer,
      $$TripGpsPointsTableOrderingComposer,
      $$TripGpsPointsTableAnnotationComposer,
      $$TripGpsPointsTableCreateCompanionBuilder,
      $$TripGpsPointsTableUpdateCompanionBuilder,
      (
        TripGpsPoint,
        BaseReferences<_$AppDatabase, $TripGpsPointsTable, TripGpsPoint>,
      ),
      TripGpsPoint,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$VehicleRecordsTableTableManager get vehicleRecords =>
      $$VehicleRecordsTableTableManager(_db, _db.vehicleRecords);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$PlanItemRecordsTableTableManager get planItemRecords =>
      $$PlanItemRecordsTableTableManager(_db, _db.planItemRecords);
  $$ServiceRecordRowsTableTableManager get serviceRecordRows =>
      $$ServiceRecordRowsTableTableManager(_db, _db.serviceRecordRows);
  $$ServiceLineRecordsTableTableManager get serviceLineRecords =>
      $$ServiceLineRecordsTableTableManager(_db, _db.serviceLineRecords);
  $$PartRecordsTableTableManager get partRecords =>
      $$PartRecordsTableTableManager(_db, _db.partRecords);
  $$ServicePartRecordsTableTableManager get servicePartRecords =>
      $$ServicePartRecordsTableTableManager(_db, _db.servicePartRecords);
  $$FuelTypeRecordsTableTableManager get fuelTypeRecords =>
      $$FuelTypeRecordsTableTableManager(_db, _db.fuelTypeRecords);
  $$FuelLogRecordsTableTableManager get fuelLogRecords =>
      $$FuelLogRecordsTableTableManager(_db, _db.fuelLogRecords);
  $$ExpenseRecordsTableTableManager get expenseRecords =>
      $$ExpenseRecordsTableTableManager(_db, _db.expenseRecords);
  $$ExpensePartRecordsTableTableManager get expensePartRecords =>
      $$ExpensePartRecordsTableTableManager(_db, _db.expensePartRecords);
  $$NotificationRecordsTableTableManager get notificationRecords =>
      $$NotificationRecordsTableTableManager(_db, _db.notificationRecords);
  $$VehicleShareRecordsTableTableManager get vehicleShareRecords =>
      $$VehicleShareRecordsTableTableManager(_db, _db.vehicleShareRecords);
  $$VehicleShareInvitationRecordsTableTableManager
  get vehicleShareInvitationRecords =>
      $$VehicleShareInvitationRecordsTableTableManager(
        _db,
        _db.vehicleShareInvitationRecords,
      );
  $$DrivingLicenseRecordsTableTableManager get drivingLicenseRecords =>
      $$DrivingLicenseRecordsTableTableManager(_db, _db.drivingLicenseRecords);
  $$DocumentRecordsTableTableManager get documentRecords =>
      $$DocumentRecordsTableTableManager(_db, _db.documentRecords);
  $$MaintenanceCatalogRecordsTableTableManager get maintenanceCatalogRecords =>
      $$MaintenanceCatalogRecordsTableTableManager(
        _db,
        _db.maintenanceCatalogRecords,
      );
  $$NoteRecordsTableTableManager get noteRecords =>
      $$NoteRecordsTableTableManager(_db, _db.noteRecords);
  $$WarrantyRecordsTableTableManager get warrantyRecords =>
      $$WarrantyRecordsTableTableManager(_db, _db.warrantyRecords);
  $$HandoverReceiptRecordsTableTableManager get handoverReceiptRecords =>
      $$HandoverReceiptRecordsTableTableManager(
        _db,
        _db.handoverReceiptRecords,
      );
  $$TripRecordsTableTableManager get tripRecords =>
      $$TripRecordsTableTableManager(_db, _db.tripRecords);
  $$TripGpsJobsTableTableManager get tripGpsJobs =>
      $$TripGpsJobsTableTableManager(_db, _db.tripGpsJobs);
  $$TripGpsPointsTableTableManager get tripGpsPoints =>
      $$TripGpsPointsTableTableManager(_db, _db.tripGpsPoints);
}
