// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HorseTableTable extends HorseTable with TableInfo<$HorseTableTable, HorseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorseTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta('serverUpdatedAt');
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'serverUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt = GeneratedColumn<DateTime>(
    'localUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta('dirtyFields');
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta('quarantineCode');
  @override
  late final GeneratedColumn<String> quarantineCode = GeneratedColumn<String>(
    'quarantineCode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _registrationNumberMeta = const VerificationMeta('registrationNumber');
  @override
  late final GeneratedColumn<String> registrationNumber = GeneratedColumn<String>(
    'registrationNumber',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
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
  static const VerificationMeta _breedMeta = const VerificationMeta('breed');
  @override
  late final GeneratedColumn<String> breed = GeneratedColumn<String>(
    'breed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sireMeta = const VerificationMeta('sire');
  @override
  late final GeneratedColumn<String> sire = GeneratedColumn<String>(
    'sire',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dameMeta = const VerificationMeta('dame');
  @override
  late final GeneratedColumn<String> dame = GeneratedColumn<String>(
    'dame',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dobMeta = const VerificationMeta('dob');
  @override
  late final GeneratedColumn<String> dob = GeneratedColumn<String>(
    'dob',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaMeta = const VerificationMeta('media');
  @override
  late final GeneratedColumn<String> media = GeneratedColumn<String>(
    'media',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _registerDateMeta = const VerificationMeta('registerDate');
  @override
  late final GeneratedColumn<String> registerDate = GeneratedColumn<String>(
    'registerDate',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'createdBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updatedBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    serverUpdatedAt,
    localUpdatedAt,
    dirtyFields,
    syncState,
    quarantineCode,
    id,
    name,
    registrationNumber,
    gender,
    color,
    breed,
    sire,
    dame,
    dob,
    weight,
    height,
    media,
    status,
    registerDate,
    createdBy,
    updatedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horse';
  @override
  VerificationContext validateIntegrity(Insertable<HorseRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('serverUpdatedAt')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(data['serverUpdatedAt']!, _serverUpdatedAtMeta),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(data['localUpdatedAt']!, _localUpdatedAtMeta),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(_dirtyFieldsMeta, dirtyFields.isAcceptableOrUnknown(data['dirtyFields']!, _dirtyFieldsMeta));
    }
    if (data.containsKey('syncState')) {
      context.handle(_syncStateMeta, syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta));
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(data['quarantineCode']!, _quarantineCodeMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('registrationNumber')) {
      context.handle(
        _registrationNumberMeta,
        registrationNumber.isAcceptableOrUnknown(data['registrationNumber']!, _registrationNumberMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('breed')) {
      context.handle(_breedMeta, breed.isAcceptableOrUnknown(data['breed']!, _breedMeta));
    }
    if (data.containsKey('sire')) {
      context.handle(_sireMeta, sire.isAcceptableOrUnknown(data['sire']!, _sireMeta));
    }
    if (data.containsKey('dame')) {
      context.handle(_dameMeta, dame.isAcceptableOrUnknown(data['dame']!, _dameMeta));
    }
    if (data.containsKey('dob')) {
      context.handle(_dobMeta, dob.isAcceptableOrUnknown(data['dob']!, _dobMeta));
    }
    if (data.containsKey('weight')) {
      context.handle(_weightMeta, weight.isAcceptableOrUnknown(data['weight']!, _weightMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta, height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('media')) {
      context.handle(_mediaMeta, media.isAcceptableOrUnknown(data['media']!, _mediaMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('registerDate')) {
      context.handle(_registerDateMeta, registerDate.isAcceptableOrUnknown(data['registerDate']!, _registerDateMeta));
    }
    if (data.containsKey('createdBy')) {
      context.handle(_createdByMeta, createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta));
    }
    if (data.containsKey('updatedBy')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updatedBy']!, _updatedByMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorseRow(
      version: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serverUpdatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}dirtyFields'])!,
      syncState: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}syncState'])!,
      quarantineCode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}quarantineCode']),
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      registrationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registrationNumber'],
      ),
      gender: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}gender']),
      color: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}color']),
      breed: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}breed']),
      sire: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sire']),
      dame: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}dame']),
      dob: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}dob']),
      weight: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}weight']),
      height: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}height']),
      media: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}media']),
      status: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}status'])!,
      registerDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}registerDate']),
      createdBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}createdBy']),
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updatedBy']),
    );
  }

  @override
  $HorseTableTable createAlias(String alias) {
    return $HorseTableTable(attachedDatabase, alias);
  }
}

class HorseRow extends DataClass implements Insertable<HorseRow> {
  final int version;
  final String? serverUpdatedAt;
  final DateTime? localUpdatedAt;
  final String dirtyFields;
  final String syncState;
  final String? quarantineCode;
  final String id;
  final String name;
  final String? registrationNumber;
  final String? gender;
  final String? color;
  final String? breed;
  final String? sire;
  final String? dame;
  final String? dob;
  final double? weight;
  final double? height;
  final String? media;
  final int status;
  final String? registerDate;
  final String? createdBy;
  final String? updatedBy;
  const HorseRow({
    required this.version,
    this.serverUpdatedAt,
    this.localUpdatedAt,
    required this.dirtyFields,
    required this.syncState,
    this.quarantineCode,
    required this.id,
    required this.name,
    this.registrationNumber,
    this.gender,
    this.color,
    this.breed,
    this.sire,
    this.dame,
    this.dob,
    this.weight,
    this.height,
    this.media,
    required this.status,
    this.registerDate,
    this.createdBy,
    this.updatedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['serverUpdatedAt'] = Variable<String>(serverUpdatedAt);
    }
    if (!nullToAbsent || localUpdatedAt != null) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt);
    }
    map['dirtyFields'] = Variable<String>(dirtyFields);
    map['syncState'] = Variable<String>(syncState);
    if (!nullToAbsent || quarantineCode != null) {
      map['quarantineCode'] = Variable<String>(quarantineCode);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || registrationNumber != null) {
      map['registrationNumber'] = Variable<String>(registrationNumber);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || breed != null) {
      map['breed'] = Variable<String>(breed);
    }
    if (!nullToAbsent || sire != null) {
      map['sire'] = Variable<String>(sire);
    }
    if (!nullToAbsent || dame != null) {
      map['dame'] = Variable<String>(dame);
    }
    if (!nullToAbsent || dob != null) {
      map['dob'] = Variable<String>(dob);
    }
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<double>(height);
    }
    if (!nullToAbsent || media != null) {
      map['media'] = Variable<String>(media);
    }
    map['status'] = Variable<int>(status);
    if (!nullToAbsent || registerDate != null) {
      map['registerDate'] = Variable<String>(registerDate);
    }
    if (!nullToAbsent || createdBy != null) {
      map['createdBy'] = Variable<String>(createdBy);
    }
    if (!nullToAbsent || updatedBy != null) {
      map['updatedBy'] = Variable<String>(updatedBy);
    }
    return map;
  }

  HorseTableCompanion toCompanion(bool nullToAbsent) {
    return HorseTableCompanion(
      version: Value(version),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent ? const Value.absent() : Value(serverUpdatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent ? const Value.absent() : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent ? const Value.absent() : Value(quarantineCode),
      id: Value(id),
      name: Value(name),
      registrationNumber: registrationNumber == null && nullToAbsent ? const Value.absent() : Value(registrationNumber),
      gender: gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      color: color == null && nullToAbsent ? const Value.absent() : Value(color),
      breed: breed == null && nullToAbsent ? const Value.absent() : Value(breed),
      sire: sire == null && nullToAbsent ? const Value.absent() : Value(sire),
      dame: dame == null && nullToAbsent ? const Value.absent() : Value(dame),
      dob: dob == null && nullToAbsent ? const Value.absent() : Value(dob),
      weight: weight == null && nullToAbsent ? const Value.absent() : Value(weight),
      height: height == null && nullToAbsent ? const Value.absent() : Value(height),
      media: media == null && nullToAbsent ? const Value.absent() : Value(media),
      status: Value(status),
      registerDate: registerDate == null && nullToAbsent ? const Value.absent() : Value(registerDate),
      createdBy: createdBy == null && nullToAbsent ? const Value.absent() : Value(createdBy),
      updatedBy: updatedBy == null && nullToAbsent ? const Value.absent() : Value(updatedBy),
    );
  }

  factory HorseRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HorseRow(
      version: serializer.fromJson<int>(json['version']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime?>(json['localUpdatedAt']),
      dirtyFields: serializer.fromJson<String>(json['dirtyFields']),
      syncState: serializer.fromJson<String>(json['syncState']),
      quarantineCode: serializer.fromJson<String?>(json['quarantineCode']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      registrationNumber: serializer.fromJson<String?>(json['registrationNumber']),
      gender: serializer.fromJson<String?>(json['gender']),
      color: serializer.fromJson<String?>(json['color']),
      breed: serializer.fromJson<String?>(json['breed']),
      sire: serializer.fromJson<String?>(json['sire']),
      dame: serializer.fromJson<String?>(json['dame']),
      dob: serializer.fromJson<String?>(json['dob']),
      weight: serializer.fromJson<double?>(json['weight']),
      height: serializer.fromJson<double?>(json['height']),
      media: serializer.fromJson<String?>(json['media']),
      status: serializer.fromJson<int>(json['status']),
      registerDate: serializer.fromJson<String?>(json['registerDate']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedBy: serializer.fromJson<String?>(json['updatedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime?>(localUpdatedAt),
      'dirtyFields': serializer.toJson<String>(dirtyFields),
      'syncState': serializer.toJson<String>(syncState),
      'quarantineCode': serializer.toJson<String?>(quarantineCode),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'registrationNumber': serializer.toJson<String?>(registrationNumber),
      'gender': serializer.toJson<String?>(gender),
      'color': serializer.toJson<String?>(color),
      'breed': serializer.toJson<String?>(breed),
      'sire': serializer.toJson<String?>(sire),
      'dame': serializer.toJson<String?>(dame),
      'dob': serializer.toJson<String?>(dob),
      'weight': serializer.toJson<double?>(weight),
      'height': serializer.toJson<double?>(height),
      'media': serializer.toJson<String?>(media),
      'status': serializer.toJson<int>(status),
      'registerDate': serializer.toJson<String?>(registerDate),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedBy': serializer.toJson<String?>(updatedBy),
    };
  }

  HorseRow copyWith({
    int? version,
    Value<String?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> localUpdatedAt = const Value.absent(),
    String? dirtyFields,
    String? syncState,
    Value<String?> quarantineCode = const Value.absent(),
    String? id,
    String? name,
    Value<String?> registrationNumber = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Value<String?> color = const Value.absent(),
    Value<String?> breed = const Value.absent(),
    Value<String?> sire = const Value.absent(),
    Value<String?> dame = const Value.absent(),
    Value<String?> dob = const Value.absent(),
    Value<double?> weight = const Value.absent(),
    Value<double?> height = const Value.absent(),
    Value<String?> media = const Value.absent(),
    int? status,
    Value<String?> registerDate = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    Value<String?> updatedBy = const Value.absent(),
  }) => HorseRow(
    version: version ?? this.version,
    serverUpdatedAt: serverUpdatedAt.present ? serverUpdatedAt.value : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt.present ? localUpdatedAt.value : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present ? quarantineCode.value : this.quarantineCode,
    id: id ?? this.id,
    name: name ?? this.name,
    registrationNumber: registrationNumber.present ? registrationNumber.value : this.registrationNumber,
    gender: gender.present ? gender.value : this.gender,
    color: color.present ? color.value : this.color,
    breed: breed.present ? breed.value : this.breed,
    sire: sire.present ? sire.value : this.sire,
    dame: dame.present ? dame.value : this.dame,
    dob: dob.present ? dob.value : this.dob,
    weight: weight.present ? weight.value : this.weight,
    height: height.present ? height.value : this.height,
    media: media.present ? media.value : this.media,
    status: status ?? this.status,
    registerDate: registerDate.present ? registerDate.value : this.registerDate,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
  );
  HorseRow copyWithCompanion(HorseTableCompanion data) {
    return HorseRow(
      version: data.version.present ? data.version.value : this.version,
      serverUpdatedAt: data.serverUpdatedAt.present ? data.serverUpdatedAt.value : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present ? data.localUpdatedAt.value : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present ? data.dirtyFields.value : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present ? data.quarantineCode.value : this.quarantineCode,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      registrationNumber: data.registrationNumber.present ? data.registrationNumber.value : this.registrationNumber,
      gender: data.gender.present ? data.gender.value : this.gender,
      color: data.color.present ? data.color.value : this.color,
      breed: data.breed.present ? data.breed.value : this.breed,
      sire: data.sire.present ? data.sire.value : this.sire,
      dame: data.dame.present ? data.dame.value : this.dame,
      dob: data.dob.present ? data.dob.value : this.dob,
      weight: data.weight.present ? data.weight.value : this.weight,
      height: data.height.present ? data.height.value : this.height,
      media: data.media.present ? data.media.value : this.media,
      status: data.status.present ? data.status.value : this.status,
      registerDate: data.registerDate.present ? data.registerDate.value : this.registerDate,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HorseRow(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('registrationNumber: $registrationNumber, ')
          ..write('gender: $gender, ')
          ..write('color: $color, ')
          ..write('breed: $breed, ')
          ..write('sire: $sire, ')
          ..write('dame: $dame, ')
          ..write('dob: $dob, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('media: $media, ')
          ..write('status: $status, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    version,
    serverUpdatedAt,
    localUpdatedAt,
    dirtyFields,
    syncState,
    quarantineCode,
    id,
    name,
    registrationNumber,
    gender,
    color,
    breed,
    sire,
    dame,
    dob,
    weight,
    height,
    media,
    status,
    registerDate,
    createdBy,
    updatedBy,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HorseRow &&
          other.version == this.version &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.dirtyFields == this.dirtyFields &&
          other.syncState == this.syncState &&
          other.quarantineCode == this.quarantineCode &&
          other.id == this.id &&
          other.name == this.name &&
          other.registrationNumber == this.registrationNumber &&
          other.gender == this.gender &&
          other.color == this.color &&
          other.breed == this.breed &&
          other.sire == this.sire &&
          other.dame == this.dame &&
          other.dob == this.dob &&
          other.weight == this.weight &&
          other.height == this.height &&
          other.media == this.media &&
          other.status == this.status &&
          other.registerDate == this.registerDate &&
          other.createdBy == this.createdBy &&
          other.updatedBy == this.updatedBy);
}

class HorseTableCompanion extends UpdateCompanion<HorseRow> {
  final Value<int> version;
  final Value<String?> serverUpdatedAt;
  final Value<DateTime?> localUpdatedAt;
  final Value<String> dirtyFields;
  final Value<String> syncState;
  final Value<String?> quarantineCode;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> registrationNumber;
  final Value<String?> gender;
  final Value<String?> color;
  final Value<String?> breed;
  final Value<String?> sire;
  final Value<String?> dame;
  final Value<String?> dob;
  final Value<double?> weight;
  final Value<double?> height;
  final Value<String?> media;
  final Value<int> status;
  final Value<String?> registerDate;
  final Value<String?> createdBy;
  final Value<String?> updatedBy;
  final Value<int> rowid;
  const HorseTableCompanion({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.registrationNumber = const Value.absent(),
    this.gender = const Value.absent(),
    this.color = const Value.absent(),
    this.breed = const Value.absent(),
    this.sire = const Value.absent(),
    this.dame = const Value.absent(),
    this.dob = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.media = const Value.absent(),
    this.status = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorseTableCompanion.insert({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    required String id,
    this.name = const Value.absent(),
    this.registrationNumber = const Value.absent(),
    this.gender = const Value.absent(),
    this.color = const Value.absent(),
    this.breed = const Value.absent(),
    this.sire = const Value.absent(),
    this.dame = const Value.absent(),
    this.dob = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.media = const Value.absent(),
    this.status = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<HorseRow> custom({
    Expression<int>? version,
    Expression<String>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? dirtyFields,
    Expression<String>? syncState,
    Expression<String>? quarantineCode,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? registrationNumber,
    Expression<String>? gender,
    Expression<String>? color,
    Expression<String>? breed,
    Expression<String>? sire,
    Expression<String>? dame,
    Expression<String>? dob,
    Expression<double>? weight,
    Expression<double>? height,
    Expression<String>? media,
    Expression<int>? status,
    Expression<String>? registerDate,
    Expression<String>? createdBy,
    Expression<String>? updatedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (serverUpdatedAt != null) 'serverUpdatedAt': serverUpdatedAt,
      if (localUpdatedAt != null) 'localUpdatedAt': localUpdatedAt,
      if (dirtyFields != null) 'dirtyFields': dirtyFields,
      if (syncState != null) 'syncState': syncState,
      if (quarantineCode != null) 'quarantineCode': quarantineCode,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (registrationNumber != null) 'registrationNumber': registrationNumber,
      if (gender != null) 'gender': gender,
      if (color != null) 'color': color,
      if (breed != null) 'breed': breed,
      if (sire != null) 'sire': sire,
      if (dame != null) 'dame': dame,
      if (dob != null) 'dob': dob,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (media != null) 'media': media,
      if (status != null) 'status': status,
      if (registerDate != null) 'registerDate': registerDate,
      if (createdBy != null) 'createdBy': createdBy,
      if (updatedBy != null) 'updatedBy': updatedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorseTableCompanion copyWith({
    Value<int>? version,
    Value<String?>? serverUpdatedAt,
    Value<DateTime?>? localUpdatedAt,
    Value<String>? dirtyFields,
    Value<String>? syncState,
    Value<String?>? quarantineCode,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? registrationNumber,
    Value<String?>? gender,
    Value<String?>? color,
    Value<String?>? breed,
    Value<String?>? sire,
    Value<String?>? dame,
    Value<String?>? dob,
    Value<double?>? weight,
    Value<double?>? height,
    Value<String?>? media,
    Value<int>? status,
    Value<String?>? registerDate,
    Value<String?>? createdBy,
    Value<String?>? updatedBy,
    Value<int>? rowid,
  }) {
    return HorseTableCompanion(
      version: version ?? this.version,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      dirtyFields: dirtyFields ?? this.dirtyFields,
      syncState: syncState ?? this.syncState,
      quarantineCode: quarantineCode ?? this.quarantineCode,
      id: id ?? this.id,
      name: name ?? this.name,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      gender: gender ?? this.gender,
      color: color ?? this.color,
      breed: breed ?? this.breed,
      sire: sire ?? this.sire,
      dame: dame ?? this.dame,
      dob: dob ?? this.dob,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      media: media ?? this.media,
      status: status ?? this.status,
      registerDate: registerDate ?? this.registerDate,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (serverUpdatedAt.present) {
      map['serverUpdatedAt'] = Variable<String>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (dirtyFields.present) {
      map['dirtyFields'] = Variable<String>(dirtyFields.value);
    }
    if (syncState.present) {
      map['syncState'] = Variable<String>(syncState.value);
    }
    if (quarantineCode.present) {
      map['quarantineCode'] = Variable<String>(quarantineCode.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (registrationNumber.present) {
      map['registrationNumber'] = Variable<String>(registrationNumber.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (breed.present) {
      map['breed'] = Variable<String>(breed.value);
    }
    if (sire.present) {
      map['sire'] = Variable<String>(sire.value);
    }
    if (dame.present) {
      map['dame'] = Variable<String>(dame.value);
    }
    if (dob.present) {
      map['dob'] = Variable<String>(dob.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (media.present) {
      map['media'] = Variable<String>(media.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (registerDate.present) {
      map['registerDate'] = Variable<String>(registerDate.value);
    }
    if (createdBy.present) {
      map['createdBy'] = Variable<String>(createdBy.value);
    }
    if (updatedBy.present) {
      map['updatedBy'] = Variable<String>(updatedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorseTableCompanion(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('registrationNumber: $registrationNumber, ')
          ..write('gender: $gender, ')
          ..write('color: $color, ')
          ..write('breed: $breed, ')
          ..write('sire: $sire, ')
          ..write('dame: $dame, ')
          ..write('dob: $dob, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('media: $media, ')
          ..write('status: $status, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserHorseTableTable extends UserHorseTable with TableInfo<$UserHorseTableTable, UserHorseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserHorseTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta('serverUpdatedAt');
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'serverUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta('localUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt = GeneratedColumn<DateTime>(
    'localUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta('dirtyFields');
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta('syncState');
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta('quarantineCode');
  @override
  late final GeneratedColumn<String> quarantineCode = GeneratedColumn<String>(
    'quarantineCode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idHorseMeta = const VerificationMeta('idHorse');
  @override
  late final GeneratedColumn<String> idHorse = GeneratedColumn<String>(
    'idHorse',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES horse (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _accessTypeMeta = const VerificationMeta('accessType');
  @override
  late final GeneratedColumn<String> accessType = GeneratedColumn<String>(
    'accessType',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'isNew',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("isNew" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'isFavorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("isFavorite" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstAccessAtMeta = const VerificationMeta('firstAccessAt');
  @override
  late final GeneratedColumn<String> firstAccessAt = GeneratedColumn<String>(
    'firstAccessAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessChangedAtMeta = const VerificationMeta('accessChangedAt');
  @override
  late final GeneratedColumn<String> accessChangedAt = GeneratedColumn<String>(
    'accessChangedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registerDateMeta = const VerificationMeta('registerDate');
  @override
  late final GeneratedColumn<String> registerDate = GeneratedColumn<String>(
    'registerDate',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta('createdBy');
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'createdBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    serverUpdatedAt,
    localUpdatedAt,
    dirtyFields,
    syncState,
    quarantineCode,
    id,
    idUser,
    idHorse,
    accessType,
    isNew,
    isFavorite,
    firstAccessAt,
    accessChangedAt,
    registerDate,
    createdBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'userhorse';
  @override
  VerificationContext validateIntegrity(Insertable<UserHorseRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('serverUpdatedAt')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(data['serverUpdatedAt']!, _serverUpdatedAtMeta),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(data['localUpdatedAt']!, _localUpdatedAtMeta),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(_dirtyFieldsMeta, dirtyFields.isAcceptableOrUnknown(data['dirtyFields']!, _dirtyFieldsMeta));
    }
    if (data.containsKey('syncState')) {
      context.handle(_syncStateMeta, syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta));
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(data['quarantineCode']!, _quarantineCodeMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(_idUserMeta, idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta));
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('idHorse')) {
      context.handle(_idHorseMeta, idHorse.isAcceptableOrUnknown(data['idHorse']!, _idHorseMeta));
    } else if (isInserting) {
      context.missing(_idHorseMeta);
    }
    if (data.containsKey('accessType')) {
      context.handle(_accessTypeMeta, accessType.isAcceptableOrUnknown(data['accessType']!, _accessTypeMeta));
    } else if (isInserting) {
      context.missing(_accessTypeMeta);
    }
    if (data.containsKey('isNew')) {
      context.handle(_isNewMeta, isNew.isAcceptableOrUnknown(data['isNew']!, _isNewMeta));
    }
    if (data.containsKey('isFavorite')) {
      context.handle(_isFavoriteMeta, isFavorite.isAcceptableOrUnknown(data['isFavorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('firstAccessAt')) {
      context.handle(
        _firstAccessAtMeta,
        firstAccessAt.isAcceptableOrUnknown(data['firstAccessAt']!, _firstAccessAtMeta),
      );
    }
    if (data.containsKey('accessChangedAt')) {
      context.handle(
        _accessChangedAtMeta,
        accessChangedAt.isAcceptableOrUnknown(data['accessChangedAt']!, _accessChangedAtMeta),
      );
    }
    if (data.containsKey('registerDate')) {
      context.handle(_registerDateMeta, registerDate.isAcceptableOrUnknown(data['registerDate']!, _registerDateMeta));
    }
    if (data.containsKey('createdBy')) {
      context.handle(_createdByMeta, createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {idUser, idHorse},
  ];
  @override
  UserHorseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserHorseRow(
      version: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serverUpdatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}dirtyFields'])!,
      syncState: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}syncState'])!,
      quarantineCode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}quarantineCode']),
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      idUser: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}idUser'])!,
      idHorse: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}idHorse'])!,
      accessType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}accessType'])!,
      isNew: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}isNew'])!,
      isFavorite: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}isFavorite'])!,
      firstAccessAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}firstAccessAt']),
      accessChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accessChangedAt'],
      ),
      registerDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}registerDate']),
      createdBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}createdBy']),
    );
  }

  @override
  $UserHorseTableTable createAlias(String alias) {
    return $UserHorseTableTable(attachedDatabase, alias);
  }
}

class UserHorseRow extends DataClass implements Insertable<UserHorseRow> {
  final int version;
  final String? serverUpdatedAt;
  final DateTime? localUpdatedAt;
  final String dirtyFields;
  final String syncState;
  final String? quarantineCode;
  final String id;
  final String idUser;
  final String idHorse;
  final String accessType;
  final bool isNew;
  final bool isFavorite;
  final String? firstAccessAt;
  final String? accessChangedAt;
  final String? registerDate;
  final String? createdBy;
  const UserHorseRow({
    required this.version,
    this.serverUpdatedAt,
    this.localUpdatedAt,
    required this.dirtyFields,
    required this.syncState,
    this.quarantineCode,
    required this.id,
    required this.idUser,
    required this.idHorse,
    required this.accessType,
    required this.isNew,
    required this.isFavorite,
    this.firstAccessAt,
    this.accessChangedAt,
    this.registerDate,
    this.createdBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || serverUpdatedAt != null) {
      map['serverUpdatedAt'] = Variable<String>(serverUpdatedAt);
    }
    if (!nullToAbsent || localUpdatedAt != null) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt);
    }
    map['dirtyFields'] = Variable<String>(dirtyFields);
    map['syncState'] = Variable<String>(syncState);
    if (!nullToAbsent || quarantineCode != null) {
      map['quarantineCode'] = Variable<String>(quarantineCode);
    }
    map['id'] = Variable<String>(id);
    map['idUser'] = Variable<String>(idUser);
    map['idHorse'] = Variable<String>(idHorse);
    map['accessType'] = Variable<String>(accessType);
    map['isNew'] = Variable<bool>(isNew);
    map['isFavorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || firstAccessAt != null) {
      map['firstAccessAt'] = Variable<String>(firstAccessAt);
    }
    if (!nullToAbsent || accessChangedAt != null) {
      map['accessChangedAt'] = Variable<String>(accessChangedAt);
    }
    if (!nullToAbsent || registerDate != null) {
      map['registerDate'] = Variable<String>(registerDate);
    }
    if (!nullToAbsent || createdBy != null) {
      map['createdBy'] = Variable<String>(createdBy);
    }
    return map;
  }

  UserHorseTableCompanion toCompanion(bool nullToAbsent) {
    return UserHorseTableCompanion(
      version: Value(version),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent ? const Value.absent() : Value(serverUpdatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent ? const Value.absent() : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent ? const Value.absent() : Value(quarantineCode),
      id: Value(id),
      idUser: Value(idUser),
      idHorse: Value(idHorse),
      accessType: Value(accessType),
      isNew: Value(isNew),
      isFavorite: Value(isFavorite),
      firstAccessAt: firstAccessAt == null && nullToAbsent ? const Value.absent() : Value(firstAccessAt),
      accessChangedAt: accessChangedAt == null && nullToAbsent ? const Value.absent() : Value(accessChangedAt),
      registerDate: registerDate == null && nullToAbsent ? const Value.absent() : Value(registerDate),
      createdBy: createdBy == null && nullToAbsent ? const Value.absent() : Value(createdBy),
    );
  }

  factory UserHorseRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserHorseRow(
      version: serializer.fromJson<int>(json['version']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime?>(json['localUpdatedAt']),
      dirtyFields: serializer.fromJson<String>(json['dirtyFields']),
      syncState: serializer.fromJson<String>(json['syncState']),
      quarantineCode: serializer.fromJson<String?>(json['quarantineCode']),
      id: serializer.fromJson<String>(json['id']),
      idUser: serializer.fromJson<String>(json['idUser']),
      idHorse: serializer.fromJson<String>(json['idHorse']),
      accessType: serializer.fromJson<String>(json['accessType']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      firstAccessAt: serializer.fromJson<String?>(json['firstAccessAt']),
      accessChangedAt: serializer.fromJson<String?>(json['accessChangedAt']),
      registerDate: serializer.fromJson<String?>(json['registerDate']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'serverUpdatedAt': serializer.toJson<String?>(serverUpdatedAt),
      'localUpdatedAt': serializer.toJson<DateTime?>(localUpdatedAt),
      'dirtyFields': serializer.toJson<String>(dirtyFields),
      'syncState': serializer.toJson<String>(syncState),
      'quarantineCode': serializer.toJson<String?>(quarantineCode),
      'id': serializer.toJson<String>(id),
      'idUser': serializer.toJson<String>(idUser),
      'idHorse': serializer.toJson<String>(idHorse),
      'accessType': serializer.toJson<String>(accessType),
      'isNew': serializer.toJson<bool>(isNew),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'firstAccessAt': serializer.toJson<String?>(firstAccessAt),
      'accessChangedAt': serializer.toJson<String?>(accessChangedAt),
      'registerDate': serializer.toJson<String?>(registerDate),
      'createdBy': serializer.toJson<String?>(createdBy),
    };
  }

  UserHorseRow copyWith({
    int? version,
    Value<String?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> localUpdatedAt = const Value.absent(),
    String? dirtyFields,
    String? syncState,
    Value<String?> quarantineCode = const Value.absent(),
    String? id,
    String? idUser,
    String? idHorse,
    String? accessType,
    bool? isNew,
    bool? isFavorite,
    Value<String?> firstAccessAt = const Value.absent(),
    Value<String?> accessChangedAt = const Value.absent(),
    Value<String?> registerDate = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
  }) => UserHorseRow(
    version: version ?? this.version,
    serverUpdatedAt: serverUpdatedAt.present ? serverUpdatedAt.value : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt.present ? localUpdatedAt.value : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present ? quarantineCode.value : this.quarantineCode,
    id: id ?? this.id,
    idUser: idUser ?? this.idUser,
    idHorse: idHorse ?? this.idHorse,
    accessType: accessType ?? this.accessType,
    isNew: isNew ?? this.isNew,
    isFavorite: isFavorite ?? this.isFavorite,
    firstAccessAt: firstAccessAt.present ? firstAccessAt.value : this.firstAccessAt,
    accessChangedAt: accessChangedAt.present ? accessChangedAt.value : this.accessChangedAt,
    registerDate: registerDate.present ? registerDate.value : this.registerDate,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
  );
  UserHorseRow copyWithCompanion(UserHorseTableCompanion data) {
    return UserHorseRow(
      version: data.version.present ? data.version.value : this.version,
      serverUpdatedAt: data.serverUpdatedAt.present ? data.serverUpdatedAt.value : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present ? data.localUpdatedAt.value : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present ? data.dirtyFields.value : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present ? data.quarantineCode.value : this.quarantineCode,
      id: data.id.present ? data.id.value : this.id,
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      idHorse: data.idHorse.present ? data.idHorse.value : this.idHorse,
      accessType: data.accessType.present ? data.accessType.value : this.accessType,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      isFavorite: data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      firstAccessAt: data.firstAccessAt.present ? data.firstAccessAt.value : this.firstAccessAt,
      accessChangedAt: data.accessChangedAt.present ? data.accessChangedAt.value : this.accessChangedAt,
      registerDate: data.registerDate.present ? data.registerDate.value : this.registerDate,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserHorseRow(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('idUser: $idUser, ')
          ..write('idHorse: $idHorse, ')
          ..write('accessType: $accessType, ')
          ..write('isNew: $isNew, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('firstAccessAt: $firstAccessAt, ')
          ..write('accessChangedAt: $accessChangedAt, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    version,
    serverUpdatedAt,
    localUpdatedAt,
    dirtyFields,
    syncState,
    quarantineCode,
    id,
    idUser,
    idHorse,
    accessType,
    isNew,
    isFavorite,
    firstAccessAt,
    accessChangedAt,
    registerDate,
    createdBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserHorseRow &&
          other.version == this.version &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.dirtyFields == this.dirtyFields &&
          other.syncState == this.syncState &&
          other.quarantineCode == this.quarantineCode &&
          other.id == this.id &&
          other.idUser == this.idUser &&
          other.idHorse == this.idHorse &&
          other.accessType == this.accessType &&
          other.isNew == this.isNew &&
          other.isFavorite == this.isFavorite &&
          other.firstAccessAt == this.firstAccessAt &&
          other.accessChangedAt == this.accessChangedAt &&
          other.registerDate == this.registerDate &&
          other.createdBy == this.createdBy);
}

class UserHorseTableCompanion extends UpdateCompanion<UserHorseRow> {
  final Value<int> version;
  final Value<String?> serverUpdatedAt;
  final Value<DateTime?> localUpdatedAt;
  final Value<String> dirtyFields;
  final Value<String> syncState;
  final Value<String?> quarantineCode;
  final Value<String> id;
  final Value<String> idUser;
  final Value<String> idHorse;
  final Value<String> accessType;
  final Value<bool> isNew;
  final Value<bool> isFavorite;
  final Value<String?> firstAccessAt;
  final Value<String?> accessChangedAt;
  final Value<String?> registerDate;
  final Value<String?> createdBy;
  final Value<int> rowid;
  const UserHorseTableCompanion({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    this.id = const Value.absent(),
    this.idUser = const Value.absent(),
    this.idHorse = const Value.absent(),
    this.accessType = const Value.absent(),
    this.isNew = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.firstAccessAt = const Value.absent(),
    this.accessChangedAt = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserHorseTableCompanion.insert({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    required String id,
    required String idUser,
    required String idHorse,
    required String accessType,
    this.isNew = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.firstAccessAt = const Value.absent(),
    this.accessChangedAt = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idUser = Value(idUser),
       idHorse = Value(idHorse),
       accessType = Value(accessType);
  static Insertable<UserHorseRow> custom({
    Expression<int>? version,
    Expression<String>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? dirtyFields,
    Expression<String>? syncState,
    Expression<String>? quarantineCode,
    Expression<String>? id,
    Expression<String>? idUser,
    Expression<String>? idHorse,
    Expression<String>? accessType,
    Expression<bool>? isNew,
    Expression<bool>? isFavorite,
    Expression<String>? firstAccessAt,
    Expression<String>? accessChangedAt,
    Expression<String>? registerDate,
    Expression<String>? createdBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (serverUpdatedAt != null) 'serverUpdatedAt': serverUpdatedAt,
      if (localUpdatedAt != null) 'localUpdatedAt': localUpdatedAt,
      if (dirtyFields != null) 'dirtyFields': dirtyFields,
      if (syncState != null) 'syncState': syncState,
      if (quarantineCode != null) 'quarantineCode': quarantineCode,
      if (id != null) 'id': id,
      if (idUser != null) 'idUser': idUser,
      if (idHorse != null) 'idHorse': idHorse,
      if (accessType != null) 'accessType': accessType,
      if (isNew != null) 'isNew': isNew,
      if (isFavorite != null) 'isFavorite': isFavorite,
      if (firstAccessAt != null) 'firstAccessAt': firstAccessAt,
      if (accessChangedAt != null) 'accessChangedAt': accessChangedAt,
      if (registerDate != null) 'registerDate': registerDate,
      if (createdBy != null) 'createdBy': createdBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserHorseTableCompanion copyWith({
    Value<int>? version,
    Value<String?>? serverUpdatedAt,
    Value<DateTime?>? localUpdatedAt,
    Value<String>? dirtyFields,
    Value<String>? syncState,
    Value<String?>? quarantineCode,
    Value<String>? id,
    Value<String>? idUser,
    Value<String>? idHorse,
    Value<String>? accessType,
    Value<bool>? isNew,
    Value<bool>? isFavorite,
    Value<String?>? firstAccessAt,
    Value<String?>? accessChangedAt,
    Value<String?>? registerDate,
    Value<String?>? createdBy,
    Value<int>? rowid,
  }) {
    return UserHorseTableCompanion(
      version: version ?? this.version,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      dirtyFields: dirtyFields ?? this.dirtyFields,
      syncState: syncState ?? this.syncState,
      quarantineCode: quarantineCode ?? this.quarantineCode,
      id: id ?? this.id,
      idUser: idUser ?? this.idUser,
      idHorse: idHorse ?? this.idHorse,
      accessType: accessType ?? this.accessType,
      isNew: isNew ?? this.isNew,
      isFavorite: isFavorite ?? this.isFavorite,
      firstAccessAt: firstAccessAt ?? this.firstAccessAt,
      accessChangedAt: accessChangedAt ?? this.accessChangedAt,
      registerDate: registerDate ?? this.registerDate,
      createdBy: createdBy ?? this.createdBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (serverUpdatedAt.present) {
      map['serverUpdatedAt'] = Variable<String>(serverUpdatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (dirtyFields.present) {
      map['dirtyFields'] = Variable<String>(dirtyFields.value);
    }
    if (syncState.present) {
      map['syncState'] = Variable<String>(syncState.value);
    }
    if (quarantineCode.present) {
      map['quarantineCode'] = Variable<String>(quarantineCode.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (idHorse.present) {
      map['idHorse'] = Variable<String>(idHorse.value);
    }
    if (accessType.present) {
      map['accessType'] = Variable<String>(accessType.value);
    }
    if (isNew.present) {
      map['isNew'] = Variable<bool>(isNew.value);
    }
    if (isFavorite.present) {
      map['isFavorite'] = Variable<bool>(isFavorite.value);
    }
    if (firstAccessAt.present) {
      map['firstAccessAt'] = Variable<String>(firstAccessAt.value);
    }
    if (accessChangedAt.present) {
      map['accessChangedAt'] = Variable<String>(accessChangedAt.value);
    }
    if (registerDate.present) {
      map['registerDate'] = Variable<String>(registerDate.value);
    }
    if (createdBy.present) {
      map['createdBy'] = Variable<String>(createdBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserHorseTableCompanion(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('idUser: $idUser, ')
          ..write('idHorse: $idHorse, ')
          ..write('accessType: $accessType, ')
          ..write('isNew: $isNew, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('firstAccessAt: $firstAccessAt, ')
          ..write('accessChangedAt: $accessChangedAt, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTableTable extends OutboxTable with TableInfo<$OutboxTableTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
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
  static const VerificationMeta _entityIdMeta = const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entityId',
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
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt = GeneratedColumn<DateTime>(
    'nextAttemptAt',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCodeMeta = const VerificationMeta('lastCode');
  @override
  late final GeneratedColumn<String> lastCode = GeneratedColumn<String>(
    'lastCode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entity,
    entityId,
    op,
    idUser,
    state,
    attempts,
    nextAttemptAt,
    lastCode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity')) {
      context.handle(_entityMeta, entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entityId')) {
      context.handle(_entityIdMeta, entityId.isAcceptableOrUnknown(data['entityId']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(_idUserMeta, idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta));
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('nextAttemptAt')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(data['nextAttemptAt']!, _nextAttemptAtMeta),
      );
    }
    if (data.containsKey('lastCode')) {
      context.handle(_lastCodeMeta, lastCode.isAcceptableOrUnknown(data['lastCode']!, _lastCodeMeta));
    }
    if (data.containsKey('createdAt')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entity, entityId, idUser},
  ];
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      entityId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entityId'])!,
      op: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      idUser: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}idUser'])!,
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}nextAttemptAt']),
      lastCode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}lastCode']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}createdAt'])!,
    );
  }

  @override
  $OutboxTableTable createAlias(String alias) {
    return $OutboxTableTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int id;
  final String entity;
  final String entityId;
  final String op;
  final String idUser;
  final String state;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastCode;
  final DateTime createdAt;
  const OutboxRow({
    required this.id,
    required this.entity,
    required this.entityId,
    required this.op,
    required this.idUser,
    required this.state,
    required this.attempts,
    this.nextAttemptAt,
    this.lastCode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity'] = Variable<String>(entity);
    map['entityId'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['idUser'] = Variable<String>(idUser);
    map['state'] = Variable<String>(state);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['nextAttemptAt'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastCode != null) {
      map['lastCode'] = Variable<String>(lastCode);
    }
    map['createdAt'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutboxTableCompanion toCompanion(bool nullToAbsent) {
    return OutboxTableCompanion(
      id: Value(id),
      entity: Value(entity),
      entityId: Value(entityId),
      op: Value(op),
      idUser: Value(idUser),
      state: Value(state),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent ? const Value.absent() : Value(nextAttemptAt),
      lastCode: lastCode == null && nullToAbsent ? const Value.absent() : Value(lastCode),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      idUser: serializer.fromJson<String>(json['idUser']),
      state: serializer.fromJson<String>(json['state']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastCode: serializer.fromJson<String?>(json['lastCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'idUser': serializer.toJson<String>(idUser),
      'state': serializer.toJson<String>(state),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastCode': serializer.toJson<String?>(lastCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxRow copyWith({
    int? id,
    String? entity,
    String? entityId,
    String? op,
    String? idUser,
    String? state,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastCode = const Value.absent(),
    DateTime? createdAt,
  }) => OutboxRow(
    id: id ?? this.id,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    idUser: idUser ?? this.idUser,
    state: state ?? this.state,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present ? nextAttemptAt.value : this.nextAttemptAt,
    lastCode: lastCode.present ? lastCode.value : this.lastCode,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxRow copyWithCompanion(OutboxTableCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
      lastCode: data.lastCode.present ? data.lastCode.value : this.lastCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('idUser: $idUser, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, entity, entityId, op, idUser, state, attempts, nextAttemptAt, lastCode, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.idUser == this.idUser &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastCode == this.lastCode &&
          other.createdAt == this.createdAt);
}

class OutboxTableCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> idUser;
  final Value<String> state;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastCode;
  final Value<DateTime> createdAt;
  const OutboxTableCompanion({
    this.id = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.idUser = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastCode = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  OutboxTableCompanion.insert({
    this.id = const Value.absent(),
    required String entity,
    required String entityId,
    required String op,
    required String idUser,
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastCode = const Value.absent(),
    required DateTime createdAt,
  }) : entity = Value(entity),
       entityId = Value(entityId),
       op = Value(op),
       idUser = Value(idUser),
       createdAt = Value(createdAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? idUser,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastCode,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entityId': entityId,
      if (op != null) 'op': op,
      if (idUser != null) 'idUser': idUser,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'nextAttemptAt': nextAttemptAt,
      if (lastCode != null) 'lastCode': lastCode,
      if (createdAt != null) 'createdAt': createdAt,
    });
  }

  OutboxTableCompanion copyWith({
    Value<int>? id,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? idUser,
    Value<String>? state,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastCode,
    Value<DateTime>? createdAt,
  }) {
    return OutboxTableCompanion(
      id: id ?? this.id,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      idUser: idUser ?? this.idUser,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastCode: lastCode ?? this.lastCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entityId'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['nextAttemptAt'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastCode.present) {
      map['lastCode'] = Variable<String>(lastCode.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxTableCompanion(')
          ..write('id: $id, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('idUser: $idUser, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTableTable extends SyncStateTable with TableInfo<$SyncStateTableTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _initialSyncCompletedMeta = const VerificationMeta('initialSyncCompleted');
  @override
  late final GeneratedColumn<bool> initialSyncCompleted = GeneratedColumn<bool>(
    'initialSyncCompleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("initialSyncCompleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta('lastPullAt');
  @override
  late final GeneratedColumn<String> lastPullAt = GeneratedColumn<String>(
    'lastPullAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [idUser, cursor, initialSyncCompleted, lastPullAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idUser')) {
      context.handle(_idUserMeta, idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta));
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(_cursorMeta, cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta));
    }
    if (data.containsKey('initialSyncCompleted')) {
      context.handle(
        _initialSyncCompletedMeta,
        initialSyncCompleted.isAcceptableOrUnknown(data['initialSyncCompleted']!, _initialSyncCompletedMeta),
      );
    }
    if (data.containsKey('lastPullAt')) {
      context.handle(_lastPullAtMeta, lastPullAt.isAcceptableOrUnknown(data['lastPullAt']!, _lastPullAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idUser};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      idUser: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}idUser'])!,
      cursor: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cursor'])!,
      initialSyncCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}initialSyncCompleted'],
      )!,
      lastPullAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}lastPullAt']),
    );
  }

  @override
  $SyncStateTableTable createAlias(String alias) {
    return $SyncStateTableTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String idUser;
  final String cursor;
  final bool initialSyncCompleted;
  final String? lastPullAt;
  const SyncStateRow({required this.idUser, required this.cursor, required this.initialSyncCompleted, this.lastPullAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idUser'] = Variable<String>(idUser);
    map['cursor'] = Variable<String>(cursor);
    map['initialSyncCompleted'] = Variable<bool>(initialSyncCompleted);
    if (!nullToAbsent || lastPullAt != null) {
      map['lastPullAt'] = Variable<String>(lastPullAt);
    }
    return map;
  }

  SyncStateTableCompanion toCompanion(bool nullToAbsent) {
    return SyncStateTableCompanion(
      idUser: Value(idUser),
      cursor: Value(cursor),
      initialSyncCompleted: Value(initialSyncCompleted),
      lastPullAt: lastPullAt == null && nullToAbsent ? const Value.absent() : Value(lastPullAt),
    );
  }

  factory SyncStateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      idUser: serializer.fromJson<String>(json['idUser']),
      cursor: serializer.fromJson<String>(json['cursor']),
      initialSyncCompleted: serializer.fromJson<bool>(json['initialSyncCompleted']),
      lastPullAt: serializer.fromJson<String?>(json['lastPullAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idUser': serializer.toJson<String>(idUser),
      'cursor': serializer.toJson<String>(cursor),
      'initialSyncCompleted': serializer.toJson<bool>(initialSyncCompleted),
      'lastPullAt': serializer.toJson<String?>(lastPullAt),
    };
  }

  SyncStateRow copyWith({
    String? idUser,
    String? cursor,
    bool? initialSyncCompleted,
    Value<String?> lastPullAt = const Value.absent(),
  }) => SyncStateRow(
    idUser: idUser ?? this.idUser,
    cursor: cursor ?? this.cursor,
    initialSyncCompleted: initialSyncCompleted ?? this.initialSyncCompleted,
    lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt,
  );
  SyncStateRow copyWithCompanion(SyncStateTableCompanion data) {
    return SyncStateRow(
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      initialSyncCompleted: data.initialSyncCompleted.present
          ? data.initialSyncCompleted.value
          : this.initialSyncCompleted,
      lastPullAt: data.lastPullAt.present ? data.lastPullAt.value : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('idUser: $idUser, ')
          ..write('cursor: $cursor, ')
          ..write('initialSyncCompleted: $initialSyncCompleted, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(idUser, cursor, initialSyncCompleted, lastPullAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.idUser == this.idUser &&
          other.cursor == this.cursor &&
          other.initialSyncCompleted == this.initialSyncCompleted &&
          other.lastPullAt == this.lastPullAt);
}

class SyncStateTableCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> idUser;
  final Value<String> cursor;
  final Value<bool> initialSyncCompleted;
  final Value<String?> lastPullAt;
  final Value<int> rowid;
  const SyncStateTableCompanion({
    this.idUser = const Value.absent(),
    this.cursor = const Value.absent(),
    this.initialSyncCompleted = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateTableCompanion.insert({
    required String idUser,
    this.cursor = const Value.absent(),
    this.initialSyncCompleted = const Value.absent(),
    this.lastPullAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idUser = Value(idUser);
  static Insertable<SyncStateRow> custom({
    Expression<String>? idUser,
    Expression<String>? cursor,
    Expression<bool>? initialSyncCompleted,
    Expression<String>? lastPullAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idUser != null) 'idUser': idUser,
      if (cursor != null) 'cursor': cursor,
      if (initialSyncCompleted != null) 'initialSyncCompleted': initialSyncCompleted,
      if (lastPullAt != null) 'lastPullAt': lastPullAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateTableCompanion copyWith({
    Value<String>? idUser,
    Value<String>? cursor,
    Value<bool>? initialSyncCompleted,
    Value<String?>? lastPullAt,
    Value<int>? rowid,
  }) {
    return SyncStateTableCompanion(
      idUser: idUser ?? this.idUser,
      cursor: cursor ?? this.cursor,
      initialSyncCompleted: initialSyncCompleted ?? this.initialSyncCompleted,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (initialSyncCompleted.present) {
      map['initialSyncCompleted'] = Variable<bool>(initialSyncCompleted.value);
    }
    if (lastPullAt.present) {
      map['lastPullAt'] = Variable<String>(lastPullAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateTableCompanion(')
          ..write('idUser: $idUser, ')
          ..write('cursor: $cursor, ')
          ..write('initialSyncCompleted: $initialSyncCompleted, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HorseTableTable horseTable = $HorseTableTable(this);
  late final $UserHorseTableTable userHorseTable = $UserHorseTableTable(this);
  late final $OutboxTableTable outboxTable = $OutboxTableTable(this);
  late final $SyncStateTableTable syncStateTable = $SyncStateTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [horseTable, userHorseTable, outboxTable, syncStateTable];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('horse', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('userhorse', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$HorseTableTableCreateCompanionBuilder = HorseTableCompanion Function({
  Value<int> version,
  Value<String?> serverUpdatedAt,
  Value<DateTime?> localUpdatedAt,
  Value<String> dirtyFields,
  Value<String> syncState,
  Value<String?> quarantineCode,
  required String id,
  Value<String> name,
  Value<String?> registrationNumber,
  Value<String?> gender,
  Value<String?> color,
  Value<String?> breed,
  Value<String?> sire,
  Value<String?> dame,
  Value<String?> dob,
  Value<double?> weight,
  Value<double?> height,
  Value<String?> media,
  Value<int> status,
  Value<String?> registerDate,
  Value<String?> createdBy,
  Value<String?> updatedBy,
  Value<int> rowid,
});
typedef $$HorseTableTableUpdateCompanionBuilder = HorseTableCompanion Function({
  Value<int> version,
  Value<String?> serverUpdatedAt,
  Value<DateTime?> localUpdatedAt,
  Value<String> dirtyFields,
  Value<String> syncState,
  Value<String?> quarantineCode,
  Value<String> id,
  Value<String> name,
  Value<String?> registrationNumber,
  Value<String?> gender,
  Value<String?> color,
  Value<String?> breed,
  Value<String?> sire,
  Value<String?> dame,
  Value<String?> dob,
  Value<double?> weight,
  Value<double?> height,
  Value<String?> media,
  Value<int> status,
  Value<String?> registerDate,
  Value<String?> createdBy,
  Value<String?> updatedBy,
  Value<int> rowid,
});

final class $$HorseTableTableReferences extends BaseReferences<_$AppDatabase, $HorseTableTable, HorseRow> {
  $$HorseTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserHorseTableTable, List<UserHorseRow>> _userHorseTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.userHorseTable, aliasName: 'horse__id__userhorse__idHorse');

  $$UserHorseTableTableProcessedTableManager get userHorseTableRefs {
    final manager = $$UserHorseTableTableTableManager(
      $_db,
      $_db.userHorseTable,
    ).filter((f) => f.idHorse.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userHorseTableRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$HorseTableTableFilterComposer extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registrationNumber =>
      $composableBuilder(column: $table.registrationNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sire => $composableBuilder(column: $table.sire, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dame => $composableBuilder(column: $table.dame, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dob => $composableBuilder(column: $table.dob, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  Expression<bool> userHorseTableRefs(Expression<bool> Function($$UserHorseTableTableFilterComposer f) f) {
    final $$UserHorseTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userHorseTable,
      getReferencedColumn: (t) => t.idHorse,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$UserHorseTableTableFilterComposer(
            $db: $db,
            $table: $db.userHorseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HorseTableTableOrderingComposer extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registrationNumber =>
      $composableBuilder(column: $table.registrationNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sire =>
      $composableBuilder(column: $table.sire, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dame =>
      $composableBuilder(column: $table.dame, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dob =>
      $composableBuilder(column: $table.dob, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));
}

class $$HorseTableTableAnnotationComposer extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => column);

  GeneratedColumn<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => column);

  GeneratedColumn<String> get syncState => $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get registrationNumber =>
      $composableBuilder(column: $table.registrationNumber, builder: (column) => column);

  GeneratedColumn<String> get gender => $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get color => $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get breed => $composableBuilder(column: $table.breed, builder: (column) => column);

  GeneratedColumn<String> get sire => $composableBuilder(column: $table.sire, builder: (column) => column);

  GeneratedColumn<String> get dame => $composableBuilder(column: $table.dame, builder: (column) => column);

  GeneratedColumn<String> get dob => $composableBuilder(column: $table.dob, builder: (column) => column);

  GeneratedColumn<double> get weight => $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<double> get height => $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get media => $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<int> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => column);

  GeneratedColumn<String> get createdBy => $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  Expression<T> userHorseTableRefs<T extends Object>(
    Expression<T> Function($$UserHorseTableTableAnnotationComposer a) f,
  ) {
    final $$UserHorseTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userHorseTable,
      getReferencedColumn: (t) => t.idHorse,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$UserHorseTableTableAnnotationComposer(
            $db: $db,
            $table: $db.userHorseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HorseTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorseTableTable,
          HorseRow,
          $$HorseTableTableFilterComposer,
          $$HorseTableTableOrderingComposer,
          $$HorseTableTableAnnotationComposer,
          $$HorseTableTableCreateCompanionBuilder,
          $$HorseTableTableUpdateCompanionBuilder,
          (HorseRow, $$HorseTableTableReferences),
          HorseRow,
          PrefetchHooks Function({bool userHorseTableRefs})
        > {
  $$HorseTableTableTableManager(_$AppDatabase db, $HorseTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HorseTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HorseTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HorseTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> registrationNumber = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> breed = const Value.absent(),
                Value<String?> sire = const Value.absent(),
                Value<String?> dame = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<double?> weight = const Value.absent(),
                Value<double?> height = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseTableCompanion(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                name: name,
                registrationNumber: registrationNumber,
                gender: gender,
                color: color,
                breed: breed,
                sire: sire,
                dame: dame,
                dob: dob,
                weight: weight,
                height: height,
                media: media,
                status: status,
                registerDate: registerDate,
                createdBy: createdBy,
                updatedBy: updatedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                required String id,
                Value<String> name = const Value.absent(),
                Value<String?> registrationNumber = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> breed = const Value.absent(),
                Value<String?> sire = const Value.absent(),
                Value<String?> dame = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<double?> weight = const Value.absent(),
                Value<double?> height = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseTableCompanion.insert(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                name: name,
                registrationNumber: registrationNumber,
                gender: gender,
                color: color,
                breed: breed,
                sire: sire,
                dame: dame,
                dob: dob,
                weight: weight,
                height: height,
                media: media,
                status: status,
                registerDate: registerDate,
                createdBy: createdBy,
                updatedBy: updatedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$HorseTableTable, HorseRow>(table), $$HorseTableTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({userHorseTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (userHorseTableRefs) db.userHorseTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userHorseTableRefs)
                    await $_getPrefetchedDataByColumns<HorseRow, $HorseTableTable, UserHorseRow, $UserHorseTableTable>(
                      currentTable: table,
                      referencedTable: $$HorseTableTableReferences._userHorseTableRefsTable(db),
                      managerFromTypedResult: (p0) => $$HorseTableTableReferences(db, table, p0).userHorseTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'idHorse',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HorseTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorseTableTable,
      HorseRow,
      $$HorseTableTableFilterComposer,
      $$HorseTableTableOrderingComposer,
      $$HorseTableTableAnnotationComposer,
      $$HorseTableTableCreateCompanionBuilder,
      $$HorseTableTableUpdateCompanionBuilder,
      (HorseRow, $$HorseTableTableReferences),
      HorseRow,
      PrefetchHooks Function({bool userHorseTableRefs})
    >;
typedef $$UserHorseTableTableCreateCompanionBuilder = UserHorseTableCompanion Function({
  Value<int> version,
  Value<String?> serverUpdatedAt,
  Value<DateTime?> localUpdatedAt,
  Value<String> dirtyFields,
  Value<String> syncState,
  Value<String?> quarantineCode,
  required String id,
  required String idUser,
  required String idHorse,
  required String accessType,
  Value<bool> isNew,
  Value<bool> isFavorite,
  Value<String?> firstAccessAt,
  Value<String?> accessChangedAt,
  Value<String?> registerDate,
  Value<String?> createdBy,
  Value<int> rowid,
});
typedef $$UserHorseTableTableUpdateCompanionBuilder = UserHorseTableCompanion Function({
  Value<int> version,
  Value<String?> serverUpdatedAt,
  Value<DateTime?> localUpdatedAt,
  Value<String> dirtyFields,
  Value<String> syncState,
  Value<String?> quarantineCode,
  Value<String> id,
  Value<String> idUser,
  Value<String> idHorse,
  Value<String> accessType,
  Value<bool> isNew,
  Value<bool> isFavorite,
  Value<String?> firstAccessAt,
  Value<String?> accessChangedAt,
  Value<String?> registerDate,
  Value<String?> createdBy,
  Value<int> rowid,
});

final class $$UserHorseTableTableReferences extends BaseReferences<_$AppDatabase, $UserHorseTableTable, UserHorseRow> {
  $$UserHorseTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $HorseTableTable _idHorseTable(_$AppDatabase db) => db.horseTable.createAlias('userhorse__idHorse__horse__id');

  $$HorseTableTableProcessedTableManager get idHorse {
    final $_column = $_itemColumn<String>('idHorse')!;

    final manager = $$HorseTableTableTableManager($_db, $_db.horseTable).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_idHorseTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$UserHorseTableTableFilterComposer extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accessType =>
      $composableBuilder(column: $table.accessType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isNew => $composableBuilder(column: $table.isNew, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite =>
      $composableBuilder(column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstAccessAt =>
      $composableBuilder(column: $table.firstAccessAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accessChangedAt =>
      $composableBuilder(column: $table.accessChangedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => ColumnFilters(column));

  $$HorseTableTableFilterComposer get idHorse {
    final $$HorseTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$HorseTableTableFilterComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserHorseTableTableOrderingComposer extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accessType =>
      $composableBuilder(column: $table.accessType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite =>
      $composableBuilder(column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstAccessAt =>
      $composableBuilder(column: $table.firstAccessAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accessChangedAt =>
      $composableBuilder(column: $table.accessChangedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => ColumnOrderings(column));

  $$HorseTableTableOrderingComposer get idHorse {
    final $$HorseTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$HorseTableTableOrderingComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserHorseTableTableAnnotationComposer extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt =>
      $composableBuilder(column: $table.serverUpdatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt =>
      $composableBuilder(column: $table.localUpdatedAt, builder: (column) => column);

  GeneratedColumn<String> get dirtyFields =>
      $composableBuilder(column: $table.dirtyFields, builder: (column) => column);

  GeneratedColumn<String> get syncState => $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode =>
      $composableBuilder(column: $table.quarantineCode, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idUser => $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get accessType => $composableBuilder(column: $table.accessType, builder: (column) => column);

  GeneratedColumn<bool> get isNew => $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<String> get firstAccessAt =>
      $composableBuilder(column: $table.firstAccessAt, builder: (column) => column);

  GeneratedColumn<String> get accessChangedAt =>
      $composableBuilder(column: $table.accessChangedAt, builder: (column) => column);

  GeneratedColumn<String> get registerDate =>
      $composableBuilder(column: $table.registerDate, builder: (column) => column);

  GeneratedColumn<String> get createdBy => $composableBuilder(column: $table.createdBy, builder: (column) => column);

  $$HorseTableTableAnnotationComposer get idHorse {
    final $$HorseTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$HorseTableTableAnnotationComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserHorseTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserHorseTableTable,
          UserHorseRow,
          $$UserHorseTableTableFilterComposer,
          $$UserHorseTableTableOrderingComposer,
          $$UserHorseTableTableAnnotationComposer,
          $$UserHorseTableTableCreateCompanionBuilder,
          $$UserHorseTableTableUpdateCompanionBuilder,
          (UserHorseRow, $$UserHorseTableTableReferences),
          UserHorseRow,
          PrefetchHooks Function({bool idHorse})
        > {
  $$UserHorseTableTableTableManager(_$AppDatabase db, $UserHorseTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$UserHorseTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$UserHorseTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$UserHorseTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> idUser = const Value.absent(),
                Value<String> idHorse = const Value.absent(),
                Value<String> accessType = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String?> firstAccessAt = const Value.absent(),
                Value<String?> accessChangedAt = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserHorseTableCompanion(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                idUser: idUser,
                idHorse: idHorse,
                accessType: accessType,
                isNew: isNew,
                isFavorite: isFavorite,
                firstAccessAt: firstAccessAt,
                accessChangedAt: accessChangedAt,
                registerDate: registerDate,
                createdBy: createdBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                required String id,
                required String idUser,
                required String idHorse,
                required String accessType,
                Value<bool> isNew = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String?> firstAccessAt = const Value.absent(),
                Value<String?> accessChangedAt = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserHorseTableCompanion.insert(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                idUser: idUser,
                idHorse: idHorse,
                accessType: accessType,
                isNew: isNew,
                isFavorite: isFavorite,
                firstAccessAt: firstAccessAt,
                accessChangedAt: accessChangedAt,
                registerDate: registerDate,
                createdBy: createdBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserHorseTableTable, UserHorseRow>(table),
                  $$UserHorseTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({idHorse = false}) {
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
                    if (idHorse) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.idHorse,
                        referencedTable: $$UserHorseTableTableReferences._idHorseTable(db),
                        referencedColumn: $$UserHorseTableTableReferences._idHorseTable(db).id,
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

typedef $$UserHorseTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserHorseTableTable,
      UserHorseRow,
      $$UserHorseTableTableFilterComposer,
      $$UserHorseTableTableOrderingComposer,
      $$UserHorseTableTableAnnotationComposer,
      $$UserHorseTableTableCreateCompanionBuilder,
      $$UserHorseTableTableUpdateCompanionBuilder,
      (UserHorseRow, $$UserHorseTableTableReferences),
      UserHorseRow,
      PrefetchHooks Function({bool idHorse})
    >;
typedef $$OutboxTableTableCreateCompanionBuilder = OutboxTableCompanion Function({
  Value<int> id,
  required String entity,
  required String entityId,
  required String op,
  required String idUser,
  Value<String> state,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastCode,
  required DateTime createdAt,
});
typedef $$OutboxTableTableUpdateCompanionBuilder = OutboxTableCompanion Function({
  Value<int> id,
  Value<String> entity,
  Value<String> entityId,
  Value<String> op,
  Value<String> idUser,
  Value<String> state,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> lastCode,
  Value<DateTime> createdAt,
});

class $$OutboxTableTableFilterComposer extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get op => $composableBuilder(column: $table.op, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastCode =>
      $composableBuilder(column: $table.lastCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableTableOrderingComposer extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get op => $composableBuilder(column: $table.op, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastCode =>
      $composableBuilder(column: $table.lastCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity => $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId => $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op => $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get idUser => $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastCode => $composableBuilder(column: $table.lastCode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutboxTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTableTable,
          OutboxRow,
          $$OutboxTableTableFilterComposer,
          $$OutboxTableTableOrderingComposer,
          $$OutboxTableTableAnnotationComposer,
          $$OutboxTableTableCreateCompanionBuilder,
          $$OutboxTableTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableTableManager(_$AppDatabase db, $OutboxTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> idUser = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => OutboxTableCompanion(
                id: id,
                entity: entity,
                entityId: entityId,
                op: op,
                idUser: idUser,
                state: state,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastCode: lastCode,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entity,
                required String entityId,
                required String op,
                required String idUser,
                Value<String> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                required DateTime createdAt,
              }) => OutboxTableCompanion.insert(
                id: id,
                entity: entity,
                entityId: entityId,
                op: op,
                idUser: idUser,
                state: state,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastCode: lastCode,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTableTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTableTable,
      OutboxRow,
      $$OutboxTableTableFilterComposer,
      $$OutboxTableTableOrderingComposer,
      $$OutboxTableTableAnnotationComposer,
      $$OutboxTableTableCreateCompanionBuilder,
      $$OutboxTableTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableTableCreateCompanionBuilder = SyncStateTableCompanion Function({
  required String idUser,
  Value<String> cursor,
  Value<bool> initialSyncCompleted,
  Value<String?> lastPullAt,
  Value<int> rowid,
});
typedef $$SyncStateTableTableUpdateCompanionBuilder = SyncStateTableCompanion Function({
  Value<String> idUser,
  Value<String> cursor,
  Value<bool> initialSyncCompleted,
  Value<String?> lastPullAt,
  Value<int> rowid,
});

class $$SyncStateTableTableFilterComposer extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get initialSyncCompleted =>
      $composableBuilder(column: $table.initialSyncCompleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastPullAt =>
      $composableBuilder(column: $table.lastPullAt, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableTableOrderingComposer extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get initialSyncCompleted =>
      $composableBuilder(column: $table.initialSyncCompleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastPullAt =>
      $composableBuilder(column: $table.lastPullAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableTableAnnotationComposer extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idUser => $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get cursor => $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<bool> get initialSyncCompleted =>
      $composableBuilder(column: $table.initialSyncCompleted, builder: (column) => column);

  GeneratedColumn<String> get lastPullAt => $composableBuilder(column: $table.lastPullAt, builder: (column) => column);
}

class $$SyncStateTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTableTable,
          SyncStateRow,
          $$SyncStateTableTableFilterComposer,
          $$SyncStateTableTableOrderingComposer,
          $$SyncStateTableTableAnnotationComposer,
          $$SyncStateTableTableCreateCompanionBuilder,
          $$SyncStateTableTableUpdateCompanionBuilder,
          (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTableTable, SyncStateRow>),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableTableManager(_$AppDatabase db, $SyncStateTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SyncStateTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idUser = const Value.absent(),
                Value<String> cursor = const Value.absent(),
                Value<bool> initialSyncCompleted = const Value.absent(),
                Value<String?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTableCompanion(
                idUser: idUser,
                cursor: cursor,
                initialSyncCompleted: initialSyncCompleted,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idUser,
                Value<String> cursor = const Value.absent(),
                Value<bool> initialSyncCompleted = const Value.absent(),
                Value<String?> lastPullAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStateTableCompanion.insert(
                idUser: idUser,
                cursor: cursor,
                initialSyncCompleted: initialSyncCompleted,
                lastPullAt: lastPullAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTableTable, SyncStateRow>(table),
                  BaseReferences<_$AppDatabase, $SyncStateTableTable, SyncStateRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTableTable,
      SyncStateRow,
      $$SyncStateTableTableFilterComposer,
      $$SyncStateTableTableOrderingComposer,
      $$SyncStateTableTableAnnotationComposer,
      $$SyncStateTableTableCreateCompanionBuilder,
      $$SyncStateTableTableUpdateCompanionBuilder,
      (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTableTable, SyncStateRow>),
      SyncStateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HorseTableTableTableManager get horseTable => $$HorseTableTableTableManager(_db, _db.horseTable);
  $$UserHorseTableTableTableManager get userHorseTable => $$UserHorseTableTableTableManager(_db, _db.userHorseTable);
  $$OutboxTableTableTableManager get outboxTable => $$OutboxTableTableTableManager(_db, _db.outboxTable);
  $$SyncStateTableTableTableManager get syncStateTable => $$SyncStateTableTableTableManager(_db, _db.syncStateTable);
}
