// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HorseTableTable extends HorseTable
    with TableInfo<$HorseTableTable, HorseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorseTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'serverUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'localUpdatedAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta(
    'dirtyFields',
  );
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta(
    'quarantineCode',
  );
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
  static const VerificationMeta _registrationNumberMeta =
      const VerificationMeta('registrationNumber');
  @override
  late final GeneratedColumn<String> registrationNumber =
      GeneratedColumn<String>(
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
  static const VerificationMeta _registerDateMeta = const VerificationMeta(
    'registerDate',
  );
  @override
  late final GeneratedColumn<String> registerDate = GeneratedColumn<String>(
    'registerDate',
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
    'createdBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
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
  VerificationContext validateIntegrity(
    Insertable<HorseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('serverUpdatedAt')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['serverUpdatedAt']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['localUpdatedAt']!,
          _localUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(
        _dirtyFieldsMeta,
        dirtyFields.isAcceptableOrUnknown(
          data['dirtyFields']!,
          _dirtyFieldsMeta,
        ),
      );
    }
    if (data.containsKey('syncState')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta),
      );
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(
          data['quarantineCode']!,
          _quarantineCodeMeta,
        ),
      );
    }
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
    }
    if (data.containsKey('registrationNumber')) {
      context.handle(
        _registrationNumberMeta,
        registrationNumber.isAcceptableOrUnknown(
          data['registrationNumber']!,
          _registrationNumberMeta,
        ),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('breed')) {
      context.handle(
        _breedMeta,
        breed.isAcceptableOrUnknown(data['breed']!, _breedMeta),
      );
    }
    if (data.containsKey('sire')) {
      context.handle(
        _sireMeta,
        sire.isAcceptableOrUnknown(data['sire']!, _sireMeta),
      );
    }
    if (data.containsKey('dame')) {
      context.handle(
        _dameMeta,
        dame.isAcceptableOrUnknown(data['dame']!, _dameMeta),
      );
    }
    if (data.containsKey('dob')) {
      context.handle(
        _dobMeta,
        dob.isAcceptableOrUnknown(data['dob']!, _dobMeta),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('media')) {
      context.handle(
        _mediaMeta,
        media.isAcceptableOrUnknown(data['media']!, _mediaMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('registerDate')) {
      context.handle(
        _registerDateMeta,
        registerDate.isAcceptableOrUnknown(
          data['registerDate']!,
          _registerDateMeta,
        ),
      );
    }
    if (data.containsKey('createdBy')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta),
      );
    }
    if (data.containsKey('updatedBy')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updatedBy']!, _updatedByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorseRow(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serverUpdatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dirtyFields'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncState'],
      )!,
      quarantineCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quarantineCode'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      registrationNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registrationNumber'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      breed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed'],
      ),
      sire: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sire'],
      ),
      dame: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dame'],
      ),
      dob: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dob'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height'],
      ),
      media: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      registerDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registerDate'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdBy'],
      ),
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updatedBy'],
      ),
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
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent
          ? const Value.absent()
          : Value(quarantineCode),
      id: Value(id),
      name: Value(name),
      registrationNumber: registrationNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(registrationNumber),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      breed: breed == null && nullToAbsent
          ? const Value.absent()
          : Value(breed),
      sire: sire == null && nullToAbsent ? const Value.absent() : Value(sire),
      dame: dame == null && nullToAbsent ? const Value.absent() : Value(dame),
      dob: dob == null && nullToAbsent ? const Value.absent() : Value(dob),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      media: media == null && nullToAbsent
          ? const Value.absent()
          : Value(media),
      status: Value(status),
      registerDate: registerDate == null && nullToAbsent
          ? const Value.absent()
          : Value(registerDate),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
    );
  }

  factory HorseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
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
      registrationNumber: serializer.fromJson<String?>(
        json['registrationNumber'],
      ),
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
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt.present
        ? localUpdatedAt.value
        : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present
        ? quarantineCode.value
        : this.quarantineCode,
    id: id ?? this.id,
    name: name ?? this.name,
    registrationNumber: registrationNumber.present
        ? registrationNumber.value
        : this.registrationNumber,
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
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present
          ? data.dirtyFields.value
          : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present
          ? data.quarantineCode.value
          : this.quarantineCode,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      registrationNumber: data.registrationNumber.present
          ? data.registrationNumber.value
          : this.registrationNumber,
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
      registerDate: data.registerDate.present
          ? data.registerDate.value
          : this.registerDate,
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

class $UserHorseTableTable extends UserHorseTable
    with TableInfo<$UserHorseTableTable, UserHorseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserHorseTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'serverUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'localUpdatedAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta(
    'dirtyFields',
  );
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta(
    'quarantineCode',
  );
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
  static const VerificationMeta _idHorseMeta = const VerificationMeta(
    'idHorse',
  );
  @override
  late final GeneratedColumn<String> idHorse = GeneratedColumn<String>(
    'idHorse',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES horse (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _accessTypeMeta = const VerificationMeta(
    'accessType',
  );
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isNew" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'isFavorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isFavorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstAccessAtMeta = const VerificationMeta(
    'firstAccessAt',
  );
  @override
  late final GeneratedColumn<String> firstAccessAt = GeneratedColumn<String>(
    'firstAccessAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessChangedAtMeta = const VerificationMeta(
    'accessChangedAt',
  );
  @override
  late final GeneratedColumn<String> accessChangedAt = GeneratedColumn<String>(
    'accessChangedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registerDateMeta = const VerificationMeta(
    'registerDate',
  );
  @override
  late final GeneratedColumn<String> registerDate = GeneratedColumn<String>(
    'registerDate',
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
  VerificationContext validateIntegrity(
    Insertable<UserHorseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('serverUpdatedAt')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['serverUpdatedAt']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['localUpdatedAt']!,
          _localUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(
        _dirtyFieldsMeta,
        dirtyFields.isAcceptableOrUnknown(
          data['dirtyFields']!,
          _dirtyFieldsMeta,
        ),
      );
    }
    if (data.containsKey('syncState')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta),
      );
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(
          data['quarantineCode']!,
          _quarantineCodeMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('idHorse')) {
      context.handle(
        _idHorseMeta,
        idHorse.isAcceptableOrUnknown(data['idHorse']!, _idHorseMeta),
      );
    } else if (isInserting) {
      context.missing(_idHorseMeta);
    }
    if (data.containsKey('accessType')) {
      context.handle(
        _accessTypeMeta,
        accessType.isAcceptableOrUnknown(data['accessType']!, _accessTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_accessTypeMeta);
    }
    if (data.containsKey('isNew')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['isNew']!, _isNewMeta),
      );
    }
    if (data.containsKey('isFavorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['isFavorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('firstAccessAt')) {
      context.handle(
        _firstAccessAtMeta,
        firstAccessAt.isAcceptableOrUnknown(
          data['firstAccessAt']!,
          _firstAccessAtMeta,
        ),
      );
    }
    if (data.containsKey('accessChangedAt')) {
      context.handle(
        _accessChangedAtMeta,
        accessChangedAt.isAcceptableOrUnknown(
          data['accessChangedAt']!,
          _accessChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('registerDate')) {
      context.handle(
        _registerDateMeta,
        registerDate.isAcceptableOrUnknown(
          data['registerDate']!,
          _registerDateMeta,
        ),
      );
    }
    if (data.containsKey('createdBy')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta),
      );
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
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serverUpdatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dirtyFields'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncState'],
      )!,
      quarantineCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quarantineCode'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      idHorse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idHorse'],
      )!,
      accessType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accessType'],
      )!,
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isNew'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isFavorite'],
      )!,
      firstAccessAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firstAccessAt'],
      ),
      accessChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accessChangedAt'],
      ),
      registerDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registerDate'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdBy'],
      ),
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
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent
          ? const Value.absent()
          : Value(quarantineCode),
      id: Value(id),
      idUser: Value(idUser),
      idHorse: Value(idHorse),
      accessType: Value(accessType),
      isNew: Value(isNew),
      isFavorite: Value(isFavorite),
      firstAccessAt: firstAccessAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstAccessAt),
      accessChangedAt: accessChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(accessChangedAt),
      registerDate: registerDate == null && nullToAbsent
          ? const Value.absent()
          : Value(registerDate),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
    );
  }

  factory UserHorseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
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
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt.present
        ? localUpdatedAt.value
        : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present
        ? quarantineCode.value
        : this.quarantineCode,
    id: id ?? this.id,
    idUser: idUser ?? this.idUser,
    idHorse: idHorse ?? this.idHorse,
    accessType: accessType ?? this.accessType,
    isNew: isNew ?? this.isNew,
    isFavorite: isFavorite ?? this.isFavorite,
    firstAccessAt: firstAccessAt.present
        ? firstAccessAt.value
        : this.firstAccessAt,
    accessChangedAt: accessChangedAt.present
        ? accessChangedAt.value
        : this.accessChangedAt,
    registerDate: registerDate.present ? registerDate.value : this.registerDate,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
  );
  UserHorseRow copyWithCompanion(UserHorseTableCompanion data) {
    return UserHorseRow(
      version: data.version.present ? data.version.value : this.version,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present
          ? data.dirtyFields.value
          : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present
          ? data.quarantineCode.value
          : this.quarantineCode,
      id: data.id.present ? data.id.value : this.id,
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      idHorse: data.idHorse.present ? data.idHorse.value : this.idHorse,
      accessType: data.accessType.present
          ? data.accessType.value
          : this.accessType,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      firstAccessAt: data.firstAccessAt.present
          ? data.firstAccessAt.value
          : this.firstAccessAt,
      accessChangedAt: data.accessChangedAt.present
          ? data.accessChangedAt.value
          : this.accessChangedAt,
      registerDate: data.registerDate.present
          ? data.registerDate.value
          : this.registerDate,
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

class $OutboxTableTable extends OutboxTable
    with TableInfo<$OutboxTableTable, OutboxRow> {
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'nextAttemptAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastCodeMeta = const VerificationMeta(
    'lastCode',
  );
  @override
  late final GeneratedColumn<String> lastCode = GeneratedColumn<String>(
    'lastCode',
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
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entityId')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entityId']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('nextAttemptAt')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['nextAttemptAt']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('lastCode')) {
      context.handle(
        _lastCodeMeta,
        lastCode.isAcceptableOrUnknown(data['lastCode']!, _lastCodeMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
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
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entityId'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}nextAttemptAt'],
      ),
      lastCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastCode'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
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
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastCode: lastCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCode),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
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
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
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
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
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
  int get hashCode => Object.hash(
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
  );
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

class $SyncStateTableTable extends SyncStateTable
    with TableInfo<$SyncStateTableTable, SyncStateRow> {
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
  static const VerificationMeta _initialSyncCompletedMeta =
      const VerificationMeta('initialSyncCompleted');
  @override
  late final GeneratedColumn<bool> initialSyncCompleted = GeneratedColumn<bool>(
    'initialSyncCompleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("initialSyncCompleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta(
    'lastPullAt',
  );
  @override
  late final GeneratedColumn<String> lastPullAt = GeneratedColumn<String>(
    'lastPullAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idUser,
    cursor,
    initialSyncCompleted,
    lastPullAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('initialSyncCompleted')) {
      context.handle(
        _initialSyncCompletedMeta,
        initialSyncCompleted.isAcceptableOrUnknown(
          data['initialSyncCompleted']!,
          _initialSyncCompletedMeta,
        ),
      );
    }
    if (data.containsKey('lastPullAt')) {
      context.handle(
        _lastPullAtMeta,
        lastPullAt.isAcceptableOrUnknown(data['lastPullAt']!, _lastPullAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idUser};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      )!,
      initialSyncCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}initialSyncCompleted'],
      )!,
      lastPullAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastPullAt'],
      ),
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
  const SyncStateRow({
    required this.idUser,
    required this.cursor,
    required this.initialSyncCompleted,
    this.lastPullAt,
  });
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
      lastPullAt: lastPullAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPullAt),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      idUser: serializer.fromJson<String>(json['idUser']),
      cursor: serializer.fromJson<String>(json['cursor']),
      initialSyncCompleted: serializer.fromJson<bool>(
        json['initialSyncCompleted'],
      ),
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
      lastPullAt: data.lastPullAt.present
          ? data.lastPullAt.value
          : this.lastPullAt,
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
  int get hashCode =>
      Object.hash(idUser, cursor, initialSyncCompleted, lastPullAt);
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
      if (initialSyncCompleted != null)
        'initialSyncCompleted': initialSyncCompleted,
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

class $WorkoutTableTable extends WorkoutTable
    with TableInfo<$WorkoutTableTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _serverUpdatedAtMeta = const VerificationMeta(
    'serverUpdatedAt',
  );
  @override
  late final GeneratedColumn<String> serverUpdatedAt = GeneratedColumn<String>(
    'serverUpdatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'localUpdatedAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta(
    'dirtyFields',
  );
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta(
    'quarantineCode',
  );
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
  static const VerificationMeta _idHorseMeta = const VerificationMeta(
    'idHorse',
  );
  @override
  late final GeneratedColumn<String> idHorse = GeneratedColumn<String>(
    'idHorse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trainerMeta = const VerificationMeta(
    'trainer',
  );
  @override
  late final GeneratedColumn<String> trainer = GeneratedColumn<String>(
    'trainer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _jockeyMeta = const VerificationMeta('jockey');
  @override
  late final GeneratedColumn<String> jockey = GeneratedColumn<String>(
    'jockey',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _racecourseMeta = const VerificationMeta(
    'racecourse',
  );
  @override
  late final GeneratedColumn<String> racecourse = GeneratedColumn<String>(
    'racecourse',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _surfaceMeta = const VerificationMeta(
    'surface',
  );
  @override
  late final GeneratedColumn<String> surface = GeneratedColumn<String>(
    'surface',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _distanceMeta = const VerificationMeta(
    'distance',
  );
  @override
  late final GeneratedColumn<String> distance = GeneratedColumn<String>(
    'distance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _workoutTypeMeta = const VerificationMeta(
    'workoutType',
  );
  @override
  late final GeneratedColumn<String> workoutType = GeneratedColumn<String>(
    'workoutType',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _workoutTimeMeta = const VerificationMeta(
    'workoutTime',
  );
  @override
  late final GeneratedColumn<String> workoutTime = GeneratedColumn<String>(
    'workoutTime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _trackConditionMeta = const VerificationMeta(
    'trackCondition',
  );
  @override
  late final GeneratedColumn<String> trackCondition = GeneratedColumn<String>(
    'trackCondition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _weatherDataMeta = const VerificationMeta(
    'weatherData',
  );
  @override
  late final GeneratedColumn<String> weatherData = GeneratedColumn<String>(
    'weatherData',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _customColorMeta = const VerificationMeta(
    'customColor',
  );
  @override
  late final GeneratedColumn<String> customColor = GeneratedColumn<String>(
    'customColor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isCalendarMeta = const VerificationMeta(
    'isCalendar',
  );
  @override
  late final GeneratedColumn<bool> isCalendar = GeneratedColumn<bool>(
    'isCalendar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isCalendar" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _commentsMeta = const VerificationMeta(
    'comments',
  );
  @override
  late final GeneratedColumn<String> comments = GeneratedColumn<String>(
    'comments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isVisibleCommentsMeta = const VerificationMeta(
    'isVisibleComments',
  );
  @override
  late final GeneratedColumn<bool> isVisibleComments = GeneratedColumn<bool>(
    'isVisibleComments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isVisibleComments" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'sessionId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualDistanceFurlongsMeta =
      const VerificationMeta('actualDistanceFurlongs');
  @override
  late final GeneratedColumn<int> actualDistanceFurlongs = GeneratedColumn<int>(
    'actualDistanceFurlongs',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _utcOffsetMeta = const VerificationMeta(
    'utcOffset',
  );
  @override
  late final GeneratedColumn<int> utcOffset = GeneratedColumn<int>(
    'utcOffset',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lapsMeta = const VerificationMeta('laps');
  @override
  late final GeneratedColumn<String> laps = GeneratedColumn<String>(
    'laps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _registerDateMeta = const VerificationMeta(
    'registerDate',
  );
  @override
  late final GeneratedColumn<String> registerDate = GeneratedColumn<String>(
    'registerDate',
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
    'createdBy',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'createdByName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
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
    idHorse,
    date,
    trainer,
    jockey,
    racecourse,
    surface,
    distance,
    workoutType,
    workoutTime,
    trackCondition,
    weatherData,
    media,
    customColor,
    isCalendar,
    comments,
    isVisibleComments,
    sessionId,
    actualDistanceFurlongs,
    utcOffset,
    laps,
    registerDate,
    createdBy,
    createdByName,
    updatedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('serverUpdatedAt')) {
      context.handle(
        _serverUpdatedAtMeta,
        serverUpdatedAt.isAcceptableOrUnknown(
          data['serverUpdatedAt']!,
          _serverUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['localUpdatedAt']!,
          _localUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(
        _dirtyFieldsMeta,
        dirtyFields.isAcceptableOrUnknown(
          data['dirtyFields']!,
          _dirtyFieldsMeta,
        ),
      );
    }
    if (data.containsKey('syncState')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta),
      );
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(
          data['quarantineCode']!,
          _quarantineCodeMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idHorse')) {
      context.handle(
        _idHorseMeta,
        idHorse.isAcceptableOrUnknown(data['idHorse']!, _idHorseMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('trainer')) {
      context.handle(
        _trainerMeta,
        trainer.isAcceptableOrUnknown(data['trainer']!, _trainerMeta),
      );
    }
    if (data.containsKey('jockey')) {
      context.handle(
        _jockeyMeta,
        jockey.isAcceptableOrUnknown(data['jockey']!, _jockeyMeta),
      );
    }
    if (data.containsKey('racecourse')) {
      context.handle(
        _racecourseMeta,
        racecourse.isAcceptableOrUnknown(data['racecourse']!, _racecourseMeta),
      );
    }
    if (data.containsKey('surface')) {
      context.handle(
        _surfaceMeta,
        surface.isAcceptableOrUnknown(data['surface']!, _surfaceMeta),
      );
    }
    if (data.containsKey('distance')) {
      context.handle(
        _distanceMeta,
        distance.isAcceptableOrUnknown(data['distance']!, _distanceMeta),
      );
    }
    if (data.containsKey('workoutType')) {
      context.handle(
        _workoutTypeMeta,
        workoutType.isAcceptableOrUnknown(
          data['workoutType']!,
          _workoutTypeMeta,
        ),
      );
    }
    if (data.containsKey('workoutTime')) {
      context.handle(
        _workoutTimeMeta,
        workoutTime.isAcceptableOrUnknown(
          data['workoutTime']!,
          _workoutTimeMeta,
        ),
      );
    }
    if (data.containsKey('trackCondition')) {
      context.handle(
        _trackConditionMeta,
        trackCondition.isAcceptableOrUnknown(
          data['trackCondition']!,
          _trackConditionMeta,
        ),
      );
    }
    if (data.containsKey('weatherData')) {
      context.handle(
        _weatherDataMeta,
        weatherData.isAcceptableOrUnknown(
          data['weatherData']!,
          _weatherDataMeta,
        ),
      );
    }
    if (data.containsKey('media')) {
      context.handle(
        _mediaMeta,
        media.isAcceptableOrUnknown(data['media']!, _mediaMeta),
      );
    }
    if (data.containsKey('customColor')) {
      context.handle(
        _customColorMeta,
        customColor.isAcceptableOrUnknown(
          data['customColor']!,
          _customColorMeta,
        ),
      );
    }
    if (data.containsKey('isCalendar')) {
      context.handle(
        _isCalendarMeta,
        isCalendar.isAcceptableOrUnknown(data['isCalendar']!, _isCalendarMeta),
      );
    }
    if (data.containsKey('comments')) {
      context.handle(
        _commentsMeta,
        comments.isAcceptableOrUnknown(data['comments']!, _commentsMeta),
      );
    }
    if (data.containsKey('isVisibleComments')) {
      context.handle(
        _isVisibleCommentsMeta,
        isVisibleComments.isAcceptableOrUnknown(
          data['isVisibleComments']!,
          _isVisibleCommentsMeta,
        ),
      );
    }
    if (data.containsKey('sessionId')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['sessionId']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('actualDistanceFurlongs')) {
      context.handle(
        _actualDistanceFurlongsMeta,
        actualDistanceFurlongs.isAcceptableOrUnknown(
          data['actualDistanceFurlongs']!,
          _actualDistanceFurlongsMeta,
        ),
      );
    }
    if (data.containsKey('utcOffset')) {
      context.handle(
        _utcOffsetMeta,
        utcOffset.isAcceptableOrUnknown(data['utcOffset']!, _utcOffsetMeta),
      );
    }
    if (data.containsKey('laps')) {
      context.handle(
        _lapsMeta,
        laps.isAcceptableOrUnknown(data['laps']!, _lapsMeta),
      );
    }
    if (data.containsKey('registerDate')) {
      context.handle(
        _registerDateMeta,
        registerDate.isAcceptableOrUnknown(
          data['registerDate']!,
          _registerDateMeta,
        ),
      );
    }
    if (data.containsKey('createdBy')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['createdBy']!, _createdByMeta),
      );
    }
    if (data.containsKey('createdByName')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['createdByName']!,
          _createdByNameMeta,
        ),
      );
    }
    if (data.containsKey('updatedBy')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updatedBy']!, _updatedByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      serverUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serverUpdatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dirtyFields'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncState'],
      )!,
      quarantineCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quarantineCode'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      idHorse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idHorse'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      trainer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trainer'],
      )!,
      jockey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jockey'],
      )!,
      racecourse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}racecourse'],
      )!,
      surface: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surface'],
      )!,
      distance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distance'],
      )!,
      workoutType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workoutType'],
      )!,
      workoutTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workoutTime'],
      )!,
      trackCondition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trackCondition'],
      )!,
      weatherData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weatherData'],
      ),
      media: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media'],
      ),
      customColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customColor'],
      )!,
      isCalendar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isCalendar'],
      )!,
      comments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comments'],
      )!,
      isVisibleComments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isVisibleComments'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sessionId'],
      ),
      actualDistanceFurlongs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualDistanceFurlongs'],
      ),
      utcOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utcOffset'],
      ),
      laps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}laps'],
      )!,
      registerDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registerDate'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdBy'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}createdByName'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updatedBy'],
      ),
    );
  }

  @override
  $WorkoutTableTable createAlias(String alias) {
    return $WorkoutTableTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final int version;
  final String? serverUpdatedAt;
  final DateTime? localUpdatedAt;
  final String dirtyFields;
  final String syncState;
  final String? quarantineCode;
  final String id;
  final String? idHorse;
  final String date;
  final String trainer;
  final String jockey;
  final String racecourse;
  final String surface;
  final String distance;
  final String workoutType;
  final String workoutTime;
  final String trackCondition;
  final String? weatherData;
  final String? media;
  final String customColor;
  final bool isCalendar;
  final String comments;
  final bool isVisibleComments;
  final String? sessionId;
  final int? actualDistanceFurlongs;
  final int? utcOffset;
  final String laps;
  final String? registerDate;
  final String? createdBy;
  final String createdByName;
  final String? updatedBy;
  const WorkoutRow({
    required this.version,
    this.serverUpdatedAt,
    this.localUpdatedAt,
    required this.dirtyFields,
    required this.syncState,
    this.quarantineCode,
    required this.id,
    this.idHorse,
    required this.date,
    required this.trainer,
    required this.jockey,
    required this.racecourse,
    required this.surface,
    required this.distance,
    required this.workoutType,
    required this.workoutTime,
    required this.trackCondition,
    this.weatherData,
    this.media,
    required this.customColor,
    required this.isCalendar,
    required this.comments,
    required this.isVisibleComments,
    this.sessionId,
    this.actualDistanceFurlongs,
    this.utcOffset,
    required this.laps,
    this.registerDate,
    this.createdBy,
    required this.createdByName,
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
    if (!nullToAbsent || idHorse != null) {
      map['idHorse'] = Variable<String>(idHorse);
    }
    map['date'] = Variable<String>(date);
    map['trainer'] = Variable<String>(trainer);
    map['jockey'] = Variable<String>(jockey);
    map['racecourse'] = Variable<String>(racecourse);
    map['surface'] = Variable<String>(surface);
    map['distance'] = Variable<String>(distance);
    map['workoutType'] = Variable<String>(workoutType);
    map['workoutTime'] = Variable<String>(workoutTime);
    map['trackCondition'] = Variable<String>(trackCondition);
    if (!nullToAbsent || weatherData != null) {
      map['weatherData'] = Variable<String>(weatherData);
    }
    if (!nullToAbsent || media != null) {
      map['media'] = Variable<String>(media);
    }
    map['customColor'] = Variable<String>(customColor);
    map['isCalendar'] = Variable<bool>(isCalendar);
    map['comments'] = Variable<String>(comments);
    map['isVisibleComments'] = Variable<bool>(isVisibleComments);
    if (!nullToAbsent || sessionId != null) {
      map['sessionId'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || actualDistanceFurlongs != null) {
      map['actualDistanceFurlongs'] = Variable<int>(actualDistanceFurlongs);
    }
    if (!nullToAbsent || utcOffset != null) {
      map['utcOffset'] = Variable<int>(utcOffset);
    }
    map['laps'] = Variable<String>(laps);
    if (!nullToAbsent || registerDate != null) {
      map['registerDate'] = Variable<String>(registerDate);
    }
    if (!nullToAbsent || createdBy != null) {
      map['createdBy'] = Variable<String>(createdBy);
    }
    map['createdByName'] = Variable<String>(createdByName);
    if (!nullToAbsent || updatedBy != null) {
      map['updatedBy'] = Variable<String>(updatedBy);
    }
    return map;
  }

  WorkoutTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutTableCompanion(
      version: Value(version),
      serverUpdatedAt: serverUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUpdatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent
          ? const Value.absent()
          : Value(quarantineCode),
      id: Value(id),
      idHorse: idHorse == null && nullToAbsent
          ? const Value.absent()
          : Value(idHorse),
      date: Value(date),
      trainer: Value(trainer),
      jockey: Value(jockey),
      racecourse: Value(racecourse),
      surface: Value(surface),
      distance: Value(distance),
      workoutType: Value(workoutType),
      workoutTime: Value(workoutTime),
      trackCondition: Value(trackCondition),
      weatherData: weatherData == null && nullToAbsent
          ? const Value.absent()
          : Value(weatherData),
      media: media == null && nullToAbsent
          ? const Value.absent()
          : Value(media),
      customColor: Value(customColor),
      isCalendar: Value(isCalendar),
      comments: Value(comments),
      isVisibleComments: Value(isVisibleComments),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      actualDistanceFurlongs: actualDistanceFurlongs == null && nullToAbsent
          ? const Value.absent()
          : Value(actualDistanceFurlongs),
      utcOffset: utcOffset == null && nullToAbsent
          ? const Value.absent()
          : Value(utcOffset),
      laps: Value(laps),
      registerDate: registerDate == null && nullToAbsent
          ? const Value.absent()
          : Value(registerDate),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      createdByName: Value(createdByName),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      version: serializer.fromJson<int>(json['version']),
      serverUpdatedAt: serializer.fromJson<String?>(json['serverUpdatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime?>(json['localUpdatedAt']),
      dirtyFields: serializer.fromJson<String>(json['dirtyFields']),
      syncState: serializer.fromJson<String>(json['syncState']),
      quarantineCode: serializer.fromJson<String?>(json['quarantineCode']),
      id: serializer.fromJson<String>(json['id']),
      idHorse: serializer.fromJson<String?>(json['idHorse']),
      date: serializer.fromJson<String>(json['date']),
      trainer: serializer.fromJson<String>(json['trainer']),
      jockey: serializer.fromJson<String>(json['jockey']),
      racecourse: serializer.fromJson<String>(json['racecourse']),
      surface: serializer.fromJson<String>(json['surface']),
      distance: serializer.fromJson<String>(json['distance']),
      workoutType: serializer.fromJson<String>(json['workoutType']),
      workoutTime: serializer.fromJson<String>(json['workoutTime']),
      trackCondition: serializer.fromJson<String>(json['trackCondition']),
      weatherData: serializer.fromJson<String?>(json['weatherData']),
      media: serializer.fromJson<String?>(json['media']),
      customColor: serializer.fromJson<String>(json['customColor']),
      isCalendar: serializer.fromJson<bool>(json['isCalendar']),
      comments: serializer.fromJson<String>(json['comments']),
      isVisibleComments: serializer.fromJson<bool>(json['isVisibleComments']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      actualDistanceFurlongs: serializer.fromJson<int?>(
        json['actualDistanceFurlongs'],
      ),
      utcOffset: serializer.fromJson<int?>(json['utcOffset']),
      laps: serializer.fromJson<String>(json['laps']),
      registerDate: serializer.fromJson<String?>(json['registerDate']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      createdByName: serializer.fromJson<String>(json['createdByName']),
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
      'idHorse': serializer.toJson<String?>(idHorse),
      'date': serializer.toJson<String>(date),
      'trainer': serializer.toJson<String>(trainer),
      'jockey': serializer.toJson<String>(jockey),
      'racecourse': serializer.toJson<String>(racecourse),
      'surface': serializer.toJson<String>(surface),
      'distance': serializer.toJson<String>(distance),
      'workoutType': serializer.toJson<String>(workoutType),
      'workoutTime': serializer.toJson<String>(workoutTime),
      'trackCondition': serializer.toJson<String>(trackCondition),
      'weatherData': serializer.toJson<String?>(weatherData),
      'media': serializer.toJson<String?>(media),
      'customColor': serializer.toJson<String>(customColor),
      'isCalendar': serializer.toJson<bool>(isCalendar),
      'comments': serializer.toJson<String>(comments),
      'isVisibleComments': serializer.toJson<bool>(isVisibleComments),
      'sessionId': serializer.toJson<String?>(sessionId),
      'actualDistanceFurlongs': serializer.toJson<int?>(actualDistanceFurlongs),
      'utcOffset': serializer.toJson<int?>(utcOffset),
      'laps': serializer.toJson<String>(laps),
      'registerDate': serializer.toJson<String?>(registerDate),
      'createdBy': serializer.toJson<String?>(createdBy),
      'createdByName': serializer.toJson<String>(createdByName),
      'updatedBy': serializer.toJson<String?>(updatedBy),
    };
  }

  WorkoutRow copyWith({
    int? version,
    Value<String?> serverUpdatedAt = const Value.absent(),
    Value<DateTime?> localUpdatedAt = const Value.absent(),
    String? dirtyFields,
    String? syncState,
    Value<String?> quarantineCode = const Value.absent(),
    String? id,
    Value<String?> idHorse = const Value.absent(),
    String? date,
    String? trainer,
    String? jockey,
    String? racecourse,
    String? surface,
    String? distance,
    String? workoutType,
    String? workoutTime,
    String? trackCondition,
    Value<String?> weatherData = const Value.absent(),
    Value<String?> media = const Value.absent(),
    String? customColor,
    bool? isCalendar,
    String? comments,
    bool? isVisibleComments,
    Value<String?> sessionId = const Value.absent(),
    Value<int?> actualDistanceFurlongs = const Value.absent(),
    Value<int?> utcOffset = const Value.absent(),
    String? laps,
    Value<String?> registerDate = const Value.absent(),
    Value<String?> createdBy = const Value.absent(),
    String? createdByName,
    Value<String?> updatedBy = const Value.absent(),
  }) => WorkoutRow(
    version: version ?? this.version,
    serverUpdatedAt: serverUpdatedAt.present
        ? serverUpdatedAt.value
        : this.serverUpdatedAt,
    localUpdatedAt: localUpdatedAt.present
        ? localUpdatedAt.value
        : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present
        ? quarantineCode.value
        : this.quarantineCode,
    id: id ?? this.id,
    idHorse: idHorse.present ? idHorse.value : this.idHorse,
    date: date ?? this.date,
    trainer: trainer ?? this.trainer,
    jockey: jockey ?? this.jockey,
    racecourse: racecourse ?? this.racecourse,
    surface: surface ?? this.surface,
    distance: distance ?? this.distance,
    workoutType: workoutType ?? this.workoutType,
    workoutTime: workoutTime ?? this.workoutTime,
    trackCondition: trackCondition ?? this.trackCondition,
    weatherData: weatherData.present ? weatherData.value : this.weatherData,
    media: media.present ? media.value : this.media,
    customColor: customColor ?? this.customColor,
    isCalendar: isCalendar ?? this.isCalendar,
    comments: comments ?? this.comments,
    isVisibleComments: isVisibleComments ?? this.isVisibleComments,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    actualDistanceFurlongs: actualDistanceFurlongs.present
        ? actualDistanceFurlongs.value
        : this.actualDistanceFurlongs,
    utcOffset: utcOffset.present ? utcOffset.value : this.utcOffset,
    laps: laps ?? this.laps,
    registerDate: registerDate.present ? registerDate.value : this.registerDate,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    createdByName: createdByName ?? this.createdByName,
    updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
  );
  WorkoutRow copyWithCompanion(WorkoutTableCompanion data) {
    return WorkoutRow(
      version: data.version.present ? data.version.value : this.version,
      serverUpdatedAt: data.serverUpdatedAt.present
          ? data.serverUpdatedAt.value
          : this.serverUpdatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present
          ? data.dirtyFields.value
          : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present
          ? data.quarantineCode.value
          : this.quarantineCode,
      id: data.id.present ? data.id.value : this.id,
      idHorse: data.idHorse.present ? data.idHorse.value : this.idHorse,
      date: data.date.present ? data.date.value : this.date,
      trainer: data.trainer.present ? data.trainer.value : this.trainer,
      jockey: data.jockey.present ? data.jockey.value : this.jockey,
      racecourse: data.racecourse.present
          ? data.racecourse.value
          : this.racecourse,
      surface: data.surface.present ? data.surface.value : this.surface,
      distance: data.distance.present ? data.distance.value : this.distance,
      workoutType: data.workoutType.present
          ? data.workoutType.value
          : this.workoutType,
      workoutTime: data.workoutTime.present
          ? data.workoutTime.value
          : this.workoutTime,
      trackCondition: data.trackCondition.present
          ? data.trackCondition.value
          : this.trackCondition,
      weatherData: data.weatherData.present
          ? data.weatherData.value
          : this.weatherData,
      media: data.media.present ? data.media.value : this.media,
      customColor: data.customColor.present
          ? data.customColor.value
          : this.customColor,
      isCalendar: data.isCalendar.present
          ? data.isCalendar.value
          : this.isCalendar,
      comments: data.comments.present ? data.comments.value : this.comments,
      isVisibleComments: data.isVisibleComments.present
          ? data.isVisibleComments.value
          : this.isVisibleComments,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      actualDistanceFurlongs: data.actualDistanceFurlongs.present
          ? data.actualDistanceFurlongs.value
          : this.actualDistanceFurlongs,
      utcOffset: data.utcOffset.present ? data.utcOffset.value : this.utcOffset,
      laps: data.laps.present ? data.laps.value : this.laps,
      registerDate: data.registerDate.present
          ? data.registerDate.value
          : this.registerDate,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('idHorse: $idHorse, ')
          ..write('date: $date, ')
          ..write('trainer: $trainer, ')
          ..write('jockey: $jockey, ')
          ..write('racecourse: $racecourse, ')
          ..write('surface: $surface, ')
          ..write('distance: $distance, ')
          ..write('workoutType: $workoutType, ')
          ..write('workoutTime: $workoutTime, ')
          ..write('trackCondition: $trackCondition, ')
          ..write('weatherData: $weatherData, ')
          ..write('media: $media, ')
          ..write('customColor: $customColor, ')
          ..write('isCalendar: $isCalendar, ')
          ..write('comments: $comments, ')
          ..write('isVisibleComments: $isVisibleComments, ')
          ..write('sessionId: $sessionId, ')
          ..write('actualDistanceFurlongs: $actualDistanceFurlongs, ')
          ..write('utcOffset: $utcOffset, ')
          ..write('laps: $laps, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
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
    idHorse,
    date,
    trainer,
    jockey,
    racecourse,
    surface,
    distance,
    workoutType,
    workoutTime,
    trackCondition,
    weatherData,
    media,
    customColor,
    isCalendar,
    comments,
    isVisibleComments,
    sessionId,
    actualDistanceFurlongs,
    utcOffset,
    laps,
    registerDate,
    createdBy,
    createdByName,
    updatedBy,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.version == this.version &&
          other.serverUpdatedAt == this.serverUpdatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.dirtyFields == this.dirtyFields &&
          other.syncState == this.syncState &&
          other.quarantineCode == this.quarantineCode &&
          other.id == this.id &&
          other.idHorse == this.idHorse &&
          other.date == this.date &&
          other.trainer == this.trainer &&
          other.jockey == this.jockey &&
          other.racecourse == this.racecourse &&
          other.surface == this.surface &&
          other.distance == this.distance &&
          other.workoutType == this.workoutType &&
          other.workoutTime == this.workoutTime &&
          other.trackCondition == this.trackCondition &&
          other.weatherData == this.weatherData &&
          other.media == this.media &&
          other.customColor == this.customColor &&
          other.isCalendar == this.isCalendar &&
          other.comments == this.comments &&
          other.isVisibleComments == this.isVisibleComments &&
          other.sessionId == this.sessionId &&
          other.actualDistanceFurlongs == this.actualDistanceFurlongs &&
          other.utcOffset == this.utcOffset &&
          other.laps == this.laps &&
          other.registerDate == this.registerDate &&
          other.createdBy == this.createdBy &&
          other.createdByName == this.createdByName &&
          other.updatedBy == this.updatedBy);
}

class WorkoutTableCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<int> version;
  final Value<String?> serverUpdatedAt;
  final Value<DateTime?> localUpdatedAt;
  final Value<String> dirtyFields;
  final Value<String> syncState;
  final Value<String?> quarantineCode;
  final Value<String> id;
  final Value<String?> idHorse;
  final Value<String> date;
  final Value<String> trainer;
  final Value<String> jockey;
  final Value<String> racecourse;
  final Value<String> surface;
  final Value<String> distance;
  final Value<String> workoutType;
  final Value<String> workoutTime;
  final Value<String> trackCondition;
  final Value<String?> weatherData;
  final Value<String?> media;
  final Value<String> customColor;
  final Value<bool> isCalendar;
  final Value<String> comments;
  final Value<bool> isVisibleComments;
  final Value<String?> sessionId;
  final Value<int?> actualDistanceFurlongs;
  final Value<int?> utcOffset;
  final Value<String> laps;
  final Value<String?> registerDate;
  final Value<String?> createdBy;
  final Value<String> createdByName;
  final Value<String?> updatedBy;
  final Value<int> rowid;
  const WorkoutTableCompanion({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    this.id = const Value.absent(),
    this.idHorse = const Value.absent(),
    this.date = const Value.absent(),
    this.trainer = const Value.absent(),
    this.jockey = const Value.absent(),
    this.racecourse = const Value.absent(),
    this.surface = const Value.absent(),
    this.distance = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.workoutTime = const Value.absent(),
    this.trackCondition = const Value.absent(),
    this.weatherData = const Value.absent(),
    this.media = const Value.absent(),
    this.customColor = const Value.absent(),
    this.isCalendar = const Value.absent(),
    this.comments = const Value.absent(),
    this.isVisibleComments = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.actualDistanceFurlongs = const Value.absent(),
    this.utcOffset = const Value.absent(),
    this.laps = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutTableCompanion.insert({
    this.version = const Value.absent(),
    this.serverUpdatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    required String id,
    this.idHorse = const Value.absent(),
    required String date,
    this.trainer = const Value.absent(),
    this.jockey = const Value.absent(),
    this.racecourse = const Value.absent(),
    this.surface = const Value.absent(),
    this.distance = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.workoutTime = const Value.absent(),
    this.trackCondition = const Value.absent(),
    this.weatherData = const Value.absent(),
    this.media = const Value.absent(),
    this.customColor = const Value.absent(),
    this.isCalendar = const Value.absent(),
    this.comments = const Value.absent(),
    this.isVisibleComments = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.actualDistanceFurlongs = const Value.absent(),
    this.utcOffset = const Value.absent(),
    this.laps = const Value.absent(),
    this.registerDate = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date);
  static Insertable<WorkoutRow> custom({
    Expression<int>? version,
    Expression<String>? serverUpdatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? dirtyFields,
    Expression<String>? syncState,
    Expression<String>? quarantineCode,
    Expression<String>? id,
    Expression<String>? idHorse,
    Expression<String>? date,
    Expression<String>? trainer,
    Expression<String>? jockey,
    Expression<String>? racecourse,
    Expression<String>? surface,
    Expression<String>? distance,
    Expression<String>? workoutType,
    Expression<String>? workoutTime,
    Expression<String>? trackCondition,
    Expression<String>? weatherData,
    Expression<String>? media,
    Expression<String>? customColor,
    Expression<bool>? isCalendar,
    Expression<String>? comments,
    Expression<bool>? isVisibleComments,
    Expression<String>? sessionId,
    Expression<int>? actualDistanceFurlongs,
    Expression<int>? utcOffset,
    Expression<String>? laps,
    Expression<String>? registerDate,
    Expression<String>? createdBy,
    Expression<String>? createdByName,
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
      if (idHorse != null) 'idHorse': idHorse,
      if (date != null) 'date': date,
      if (trainer != null) 'trainer': trainer,
      if (jockey != null) 'jockey': jockey,
      if (racecourse != null) 'racecourse': racecourse,
      if (surface != null) 'surface': surface,
      if (distance != null) 'distance': distance,
      if (workoutType != null) 'workoutType': workoutType,
      if (workoutTime != null) 'workoutTime': workoutTime,
      if (trackCondition != null) 'trackCondition': trackCondition,
      if (weatherData != null) 'weatherData': weatherData,
      if (media != null) 'media': media,
      if (customColor != null) 'customColor': customColor,
      if (isCalendar != null) 'isCalendar': isCalendar,
      if (comments != null) 'comments': comments,
      if (isVisibleComments != null) 'isVisibleComments': isVisibleComments,
      if (sessionId != null) 'sessionId': sessionId,
      if (actualDistanceFurlongs != null)
        'actualDistanceFurlongs': actualDistanceFurlongs,
      if (utcOffset != null) 'utcOffset': utcOffset,
      if (laps != null) 'laps': laps,
      if (registerDate != null) 'registerDate': registerDate,
      if (createdBy != null) 'createdBy': createdBy,
      if (createdByName != null) 'createdByName': createdByName,
      if (updatedBy != null) 'updatedBy': updatedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutTableCompanion copyWith({
    Value<int>? version,
    Value<String?>? serverUpdatedAt,
    Value<DateTime?>? localUpdatedAt,
    Value<String>? dirtyFields,
    Value<String>? syncState,
    Value<String?>? quarantineCode,
    Value<String>? id,
    Value<String?>? idHorse,
    Value<String>? date,
    Value<String>? trainer,
    Value<String>? jockey,
    Value<String>? racecourse,
    Value<String>? surface,
    Value<String>? distance,
    Value<String>? workoutType,
    Value<String>? workoutTime,
    Value<String>? trackCondition,
    Value<String?>? weatherData,
    Value<String?>? media,
    Value<String>? customColor,
    Value<bool>? isCalendar,
    Value<String>? comments,
    Value<bool>? isVisibleComments,
    Value<String?>? sessionId,
    Value<int?>? actualDistanceFurlongs,
    Value<int?>? utcOffset,
    Value<String>? laps,
    Value<String?>? registerDate,
    Value<String?>? createdBy,
    Value<String>? createdByName,
    Value<String?>? updatedBy,
    Value<int>? rowid,
  }) {
    return WorkoutTableCompanion(
      version: version ?? this.version,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      dirtyFields: dirtyFields ?? this.dirtyFields,
      syncState: syncState ?? this.syncState,
      quarantineCode: quarantineCode ?? this.quarantineCode,
      id: id ?? this.id,
      idHorse: idHorse ?? this.idHorse,
      date: date ?? this.date,
      trainer: trainer ?? this.trainer,
      jockey: jockey ?? this.jockey,
      racecourse: racecourse ?? this.racecourse,
      surface: surface ?? this.surface,
      distance: distance ?? this.distance,
      workoutType: workoutType ?? this.workoutType,
      workoutTime: workoutTime ?? this.workoutTime,
      trackCondition: trackCondition ?? this.trackCondition,
      weatherData: weatherData ?? this.weatherData,
      media: media ?? this.media,
      customColor: customColor ?? this.customColor,
      isCalendar: isCalendar ?? this.isCalendar,
      comments: comments ?? this.comments,
      isVisibleComments: isVisibleComments ?? this.isVisibleComments,
      sessionId: sessionId ?? this.sessionId,
      actualDistanceFurlongs:
          actualDistanceFurlongs ?? this.actualDistanceFurlongs,
      utcOffset: utcOffset ?? this.utcOffset,
      laps: laps ?? this.laps,
      registerDate: registerDate ?? this.registerDate,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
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
    if (idHorse.present) {
      map['idHorse'] = Variable<String>(idHorse.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (trainer.present) {
      map['trainer'] = Variable<String>(trainer.value);
    }
    if (jockey.present) {
      map['jockey'] = Variable<String>(jockey.value);
    }
    if (racecourse.present) {
      map['racecourse'] = Variable<String>(racecourse.value);
    }
    if (surface.present) {
      map['surface'] = Variable<String>(surface.value);
    }
    if (distance.present) {
      map['distance'] = Variable<String>(distance.value);
    }
    if (workoutType.present) {
      map['workoutType'] = Variable<String>(workoutType.value);
    }
    if (workoutTime.present) {
      map['workoutTime'] = Variable<String>(workoutTime.value);
    }
    if (trackCondition.present) {
      map['trackCondition'] = Variable<String>(trackCondition.value);
    }
    if (weatherData.present) {
      map['weatherData'] = Variable<String>(weatherData.value);
    }
    if (media.present) {
      map['media'] = Variable<String>(media.value);
    }
    if (customColor.present) {
      map['customColor'] = Variable<String>(customColor.value);
    }
    if (isCalendar.present) {
      map['isCalendar'] = Variable<bool>(isCalendar.value);
    }
    if (comments.present) {
      map['comments'] = Variable<String>(comments.value);
    }
    if (isVisibleComments.present) {
      map['isVisibleComments'] = Variable<bool>(isVisibleComments.value);
    }
    if (sessionId.present) {
      map['sessionId'] = Variable<String>(sessionId.value);
    }
    if (actualDistanceFurlongs.present) {
      map['actualDistanceFurlongs'] = Variable<int>(
        actualDistanceFurlongs.value,
      );
    }
    if (utcOffset.present) {
      map['utcOffset'] = Variable<int>(utcOffset.value);
    }
    if (laps.present) {
      map['laps'] = Variable<String>(laps.value);
    }
    if (registerDate.present) {
      map['registerDate'] = Variable<String>(registerDate.value);
    }
    if (createdBy.present) {
      map['createdBy'] = Variable<String>(createdBy.value);
    }
    if (createdByName.present) {
      map['createdByName'] = Variable<String>(createdByName.value);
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
    return (StringBuffer('WorkoutTableCompanion(')
          ..write('version: $version, ')
          ..write('serverUpdatedAt: $serverUpdatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('id: $id, ')
          ..write('idHorse: $idHorse, ')
          ..write('date: $date, ')
          ..write('trainer: $trainer, ')
          ..write('jockey: $jockey, ')
          ..write('racecourse: $racecourse, ')
          ..write('surface: $surface, ')
          ..write('distance: $distance, ')
          ..write('workoutType: $workoutType, ')
          ..write('workoutTime: $workoutTime, ')
          ..write('trackCondition: $trackCondition, ')
          ..write('weatherData: $weatherData, ')
          ..write('media: $media, ')
          ..write('customColor: $customColor, ')
          ..write('isCalendar: $isCalendar, ')
          ..write('comments: $comments, ')
          ..write('isVisibleComments: $isVisibleComments, ')
          ..write('sessionId: $sessionId, ')
          ..write('actualDistanceFurlongs: $actualDistanceFurlongs, ')
          ..write('utcOffset: $utcOffset, ')
          ..write('laps: $laps, ')
          ..write('registerDate: $registerDate, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdByName: $createdByName, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutMarkTableTable extends WorkoutMarkTable
    with TableInfo<$WorkoutMarkTableTable, WorkoutMarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutMarkTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idWorkoutMeta = const VerificationMeta(
    'idWorkout',
  );
  @override
  late final GeneratedColumn<String> idWorkout = GeneratedColumn<String>(
    'idWorkout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'isFavorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isFavorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'isNew',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isNew" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'localUpdatedAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dirtyFieldsMeta = const VerificationMeta(
    'dirtyFields',
  );
  @override
  late final GeneratedColumn<String> dirtyFields = GeneratedColumn<String>(
    'dirtyFields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    idUser,
    idWorkout,
    isFavorite,
    isNew,
    localUpdatedAt,
    dirtyFields,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'userhorseworkout';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutMarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('idWorkout')) {
      context.handle(
        _idWorkoutMeta,
        idWorkout.isAcceptableOrUnknown(data['idWorkout']!, _idWorkoutMeta),
      );
    } else if (isInserting) {
      context.missing(_idWorkoutMeta);
    }
    if (data.containsKey('isFavorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['isFavorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('isNew')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['isNew']!, _isNewMeta),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['localUpdatedAt']!,
          _localUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('dirtyFields')) {
      context.handle(
        _dirtyFieldsMeta,
        dirtyFields.isAcceptableOrUnknown(
          data['dirtyFields']!,
          _dirtyFieldsMeta,
        ),
      );
    }
    if (data.containsKey('syncState')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idUser, idWorkout};
  @override
  WorkoutMarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutMarkRow(
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      idWorkout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idWorkout'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isFavorite'],
      )!,
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isNew'],
      )!,
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      dirtyFields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dirtyFields'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncState'],
      )!,
    );
  }

  @override
  $WorkoutMarkTableTable createAlias(String alias) {
    return $WorkoutMarkTableTable(attachedDatabase, alias);
  }
}

class WorkoutMarkRow extends DataClass implements Insertable<WorkoutMarkRow> {
  final String idUser;
  final String idWorkout;
  final bool isFavorite;
  final bool isNew;
  final DateTime? localUpdatedAt;
  final String dirtyFields;
  final String syncState;
  const WorkoutMarkRow({
    required this.idUser,
    required this.idWorkout,
    required this.isFavorite,
    required this.isNew,
    this.localUpdatedAt,
    required this.dirtyFields,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idUser'] = Variable<String>(idUser);
    map['idWorkout'] = Variable<String>(idWorkout);
    map['isFavorite'] = Variable<bool>(isFavorite);
    map['isNew'] = Variable<bool>(isNew);
    if (!nullToAbsent || localUpdatedAt != null) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt);
    }
    map['dirtyFields'] = Variable<String>(dirtyFields);
    map['syncState'] = Variable<String>(syncState);
    return map;
  }

  WorkoutMarkTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutMarkTableCompanion(
      idUser: Value(idUser),
      idWorkout: Value(idWorkout),
      isFavorite: Value(isFavorite),
      isNew: Value(isNew),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(localUpdatedAt),
      dirtyFields: Value(dirtyFields),
      syncState: Value(syncState),
    );
  }

  factory WorkoutMarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutMarkRow(
      idUser: serializer.fromJson<String>(json['idUser']),
      idWorkout: serializer.fromJson<String>(json['idWorkout']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      localUpdatedAt: serializer.fromJson<DateTime?>(json['localUpdatedAt']),
      dirtyFields: serializer.fromJson<String>(json['dirtyFields']),
      syncState: serializer.fromJson<String>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idUser': serializer.toJson<String>(idUser),
      'idWorkout': serializer.toJson<String>(idWorkout),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isNew': serializer.toJson<bool>(isNew),
      'localUpdatedAt': serializer.toJson<DateTime?>(localUpdatedAt),
      'dirtyFields': serializer.toJson<String>(dirtyFields),
      'syncState': serializer.toJson<String>(syncState),
    };
  }

  WorkoutMarkRow copyWith({
    String? idUser,
    String? idWorkout,
    bool? isFavorite,
    bool? isNew,
    Value<DateTime?> localUpdatedAt = const Value.absent(),
    String? dirtyFields,
    String? syncState,
  }) => WorkoutMarkRow(
    idUser: idUser ?? this.idUser,
    idWorkout: idWorkout ?? this.idWorkout,
    isFavorite: isFavorite ?? this.isFavorite,
    isNew: isNew ?? this.isNew,
    localUpdatedAt: localUpdatedAt.present
        ? localUpdatedAt.value
        : this.localUpdatedAt,
    dirtyFields: dirtyFields ?? this.dirtyFields,
    syncState: syncState ?? this.syncState,
  );
  WorkoutMarkRow copyWithCompanion(WorkoutMarkTableCompanion data) {
    return WorkoutMarkRow(
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      idWorkout: data.idWorkout.present ? data.idWorkout.value : this.idWorkout,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      dirtyFields: data.dirtyFields.present
          ? data.dirtyFields.value
          : this.dirtyFields,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutMarkRow(')
          ..write('idUser: $idUser, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isNew: $isNew, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idUser,
    idWorkout,
    isFavorite,
    isNew,
    localUpdatedAt,
    dirtyFields,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutMarkRow &&
          other.idUser == this.idUser &&
          other.idWorkout == this.idWorkout &&
          other.isFavorite == this.isFavorite &&
          other.isNew == this.isNew &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.dirtyFields == this.dirtyFields &&
          other.syncState == this.syncState);
}

class WorkoutMarkTableCompanion extends UpdateCompanion<WorkoutMarkRow> {
  final Value<String> idUser;
  final Value<String> idWorkout;
  final Value<bool> isFavorite;
  final Value<bool> isNew;
  final Value<DateTime?> localUpdatedAt;
  final Value<String> dirtyFields;
  final Value<String> syncState;
  final Value<int> rowid;
  const WorkoutMarkTableCompanion({
    this.idUser = const Value.absent(),
    this.idWorkout = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isNew = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutMarkTableCompanion.insert({
    required String idUser,
    required String idWorkout,
    this.isFavorite = const Value.absent(),
    this.isNew = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.dirtyFields = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idUser = Value(idUser),
       idWorkout = Value(idWorkout);
  static Insertable<WorkoutMarkRow> custom({
    Expression<String>? idUser,
    Expression<String>? idWorkout,
    Expression<bool>? isFavorite,
    Expression<bool>? isNew,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? dirtyFields,
    Expression<String>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idUser != null) 'idUser': idUser,
      if (idWorkout != null) 'idWorkout': idWorkout,
      if (isFavorite != null) 'isFavorite': isFavorite,
      if (isNew != null) 'isNew': isNew,
      if (localUpdatedAt != null) 'localUpdatedAt': localUpdatedAt,
      if (dirtyFields != null) 'dirtyFields': dirtyFields,
      if (syncState != null) 'syncState': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutMarkTableCompanion copyWith({
    Value<String>? idUser,
    Value<String>? idWorkout,
    Value<bool>? isFavorite,
    Value<bool>? isNew,
    Value<DateTime?>? localUpdatedAt,
    Value<String>? dirtyFields,
    Value<String>? syncState,
    Value<int>? rowid,
  }) {
    return WorkoutMarkTableCompanion(
      idUser: idUser ?? this.idUser,
      idWorkout: idWorkout ?? this.idWorkout,
      isFavorite: isFavorite ?? this.isFavorite,
      isNew: isNew ?? this.isNew,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      dirtyFields: dirtyFields ?? this.dirtyFields,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (idWorkout.present) {
      map['idWorkout'] = Variable<String>(idWorkout.value);
    }
    if (isFavorite.present) {
      map['isFavorite'] = Variable<bool>(isFavorite.value);
    }
    if (isNew.present) {
      map['isNew'] = Variable<bool>(isNew.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutMarkTableCompanion(')
          ..write('idUser: $idUser, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isNew: $isNew, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('dirtyFields: $dirtyFields, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutCommentTableTable extends WorkoutCommentTable
    with TableInfo<$WorkoutCommentTableTable, WorkoutCommentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutCommentTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idWorkoutMeta = const VerificationMeta(
    'idWorkout',
  );
  @override
  late final GeneratedColumn<String> idWorkout = GeneratedColumn<String>(
    'idWorkout',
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
  static const VerificationMeta _commentsMeta = const VerificationMeta(
    'comments',
  );
  @override
  late final GeneratedColumn<String> comments = GeneratedColumn<String>(
    'comments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isVisibleCommentsMeta = const VerificationMeta(
    'isVisibleComments',
  );
  @override
  late final GeneratedColumn<bool> isVisibleComments = GeneratedColumn<bool>(
    'isVisibleComments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isVisibleComments" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'firstName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'lastName',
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
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updatedAt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localUpdatedAtMeta = const VerificationMeta(
    'localUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> localUpdatedAt =
      GeneratedColumn<DateTime>(
        'localUpdatedAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'syncState',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _quarantineCodeMeta = const VerificationMeta(
    'quarantineCode',
  );
  @override
  late final GeneratedColumn<String> quarantineCode = GeneratedColumn<String>(
    'quarantineCode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idWorkout,
    idUser,
    comments,
    isVisibleComments,
    firstName,
    lastName,
    updatedAt,
    localUpdatedAt,
    syncState,
    quarantineCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workoutcomment';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutCommentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idWorkout')) {
      context.handle(
        _idWorkoutMeta,
        idWorkout.isAcceptableOrUnknown(data['idWorkout']!, _idWorkoutMeta),
      );
    } else if (isInserting) {
      context.missing(_idWorkoutMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('comments')) {
      context.handle(
        _commentsMeta,
        comments.isAcceptableOrUnknown(data['comments']!, _commentsMeta),
      );
    }
    if (data.containsKey('isVisibleComments')) {
      context.handle(
        _isVisibleCommentsMeta,
        isVisibleComments.isAcceptableOrUnknown(
          data['isVisibleComments']!,
          _isVisibleCommentsMeta,
        ),
      );
    }
    if (data.containsKey('firstName')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['firstName']!, _firstNameMeta),
      );
    }
    if (data.containsKey('lastName')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['lastName']!, _lastNameMeta),
      );
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('localUpdatedAt')) {
      context.handle(
        _localUpdatedAtMeta,
        localUpdatedAt.isAcceptableOrUnknown(
          data['localUpdatedAt']!,
          _localUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('syncState')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['syncState']!, _syncStateMeta),
      );
    }
    if (data.containsKey('quarantineCode')) {
      context.handle(
        _quarantineCodeMeta,
        quarantineCode.isAcceptableOrUnknown(
          data['quarantineCode']!,
          _quarantineCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {idWorkout, idUser},
  ];
  @override
  WorkoutCommentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutCommentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      idWorkout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idWorkout'],
      )!,
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      comments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comments'],
      )!,
      isVisibleComments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isVisibleComments'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firstName'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastName'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updatedAt'],
      ),
      localUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}localUpdatedAt'],
      ),
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}syncState'],
      )!,
      quarantineCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quarantineCode'],
      ),
    );
  }

  @override
  $WorkoutCommentTableTable createAlias(String alias) {
    return $WorkoutCommentTableTable(attachedDatabase, alias);
  }
}

class WorkoutCommentRow extends DataClass
    implements Insertable<WorkoutCommentRow> {
  final String id;
  final String idWorkout;
  final String idUser;
  final String comments;
  final bool isVisibleComments;
  final String firstName;
  final String lastName;
  final String? updatedAt;
  final DateTime? localUpdatedAt;
  final String syncState;
  final String? quarantineCode;
  const WorkoutCommentRow({
    required this.id,
    required this.idWorkout,
    required this.idUser,
    required this.comments,
    required this.isVisibleComments,
    required this.firstName,
    required this.lastName,
    this.updatedAt,
    this.localUpdatedAt,
    required this.syncState,
    this.quarantineCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idWorkout'] = Variable<String>(idWorkout);
    map['idUser'] = Variable<String>(idUser);
    map['comments'] = Variable<String>(comments);
    map['isVisibleComments'] = Variable<bool>(isVisibleComments);
    map['firstName'] = Variable<String>(firstName);
    map['lastName'] = Variable<String>(lastName);
    if (!nullToAbsent || updatedAt != null) {
      map['updatedAt'] = Variable<String>(updatedAt);
    }
    if (!nullToAbsent || localUpdatedAt != null) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt);
    }
    map['syncState'] = Variable<String>(syncState);
    if (!nullToAbsent || quarantineCode != null) {
      map['quarantineCode'] = Variable<String>(quarantineCode);
    }
    return map;
  }

  WorkoutCommentTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutCommentTableCompanion(
      id: Value(id),
      idWorkout: Value(idWorkout),
      idUser: Value(idUser),
      comments: Value(comments),
      isVisibleComments: Value(isVisibleComments),
      firstName: Value(firstName),
      lastName: Value(lastName),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      localUpdatedAt: localUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(localUpdatedAt),
      syncState: Value(syncState),
      quarantineCode: quarantineCode == null && nullToAbsent
          ? const Value.absent()
          : Value(quarantineCode),
    );
  }

  factory WorkoutCommentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutCommentRow(
      id: serializer.fromJson<String>(json['id']),
      idWorkout: serializer.fromJson<String>(json['idWorkout']),
      idUser: serializer.fromJson<String>(json['idUser']),
      comments: serializer.fromJson<String>(json['comments']),
      isVisibleComments: serializer.fromJson<bool>(json['isVisibleComments']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
      localUpdatedAt: serializer.fromJson<DateTime?>(json['localUpdatedAt']),
      syncState: serializer.fromJson<String>(json['syncState']),
      quarantineCode: serializer.fromJson<String?>(json['quarantineCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idWorkout': serializer.toJson<String>(idWorkout),
      'idUser': serializer.toJson<String>(idUser),
      'comments': serializer.toJson<String>(comments),
      'isVisibleComments': serializer.toJson<bool>(isVisibleComments),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'updatedAt': serializer.toJson<String?>(updatedAt),
      'localUpdatedAt': serializer.toJson<DateTime?>(localUpdatedAt),
      'syncState': serializer.toJson<String>(syncState),
      'quarantineCode': serializer.toJson<String?>(quarantineCode),
    };
  }

  WorkoutCommentRow copyWith({
    String? id,
    String? idWorkout,
    String? idUser,
    String? comments,
    bool? isVisibleComments,
    String? firstName,
    String? lastName,
    Value<String?> updatedAt = const Value.absent(),
    Value<DateTime?> localUpdatedAt = const Value.absent(),
    String? syncState,
    Value<String?> quarantineCode = const Value.absent(),
  }) => WorkoutCommentRow(
    id: id ?? this.id,
    idWorkout: idWorkout ?? this.idWorkout,
    idUser: idUser ?? this.idUser,
    comments: comments ?? this.comments,
    isVisibleComments: isVisibleComments ?? this.isVisibleComments,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    localUpdatedAt: localUpdatedAt.present
        ? localUpdatedAt.value
        : this.localUpdatedAt,
    syncState: syncState ?? this.syncState,
    quarantineCode: quarantineCode.present
        ? quarantineCode.value
        : this.quarantineCode,
  );
  WorkoutCommentRow copyWithCompanion(WorkoutCommentTableCompanion data) {
    return WorkoutCommentRow(
      id: data.id.present ? data.id.value : this.id,
      idWorkout: data.idWorkout.present ? data.idWorkout.value : this.idWorkout,
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      comments: data.comments.present ? data.comments.value : this.comments,
      isVisibleComments: data.isVisibleComments.present
          ? data.isVisibleComments.value
          : this.isVisibleComments,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localUpdatedAt: data.localUpdatedAt.present
          ? data.localUpdatedAt.value
          : this.localUpdatedAt,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      quarantineCode: data.quarantineCode.present
          ? data.quarantineCode.value
          : this.quarantineCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutCommentRow(')
          ..write('id: $id, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('idUser: $idUser, ')
          ..write('comments: $comments, ')
          ..write('isVisibleComments: $isVisibleComments, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idWorkout,
    idUser,
    comments,
    isVisibleComments,
    firstName,
    lastName,
    updatedAt,
    localUpdatedAt,
    syncState,
    quarantineCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutCommentRow &&
          other.id == this.id &&
          other.idWorkout == this.idWorkout &&
          other.idUser == this.idUser &&
          other.comments == this.comments &&
          other.isVisibleComments == this.isVisibleComments &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.updatedAt == this.updatedAt &&
          other.localUpdatedAt == this.localUpdatedAt &&
          other.syncState == this.syncState &&
          other.quarantineCode == this.quarantineCode);
}

class WorkoutCommentTableCompanion extends UpdateCompanion<WorkoutCommentRow> {
  final Value<String> id;
  final Value<String> idWorkout;
  final Value<String> idUser;
  final Value<String> comments;
  final Value<bool> isVisibleComments;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String?> updatedAt;
  final Value<DateTime?> localUpdatedAt;
  final Value<String> syncState;
  final Value<String?> quarantineCode;
  final Value<int> rowid;
  const WorkoutCommentTableCompanion({
    this.id = const Value.absent(),
    this.idWorkout = const Value.absent(),
    this.idUser = const Value.absent(),
    this.comments = const Value.absent(),
    this.isVisibleComments = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutCommentTableCompanion.insert({
    required String id,
    required String idWorkout,
    required String idUser,
    this.comments = const Value.absent(),
    this.isVisibleComments = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localUpdatedAt = const Value.absent(),
    this.syncState = const Value.absent(),
    this.quarantineCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idWorkout = Value(idWorkout),
       idUser = Value(idUser);
  static Insertable<WorkoutCommentRow> custom({
    Expression<String>? id,
    Expression<String>? idWorkout,
    Expression<String>? idUser,
    Expression<String>? comments,
    Expression<bool>? isVisibleComments,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? updatedAt,
    Expression<DateTime>? localUpdatedAt,
    Expression<String>? syncState,
    Expression<String>? quarantineCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idWorkout != null) 'idWorkout': idWorkout,
      if (idUser != null) 'idUser': idUser,
      if (comments != null) 'comments': comments,
      if (isVisibleComments != null) 'isVisibleComments': isVisibleComments,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (localUpdatedAt != null) 'localUpdatedAt': localUpdatedAt,
      if (syncState != null) 'syncState': syncState,
      if (quarantineCode != null) 'quarantineCode': quarantineCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutCommentTableCompanion copyWith({
    Value<String>? id,
    Value<String>? idWorkout,
    Value<String>? idUser,
    Value<String>? comments,
    Value<bool>? isVisibleComments,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<String?>? updatedAt,
    Value<DateTime?>? localUpdatedAt,
    Value<String>? syncState,
    Value<String?>? quarantineCode,
    Value<int>? rowid,
  }) {
    return WorkoutCommentTableCompanion(
      id: id ?? this.id,
      idWorkout: idWorkout ?? this.idWorkout,
      idUser: idUser ?? this.idUser,
      comments: comments ?? this.comments,
      isVisibleComments: isVisibleComments ?? this.isVisibleComments,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      updatedAt: updatedAt ?? this.updatedAt,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      syncState: syncState ?? this.syncState,
      quarantineCode: quarantineCode ?? this.quarantineCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idWorkout.present) {
      map['idWorkout'] = Variable<String>(idWorkout.value);
    }
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (comments.present) {
      map['comments'] = Variable<String>(comments.value);
    }
    if (isVisibleComments.present) {
      map['isVisibleComments'] = Variable<bool>(isVisibleComments.value);
    }
    if (firstName.present) {
      map['firstName'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['lastName'] = Variable<String>(lastName.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<String>(updatedAt.value);
    }
    if (localUpdatedAt.present) {
      map['localUpdatedAt'] = Variable<DateTime>(localUpdatedAt.value);
    }
    if (syncState.present) {
      map['syncState'] = Variable<String>(syncState.value);
    }
    if (quarantineCode.present) {
      map['quarantineCode'] = Variable<String>(quarantineCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutCommentTableCompanion(')
          ..write('id: $id, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('idUser: $idUser, ')
          ..write('comments: $comments, ')
          ..write('isVisibleComments: $isVisibleComments, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localUpdatedAt: $localUpdatedAt, ')
          ..write('syncState: $syncState, ')
          ..write('quarantineCode: $quarantineCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileUploadTableTable extends FileUploadTable
    with TableInfo<$FileUploadTableTable, FileUploadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileUploadTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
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
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'contentType',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _audienceMeta = const VerificationMeta(
    'audience',
  );
  @override
  late final GeneratedColumn<String> audience = GeneratedColumn<String>(
    'audience',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _momentMeta = const VerificationMeta('moment');
  @override
  late final GeneratedColumn<String> moment = GeneratedColumn<String>(
    'moment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ticketMeta = const VerificationMeta('ticket');
  @override
  late final GeneratedColumn<String> ticket = GeneratedColumn<String>(
    'ticket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowCellularMeta = const VerificationMeta(
    'allowCellular',
  );
  @override
  late final GeneratedColumn<bool> allowCellular = GeneratedColumn<bool>(
    'allowCellular',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allowCellular" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'nextAttemptAt',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastCodeMeta = const VerificationMeta(
    'lastCode',
  );
  @override
  late final GeneratedColumn<String> lastCode = GeneratedColumn<String>(
    'lastCode',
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
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idUser,
    purpose,
    target,
    op,
    path,
    contentType,
    size,
    audience,
    moment,
    ref,
    ticket,
    allowCellular,
    attempts,
    nextAttemptAt,
    lastCode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_upload';
  @override
  VerificationContext validateIntegrity(
    Insertable<FileUploadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('contentType')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['contentType']!,
          _contentTypeMeta,
        ),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('audience')) {
      context.handle(
        _audienceMeta,
        audience.isAcceptableOrUnknown(data['audience']!, _audienceMeta),
      );
    }
    if (data.containsKey('moment')) {
      context.handle(
        _momentMeta,
        moment.isAcceptableOrUnknown(data['moment']!, _momentMeta),
      );
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('ticket')) {
      context.handle(
        _ticketMeta,
        ticket.isAcceptableOrUnknown(data['ticket']!, _ticketMeta),
      );
    }
    if (data.containsKey('allowCellular')) {
      context.handle(
        _allowCellularMeta,
        allowCellular.isAcceptableOrUnknown(
          data['allowCellular']!,
          _allowCellularMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('nextAttemptAt')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['nextAttemptAt']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('lastCode')) {
      context.handle(
        _lastCodeMeta,
        lastCode.isAcceptableOrUnknown(data['lastCode']!, _lastCodeMeta),
      );
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FileUploadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileUploadRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      ),
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contentType'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      audience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audience'],
      ),
      moment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moment'],
      ),
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      ),
      ticket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticket'],
      ),
      allowCellular: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allowCellular'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}nextAttemptAt'],
      ),
      lastCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lastCode'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}createdAt'],
      )!,
    );
  }

  @override
  $FileUploadTableTable createAlias(String alias) {
    return $FileUploadTableTable(attachedDatabase, alias);
  }
}

class FileUploadRow extends DataClass implements Insertable<FileUploadRow> {
  final String id;
  final String idUser;
  final String purpose;
  final String target;
  final String op;
  final String? path;
  final String? contentType;
  final int size;
  final String? audience;
  final String? moment;
  final String? ref;
  final String? ticket;
  final bool allowCellular;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastCode;
  final DateTime createdAt;
  const FileUploadRow({
    required this.id,
    required this.idUser,
    required this.purpose,
    required this.target,
    required this.op,
    this.path,
    this.contentType,
    required this.size,
    this.audience,
    this.moment,
    this.ref,
    this.ticket,
    required this.allowCellular,
    required this.attempts,
    this.nextAttemptAt,
    this.lastCode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['idUser'] = Variable<String>(idUser);
    map['purpose'] = Variable<String>(purpose);
    map['target'] = Variable<String>(target);
    map['op'] = Variable<String>(op);
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    if (!nullToAbsent || contentType != null) {
      map['contentType'] = Variable<String>(contentType);
    }
    map['size'] = Variable<int>(size);
    if (!nullToAbsent || audience != null) {
      map['audience'] = Variable<String>(audience);
    }
    if (!nullToAbsent || moment != null) {
      map['moment'] = Variable<String>(moment);
    }
    if (!nullToAbsent || ref != null) {
      map['ref'] = Variable<String>(ref);
    }
    if (!nullToAbsent || ticket != null) {
      map['ticket'] = Variable<String>(ticket);
    }
    map['allowCellular'] = Variable<bool>(allowCellular);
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

  FileUploadTableCompanion toCompanion(bool nullToAbsent) {
    return FileUploadTableCompanion(
      id: Value(id),
      idUser: Value(idUser),
      purpose: Value(purpose),
      target: Value(target),
      op: Value(op),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      contentType: contentType == null && nullToAbsent
          ? const Value.absent()
          : Value(contentType),
      size: Value(size),
      audience: audience == null && nullToAbsent
          ? const Value.absent()
          : Value(audience),
      moment: moment == null && nullToAbsent
          ? const Value.absent()
          : Value(moment),
      ref: ref == null && nullToAbsent ? const Value.absent() : Value(ref),
      ticket: ticket == null && nullToAbsent
          ? const Value.absent()
          : Value(ticket),
      allowCellular: Value(allowCellular),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastCode: lastCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCode),
      createdAt: Value(createdAt),
    );
  }

  factory FileUploadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileUploadRow(
      id: serializer.fromJson<String>(json['id']),
      idUser: serializer.fromJson<String>(json['idUser']),
      purpose: serializer.fromJson<String>(json['purpose']),
      target: serializer.fromJson<String>(json['target']),
      op: serializer.fromJson<String>(json['op']),
      path: serializer.fromJson<String?>(json['path']),
      contentType: serializer.fromJson<String?>(json['contentType']),
      size: serializer.fromJson<int>(json['size']),
      audience: serializer.fromJson<String?>(json['audience']),
      moment: serializer.fromJson<String?>(json['moment']),
      ref: serializer.fromJson<String?>(json['ref']),
      ticket: serializer.fromJson<String?>(json['ticket']),
      allowCellular: serializer.fromJson<bool>(json['allowCellular']),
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
      'id': serializer.toJson<String>(id),
      'idUser': serializer.toJson<String>(idUser),
      'purpose': serializer.toJson<String>(purpose),
      'target': serializer.toJson<String>(target),
      'op': serializer.toJson<String>(op),
      'path': serializer.toJson<String?>(path),
      'contentType': serializer.toJson<String?>(contentType),
      'size': serializer.toJson<int>(size),
      'audience': serializer.toJson<String?>(audience),
      'moment': serializer.toJson<String?>(moment),
      'ref': serializer.toJson<String?>(ref),
      'ticket': serializer.toJson<String?>(ticket),
      'allowCellular': serializer.toJson<bool>(allowCellular),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastCode': serializer.toJson<String?>(lastCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FileUploadRow copyWith({
    String? id,
    String? idUser,
    String? purpose,
    String? target,
    String? op,
    Value<String?> path = const Value.absent(),
    Value<String?> contentType = const Value.absent(),
    int? size,
    Value<String?> audience = const Value.absent(),
    Value<String?> moment = const Value.absent(),
    Value<String?> ref = const Value.absent(),
    Value<String?> ticket = const Value.absent(),
    bool? allowCellular,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastCode = const Value.absent(),
    DateTime? createdAt,
  }) => FileUploadRow(
    id: id ?? this.id,
    idUser: idUser ?? this.idUser,
    purpose: purpose ?? this.purpose,
    target: target ?? this.target,
    op: op ?? this.op,
    path: path.present ? path.value : this.path,
    contentType: contentType.present ? contentType.value : this.contentType,
    size: size ?? this.size,
    audience: audience.present ? audience.value : this.audience,
    moment: moment.present ? moment.value : this.moment,
    ref: ref.present ? ref.value : this.ref,
    ticket: ticket.present ? ticket.value : this.ticket,
    allowCellular: allowCellular ?? this.allowCellular,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastCode: lastCode.present ? lastCode.value : this.lastCode,
    createdAt: createdAt ?? this.createdAt,
  );
  FileUploadRow copyWithCompanion(FileUploadTableCompanion data) {
    return FileUploadRow(
      id: data.id.present ? data.id.value : this.id,
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      target: data.target.present ? data.target.value : this.target,
      op: data.op.present ? data.op.value : this.op,
      path: data.path.present ? data.path.value : this.path,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      size: data.size.present ? data.size.value : this.size,
      audience: data.audience.present ? data.audience.value : this.audience,
      moment: data.moment.present ? data.moment.value : this.moment,
      ref: data.ref.present ? data.ref.value : this.ref,
      ticket: data.ticket.present ? data.ticket.value : this.ticket,
      allowCellular: data.allowCellular.present
          ? data.allowCellular.value
          : this.allowCellular,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastCode: data.lastCode.present ? data.lastCode.value : this.lastCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileUploadRow(')
          ..write('id: $id, ')
          ..write('idUser: $idUser, ')
          ..write('purpose: $purpose, ')
          ..write('target: $target, ')
          ..write('op: $op, ')
          ..write('path: $path, ')
          ..write('contentType: $contentType, ')
          ..write('size: $size, ')
          ..write('audience: $audience, ')
          ..write('moment: $moment, ')
          ..write('ref: $ref, ')
          ..write('ticket: $ticket, ')
          ..write('allowCellular: $allowCellular, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idUser,
    purpose,
    target,
    op,
    path,
    contentType,
    size,
    audience,
    moment,
    ref,
    ticket,
    allowCellular,
    attempts,
    nextAttemptAt,
    lastCode,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileUploadRow &&
          other.id == this.id &&
          other.idUser == this.idUser &&
          other.purpose == this.purpose &&
          other.target == this.target &&
          other.op == this.op &&
          other.path == this.path &&
          other.contentType == this.contentType &&
          other.size == this.size &&
          other.audience == this.audience &&
          other.moment == this.moment &&
          other.ref == this.ref &&
          other.ticket == this.ticket &&
          other.allowCellular == this.allowCellular &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastCode == this.lastCode &&
          other.createdAt == this.createdAt);
}

class FileUploadTableCompanion extends UpdateCompanion<FileUploadRow> {
  final Value<String> id;
  final Value<String> idUser;
  final Value<String> purpose;
  final Value<String> target;
  final Value<String> op;
  final Value<String?> path;
  final Value<String?> contentType;
  final Value<int> size;
  final Value<String?> audience;
  final Value<String?> moment;
  final Value<String?> ref;
  final Value<String?> ticket;
  final Value<bool> allowCellular;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastCode;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FileUploadTableCompanion({
    this.id = const Value.absent(),
    this.idUser = const Value.absent(),
    this.purpose = const Value.absent(),
    this.target = const Value.absent(),
    this.op = const Value.absent(),
    this.path = const Value.absent(),
    this.contentType = const Value.absent(),
    this.size = const Value.absent(),
    this.audience = const Value.absent(),
    this.moment = const Value.absent(),
    this.ref = const Value.absent(),
    this.ticket = const Value.absent(),
    this.allowCellular = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileUploadTableCompanion.insert({
    required String id,
    required String idUser,
    required String purpose,
    required String target,
    required String op,
    this.path = const Value.absent(),
    this.contentType = const Value.absent(),
    this.size = const Value.absent(),
    this.audience = const Value.absent(),
    this.moment = const Value.absent(),
    this.ref = const Value.absent(),
    this.ticket = const Value.absent(),
    this.allowCellular = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastCode = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       idUser = Value(idUser),
       purpose = Value(purpose),
       target = Value(target),
       op = Value(op),
       createdAt = Value(createdAt);
  static Insertable<FileUploadRow> custom({
    Expression<String>? id,
    Expression<String>? idUser,
    Expression<String>? purpose,
    Expression<String>? target,
    Expression<String>? op,
    Expression<String>? path,
    Expression<String>? contentType,
    Expression<int>? size,
    Expression<String>? audience,
    Expression<String>? moment,
    Expression<String>? ref,
    Expression<String>? ticket,
    Expression<bool>? allowCellular,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? lastCode,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idUser != null) 'idUser': idUser,
      if (purpose != null) 'purpose': purpose,
      if (target != null) 'target': target,
      if (op != null) 'op': op,
      if (path != null) 'path': path,
      if (contentType != null) 'contentType': contentType,
      if (size != null) 'size': size,
      if (audience != null) 'audience': audience,
      if (moment != null) 'moment': moment,
      if (ref != null) 'ref': ref,
      if (ticket != null) 'ticket': ticket,
      if (allowCellular != null) 'allowCellular': allowCellular,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'nextAttemptAt': nextAttemptAt,
      if (lastCode != null) 'lastCode': lastCode,
      if (createdAt != null) 'createdAt': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileUploadTableCompanion copyWith({
    Value<String>? id,
    Value<String>? idUser,
    Value<String>? purpose,
    Value<String>? target,
    Value<String>? op,
    Value<String?>? path,
    Value<String?>? contentType,
    Value<int>? size,
    Value<String?>? audience,
    Value<String?>? moment,
    Value<String?>? ref,
    Value<String?>? ticket,
    Value<bool>? allowCellular,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastCode,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FileUploadTableCompanion(
      id: id ?? this.id,
      idUser: idUser ?? this.idUser,
      purpose: purpose ?? this.purpose,
      target: target ?? this.target,
      op: op ?? this.op,
      path: path ?? this.path,
      contentType: contentType ?? this.contentType,
      size: size ?? this.size,
      audience: audience ?? this.audience,
      moment: moment ?? this.moment,
      ref: ref ?? this.ref,
      ticket: ticket ?? this.ticket,
      allowCellular: allowCellular ?? this.allowCellular,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastCode: lastCode ?? this.lastCode,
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
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (contentType.present) {
      map['contentType'] = Variable<String>(contentType.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (audience.present) {
      map['audience'] = Variable<String>(audience.value);
    }
    if (moment.present) {
      map['moment'] = Variable<String>(moment.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (ticket.present) {
      map['ticket'] = Variable<String>(ticket.value);
    }
    if (allowCellular.present) {
      map['allowCellular'] = Variable<bool>(allowCellular.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FileUploadTableCompanion(')
          ..write('id: $id, ')
          ..write('idUser: $idUser, ')
          ..write('purpose: $purpose, ')
          ..write('target: $target, ')
          ..write('op: $op, ')
          ..write('path: $path, ')
          ..write('contentType: $contentType, ')
          ..write('size: $size, ')
          ..write('audience: $audience, ')
          ..write('moment: $moment, ')
          ..write('ref: $ref, ')
          ..write('ticket: $ticket, ')
          ..write('allowCellular: $allowCellular, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastCode: $lastCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LegacyImportTableTable extends LegacyImportTable
    with TableInfo<$LegacyImportTableTable, LegacyImportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegacyImportTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'importedAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutsMeta = const VerificationMeta(
    'workouts',
  );
  @override
  late final GeneratedColumn<int> workouts = GeneratedColumn<int>(
    'workouts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploadedAt',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idUser,
    importedAt,
    workouts,
    uploadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'legacy_import';
  @override
  VerificationContext validateIntegrity(
    Insertable<LegacyImportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('importedAt')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['importedAt']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('workouts')) {
      context.handle(
        _workoutsMeta,
        workouts.isAcceptableOrUnknown(data['workouts']!, _workoutsMeta),
      );
    }
    if (data.containsKey('uploadedAt')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploadedAt']!, _uploadedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idUser};
  @override
  LegacyImportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegacyImportRow(
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}importedAt'],
      )!,
      workouts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workouts'],
      )!,
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploadedAt'],
      ),
    );
  }

  @override
  $LegacyImportTableTable createAlias(String alias) {
    return $LegacyImportTableTable(attachedDatabase, alias);
  }
}

class LegacyImportRow extends DataClass implements Insertable<LegacyImportRow> {
  final String idUser;
  final DateTime importedAt;
  final int workouts;
  final DateTime? uploadedAt;
  const LegacyImportRow({
    required this.idUser,
    required this.importedAt,
    required this.workouts,
    this.uploadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idUser'] = Variable<String>(idUser);
    map['importedAt'] = Variable<DateTime>(importedAt);
    map['workouts'] = Variable<int>(workouts);
    if (!nullToAbsent || uploadedAt != null) {
      map['uploadedAt'] = Variable<DateTime>(uploadedAt);
    }
    return map;
  }

  LegacyImportTableCompanion toCompanion(bool nullToAbsent) {
    return LegacyImportTableCompanion(
      idUser: Value(idUser),
      importedAt: Value(importedAt),
      workouts: Value(workouts),
      uploadedAt: uploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedAt),
    );
  }

  factory LegacyImportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegacyImportRow(
      idUser: serializer.fromJson<String>(json['idUser']),
      importedAt: serializer.fromJson<DateTime>(json['importedAt']),
      workouts: serializer.fromJson<int>(json['workouts']),
      uploadedAt: serializer.fromJson<DateTime?>(json['uploadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idUser': serializer.toJson<String>(idUser),
      'importedAt': serializer.toJson<DateTime>(importedAt),
      'workouts': serializer.toJson<int>(workouts),
      'uploadedAt': serializer.toJson<DateTime?>(uploadedAt),
    };
  }

  LegacyImportRow copyWith({
    String? idUser,
    DateTime? importedAt,
    int? workouts,
    Value<DateTime?> uploadedAt = const Value.absent(),
  }) => LegacyImportRow(
    idUser: idUser ?? this.idUser,
    importedAt: importedAt ?? this.importedAt,
    workouts: workouts ?? this.workouts,
    uploadedAt: uploadedAt.present ? uploadedAt.value : this.uploadedAt,
  );
  LegacyImportRow copyWithCompanion(LegacyImportTableCompanion data) {
    return LegacyImportRow(
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      workouts: data.workouts.present ? data.workouts.value : this.workouts,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegacyImportRow(')
          ..write('idUser: $idUser, ')
          ..write('importedAt: $importedAt, ')
          ..write('workouts: $workouts, ')
          ..write('uploadedAt: $uploadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(idUser, importedAt, workouts, uploadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LegacyImportRow &&
          other.idUser == this.idUser &&
          other.importedAt == this.importedAt &&
          other.workouts == this.workouts &&
          other.uploadedAt == this.uploadedAt);
}

class LegacyImportTableCompanion extends UpdateCompanion<LegacyImportRow> {
  final Value<String> idUser;
  final Value<DateTime> importedAt;
  final Value<int> workouts;
  final Value<DateTime?> uploadedAt;
  final Value<int> rowid;
  const LegacyImportTableCompanion({
    this.idUser = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.workouts = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LegacyImportTableCompanion.insert({
    required String idUser,
    required DateTime importedAt,
    this.workouts = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idUser = Value(idUser),
       importedAt = Value(importedAt);
  static Insertable<LegacyImportRow> custom({
    Expression<String>? idUser,
    Expression<DateTime>? importedAt,
    Expression<int>? workouts,
    Expression<DateTime>? uploadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idUser != null) 'idUser': idUser,
      if (importedAt != null) 'importedAt': importedAt,
      if (workouts != null) 'workouts': workouts,
      if (uploadedAt != null) 'uploadedAt': uploadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LegacyImportTableCompanion copyWith({
    Value<String>? idUser,
    Value<DateTime>? importedAt,
    Value<int>? workouts,
    Value<DateTime?>? uploadedAt,
    Value<int>? rowid,
  }) {
    return LegacyImportTableCompanion(
      idUser: idUser ?? this.idUser,
      importedAt: importedAt ?? this.importedAt,
      workouts: workouts ?? this.workouts,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (importedAt.present) {
      map['importedAt'] = Variable<DateTime>(importedAt.value);
    }
    if (workouts.present) {
      map['workouts'] = Variable<int>(workouts.value);
    }
    if (uploadedAt.present) {
      map['uploadedAt'] = Variable<DateTime>(uploadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegacyImportTableCompanion(')
          ..write('idUser: $idUser, ')
          ..write('importedAt: $importedAt, ')
          ..write('workouts: $workouts, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutReceivedTableTable extends WorkoutReceivedTable
    with TableInfo<$WorkoutReceivedTableTable, WorkoutReceivedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutReceivedTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idUserMeta = const VerificationMeta('idUser');
  @override
  late final GeneratedColumn<String> idUser = GeneratedColumn<String>(
    'idUser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idWorkoutMeta = const VerificationMeta(
    'idWorkout',
  );
  @override
  late final GeneratedColumn<String> idWorkout = GeneratedColumn<String>(
    'idWorkout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewMeta = const VerificationMeta('view');
  @override
  late final GeneratedColumn<String> view = GeneratedColumn<String>(
    'view',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horseNameMeta = const VerificationMeta(
    'horseName',
  );
  @override
  late final GeneratedColumn<String> horseName = GeneratedColumn<String>(
    'horseName',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sharedByMeta = const VerificationMeta(
    'sharedBy',
  );
  @override
  late final GeneratedColumn<String> sharedBy = GeneratedColumn<String>(
    'sharedBy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _optionsMeta = const VerificationMeta(
    'options',
  );
  @override
  late final GeneratedColumn<String> options = GeneratedColumn<String>(
    'options',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'isFavorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("isFavorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favoritePendingMeta = const VerificationMeta(
    'favoritePending',
  );
  @override
  late final GeneratedColumn<bool> favoritePending = GeneratedColumn<bool>(
    'favoritePending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favoritePending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _removingMeta = const VerificationMeta(
    'removing',
  );
  @override
  late final GeneratedColumn<bool> removing = GeneratedColumn<bool>(
    'removing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("removing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'receivedAt',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idUser,
    idWorkout,
    view,
    horseName,
    sharedBy,
    options,
    isFavorite,
    favoritePending,
    removing,
    receivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_received';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutReceivedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idUser')) {
      context.handle(
        _idUserMeta,
        idUser.isAcceptableOrUnknown(data['idUser']!, _idUserMeta),
      );
    } else if (isInserting) {
      context.missing(_idUserMeta);
    }
    if (data.containsKey('idWorkout')) {
      context.handle(
        _idWorkoutMeta,
        idWorkout.isAcceptableOrUnknown(data['idWorkout']!, _idWorkoutMeta),
      );
    } else if (isInserting) {
      context.missing(_idWorkoutMeta);
    }
    if (data.containsKey('view')) {
      context.handle(
        _viewMeta,
        view.isAcceptableOrUnknown(data['view']!, _viewMeta),
      );
    } else if (isInserting) {
      context.missing(_viewMeta);
    }
    if (data.containsKey('horseName')) {
      context.handle(
        _horseNameMeta,
        horseName.isAcceptableOrUnknown(data['horseName']!, _horseNameMeta),
      );
    }
    if (data.containsKey('sharedBy')) {
      context.handle(
        _sharedByMeta,
        sharedBy.isAcceptableOrUnknown(data['sharedBy']!, _sharedByMeta),
      );
    }
    if (data.containsKey('options')) {
      context.handle(
        _optionsMeta,
        options.isAcceptableOrUnknown(data['options']!, _optionsMeta),
      );
    }
    if (data.containsKey('isFavorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['isFavorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('favoritePending')) {
      context.handle(
        _favoritePendingMeta,
        favoritePending.isAcceptableOrUnknown(
          data['favoritePending']!,
          _favoritePendingMeta,
        ),
      );
    }
    if (data.containsKey('removing')) {
      context.handle(
        _removingMeta,
        removing.isAcceptableOrUnknown(data['removing']!, _removingMeta),
      );
    }
    if (data.containsKey('receivedAt')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['receivedAt']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idUser, idWorkout};
  @override
  WorkoutReceivedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutReceivedRow(
      idUser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idUser'],
      )!,
      idWorkout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idWorkout'],
      )!,
      view: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}view'],
      )!,
      horseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horseName'],
      )!,
      sharedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sharedBy'],
      )!,
      options: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}isFavorite'],
      )!,
      favoritePending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favoritePending'],
      )!,
      removing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}removing'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}receivedAt'],
      )!,
    );
  }

  @override
  $WorkoutReceivedTableTable createAlias(String alias) {
    return $WorkoutReceivedTableTable(attachedDatabase, alias);
  }
}

class WorkoutReceivedRow extends DataClass
    implements Insertable<WorkoutReceivedRow> {
  final String idUser;
  final String idWorkout;
  final String view;
  final String horseName;
  final String sharedBy;
  final String options;
  final bool isFavorite;
  final bool favoritePending;
  final bool removing;
  final DateTime receivedAt;
  const WorkoutReceivedRow({
    required this.idUser,
    required this.idWorkout,
    required this.view,
    required this.horseName,
    required this.sharedBy,
    required this.options,
    required this.isFavorite,
    required this.favoritePending,
    required this.removing,
    required this.receivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idUser'] = Variable<String>(idUser);
    map['idWorkout'] = Variable<String>(idWorkout);
    map['view'] = Variable<String>(view);
    map['horseName'] = Variable<String>(horseName);
    map['sharedBy'] = Variable<String>(sharedBy);
    map['options'] = Variable<String>(options);
    map['isFavorite'] = Variable<bool>(isFavorite);
    map['favoritePending'] = Variable<bool>(favoritePending);
    map['removing'] = Variable<bool>(removing);
    map['receivedAt'] = Variable<DateTime>(receivedAt);
    return map;
  }

  WorkoutReceivedTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutReceivedTableCompanion(
      idUser: Value(idUser),
      idWorkout: Value(idWorkout),
      view: Value(view),
      horseName: Value(horseName),
      sharedBy: Value(sharedBy),
      options: Value(options),
      isFavorite: Value(isFavorite),
      favoritePending: Value(favoritePending),
      removing: Value(removing),
      receivedAt: Value(receivedAt),
    );
  }

  factory WorkoutReceivedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutReceivedRow(
      idUser: serializer.fromJson<String>(json['idUser']),
      idWorkout: serializer.fromJson<String>(json['idWorkout']),
      view: serializer.fromJson<String>(json['view']),
      horseName: serializer.fromJson<String>(json['horseName']),
      sharedBy: serializer.fromJson<String>(json['sharedBy']),
      options: serializer.fromJson<String>(json['options']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      favoritePending: serializer.fromJson<bool>(json['favoritePending']),
      removing: serializer.fromJson<bool>(json['removing']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idUser': serializer.toJson<String>(idUser),
      'idWorkout': serializer.toJson<String>(idWorkout),
      'view': serializer.toJson<String>(view),
      'horseName': serializer.toJson<String>(horseName),
      'sharedBy': serializer.toJson<String>(sharedBy),
      'options': serializer.toJson<String>(options),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'favoritePending': serializer.toJson<bool>(favoritePending),
      'removing': serializer.toJson<bool>(removing),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
    };
  }

  WorkoutReceivedRow copyWith({
    String? idUser,
    String? idWorkout,
    String? view,
    String? horseName,
    String? sharedBy,
    String? options,
    bool? isFavorite,
    bool? favoritePending,
    bool? removing,
    DateTime? receivedAt,
  }) => WorkoutReceivedRow(
    idUser: idUser ?? this.idUser,
    idWorkout: idWorkout ?? this.idWorkout,
    view: view ?? this.view,
    horseName: horseName ?? this.horseName,
    sharedBy: sharedBy ?? this.sharedBy,
    options: options ?? this.options,
    isFavorite: isFavorite ?? this.isFavorite,
    favoritePending: favoritePending ?? this.favoritePending,
    removing: removing ?? this.removing,
    receivedAt: receivedAt ?? this.receivedAt,
  );
  WorkoutReceivedRow copyWithCompanion(WorkoutReceivedTableCompanion data) {
    return WorkoutReceivedRow(
      idUser: data.idUser.present ? data.idUser.value : this.idUser,
      idWorkout: data.idWorkout.present ? data.idWorkout.value : this.idWorkout,
      view: data.view.present ? data.view.value : this.view,
      horseName: data.horseName.present ? data.horseName.value : this.horseName,
      sharedBy: data.sharedBy.present ? data.sharedBy.value : this.sharedBy,
      options: data.options.present ? data.options.value : this.options,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      favoritePending: data.favoritePending.present
          ? data.favoritePending.value
          : this.favoritePending,
      removing: data.removing.present ? data.removing.value : this.removing,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutReceivedRow(')
          ..write('idUser: $idUser, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('view: $view, ')
          ..write('horseName: $horseName, ')
          ..write('sharedBy: $sharedBy, ')
          ..write('options: $options, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('favoritePending: $favoritePending, ')
          ..write('removing: $removing, ')
          ..write('receivedAt: $receivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idUser,
    idWorkout,
    view,
    horseName,
    sharedBy,
    options,
    isFavorite,
    favoritePending,
    removing,
    receivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutReceivedRow &&
          other.idUser == this.idUser &&
          other.idWorkout == this.idWorkout &&
          other.view == this.view &&
          other.horseName == this.horseName &&
          other.sharedBy == this.sharedBy &&
          other.options == this.options &&
          other.isFavorite == this.isFavorite &&
          other.favoritePending == this.favoritePending &&
          other.removing == this.removing &&
          other.receivedAt == this.receivedAt);
}

class WorkoutReceivedTableCompanion
    extends UpdateCompanion<WorkoutReceivedRow> {
  final Value<String> idUser;
  final Value<String> idWorkout;
  final Value<String> view;
  final Value<String> horseName;
  final Value<String> sharedBy;
  final Value<String> options;
  final Value<bool> isFavorite;
  final Value<bool> favoritePending;
  final Value<bool> removing;
  final Value<DateTime> receivedAt;
  final Value<int> rowid;
  const WorkoutReceivedTableCompanion({
    this.idUser = const Value.absent(),
    this.idWorkout = const Value.absent(),
    this.view = const Value.absent(),
    this.horseName = const Value.absent(),
    this.sharedBy = const Value.absent(),
    this.options = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.favoritePending = const Value.absent(),
    this.removing = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutReceivedTableCompanion.insert({
    required String idUser,
    required String idWorkout,
    required String view,
    this.horseName = const Value.absent(),
    this.sharedBy = const Value.absent(),
    this.options = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.favoritePending = const Value.absent(),
    this.removing = const Value.absent(),
    required DateTime receivedAt,
    this.rowid = const Value.absent(),
  }) : idUser = Value(idUser),
       idWorkout = Value(idWorkout),
       view = Value(view),
       receivedAt = Value(receivedAt);
  static Insertable<WorkoutReceivedRow> custom({
    Expression<String>? idUser,
    Expression<String>? idWorkout,
    Expression<String>? view,
    Expression<String>? horseName,
    Expression<String>? sharedBy,
    Expression<String>? options,
    Expression<bool>? isFavorite,
    Expression<bool>? favoritePending,
    Expression<bool>? removing,
    Expression<DateTime>? receivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idUser != null) 'idUser': idUser,
      if (idWorkout != null) 'idWorkout': idWorkout,
      if (view != null) 'view': view,
      if (horseName != null) 'horseName': horseName,
      if (sharedBy != null) 'sharedBy': sharedBy,
      if (options != null) 'options': options,
      if (isFavorite != null) 'isFavorite': isFavorite,
      if (favoritePending != null) 'favoritePending': favoritePending,
      if (removing != null) 'removing': removing,
      if (receivedAt != null) 'receivedAt': receivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutReceivedTableCompanion copyWith({
    Value<String>? idUser,
    Value<String>? idWorkout,
    Value<String>? view,
    Value<String>? horseName,
    Value<String>? sharedBy,
    Value<String>? options,
    Value<bool>? isFavorite,
    Value<bool>? favoritePending,
    Value<bool>? removing,
    Value<DateTime>? receivedAt,
    Value<int>? rowid,
  }) {
    return WorkoutReceivedTableCompanion(
      idUser: idUser ?? this.idUser,
      idWorkout: idWorkout ?? this.idWorkout,
      view: view ?? this.view,
      horseName: horseName ?? this.horseName,
      sharedBy: sharedBy ?? this.sharedBy,
      options: options ?? this.options,
      isFavorite: isFavorite ?? this.isFavorite,
      favoritePending: favoritePending ?? this.favoritePending,
      removing: removing ?? this.removing,
      receivedAt: receivedAt ?? this.receivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idUser.present) {
      map['idUser'] = Variable<String>(idUser.value);
    }
    if (idWorkout.present) {
      map['idWorkout'] = Variable<String>(idWorkout.value);
    }
    if (view.present) {
      map['view'] = Variable<String>(view.value);
    }
    if (horseName.present) {
      map['horseName'] = Variable<String>(horseName.value);
    }
    if (sharedBy.present) {
      map['sharedBy'] = Variable<String>(sharedBy.value);
    }
    if (options.present) {
      map['options'] = Variable<String>(options.value);
    }
    if (isFavorite.present) {
      map['isFavorite'] = Variable<bool>(isFavorite.value);
    }
    if (favoritePending.present) {
      map['favoritePending'] = Variable<bool>(favoritePending.value);
    }
    if (removing.present) {
      map['removing'] = Variable<bool>(removing.value);
    }
    if (receivedAt.present) {
      map['receivedAt'] = Variable<DateTime>(receivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutReceivedTableCompanion(')
          ..write('idUser: $idUser, ')
          ..write('idWorkout: $idWorkout, ')
          ..write('view: $view, ')
          ..write('horseName: $horseName, ')
          ..write('sharedBy: $sharedBy, ')
          ..write('options: $options, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('favoritePending: $favoritePending, ')
          ..write('removing: $removing, ')
          ..write('receivedAt: $receivedAt, ')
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
  late final $WorkoutTableTable workoutTable = $WorkoutTableTable(this);
  late final $WorkoutMarkTableTable workoutMarkTable = $WorkoutMarkTableTable(
    this,
  );
  late final $WorkoutCommentTableTable workoutCommentTable =
      $WorkoutCommentTableTable(this);
  late final $FileUploadTableTable fileUploadTable = $FileUploadTableTable(
    this,
  );
  late final $LegacyImportTableTable legacyImportTable =
      $LegacyImportTableTable(this);
  late final $WorkoutReceivedTableTable workoutReceivedTable =
      $WorkoutReceivedTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    horseTable,
    userHorseTable,
    outboxTable,
    syncStateTable,
    workoutTable,
    workoutMarkTable,
    workoutCommentTable,
    fileUploadTable,
    legacyImportTable,
    workoutReceivedTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'horse',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('userhorse', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('userhorseworkout', kind: UpdateKind.delete)],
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

final class $$HorseTableTableReferences
    extends BaseReferences<_$AppDatabase, $HorseTableTable, HorseRow> {
  $$HorseTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserHorseTableTable, List<UserHorseRow>>
  _userHorseTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userHorseTable,
    aliasName: 'horse__id__userhorse__idHorse',
  );

  $$UserHorseTableTableProcessedTableManager get userHorseTableRefs {
    final manager = $$UserHorseTableTableTableManager(
      $_db,
      $_db.userHorseTable,
    ).filter((f) => f.idHorse.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userHorseTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HorseTableTableFilterComposer
    extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sire => $composableBuilder(
    column: $table.sire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dame => $composableBuilder(
    column: $table.dame,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userHorseTableRefs(
    Expression<bool> Function($$UserHorseTableTableFilterComposer f) f,
  ) {
    final $$UserHorseTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userHorseTable,
      getReferencedColumn: (t) => t.idHorse,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserHorseTableTableFilterComposer(
            $db: $db,
            $table: $db.userHorseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HorseTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sire => $composableBuilder(
    column: $table.sire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dame => $composableBuilder(
    column: $table.dame,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorseTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorseTableTable> {
  $$HorseTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get registrationNumber => $composableBuilder(
    column: $table.registrationNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => column);

  GeneratedColumn<String> get sire =>
      $composableBuilder(column: $table.sire, builder: (column) => column);

  GeneratedColumn<String> get dame =>
      $composableBuilder(column: $table.dame, builder: (column) => column);

  GeneratedColumn<String> get dob =>
      $composableBuilder(column: $table.dob, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  Expression<T> userHorseTableRefs<T extends Object>(
    Expression<T> Function($$UserHorseTableTableAnnotationComposer a) f,
  ) {
    final $$UserHorseTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userHorseTable,
      getReferencedColumn: (t) => t.idHorse,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserHorseTableTableAnnotationComposer(
            $db: $db,
            $table: $db.userHorseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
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
          createFilteringComposer: () =>
              $$HorseTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorseTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorseTableTableAnnotationComposer($db: db, $table: table),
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
              .map(
                (e) => (
                  e.readTable<$HorseTableTable, HorseRow>(table),
                  $$HorseTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userHorseTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userHorseTableRefs) db.userHorseTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userHorseTableRefs)
                    await $_getPrefetchedDataByColumns<
                      HorseRow,
                      $HorseTableTable,
                      UserHorseRow,
                      $UserHorseTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$HorseTableTableReferences
                          ._userHorseTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HorseTableTableReferences(
                            db,
                            table,
                            p0,
                          ).userHorseTableRefs,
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
typedef $$UserHorseTableTableCreateCompanionBuilder =
    UserHorseTableCompanion Function({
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
typedef $$UserHorseTableTableUpdateCompanionBuilder =
    UserHorseTableCompanion Function({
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

final class $$UserHorseTableTableReferences
    extends BaseReferences<_$AppDatabase, $UserHorseTableTable, UserHorseRow> {
  $$UserHorseTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HorseTableTable _idHorseTable(_$AppDatabase db) =>
      db.horseTable.createAlias('userhorse__idHorse__horse__id');

  $$HorseTableTableProcessedTableManager get idHorse {
    final $_column = $_itemColumn<String>('idHorse')!;

    final manager = $$HorseTableTableTableManager(
      $_db,
      $_db.horseTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_idHorseTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserHorseTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstAccessAt => $composableBuilder(
    column: $table.firstAccessAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessChangedAt => $composableBuilder(
    column: $table.accessChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  $$HorseTableTableFilterComposer get idHorse {
    final $$HorseTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorseTableTableFilterComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserHorseTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstAccessAt => $composableBuilder(
    column: $table.firstAccessAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessChangedAt => $composableBuilder(
    column: $table.accessChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$HorseTableTableOrderingComposer get idHorse {
    final $$HorseTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorseTableTableOrderingComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserHorseTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserHorseTableTable> {
  $$UserHorseTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get accessType => $composableBuilder(
    column: $table.accessType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstAccessAt => $composableBuilder(
    column: $table.firstAccessAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessChangedAt => $composableBuilder(
    column: $table.accessChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  $$HorseTableTableAnnotationComposer get idHorse {
    final $$HorseTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idHorse,
      referencedTable: $db.horseTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HorseTableTableAnnotationComposer(
            $db: $db,
            $table: $db.horseTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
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
  $$UserHorseTableTableTableManager(
    _$AppDatabase db,
    $UserHorseTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserHorseTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserHorseTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserHorseTableTableAnnotationComposer($db: db, $table: table),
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
                        referencedTable: $$UserHorseTableTableReferences
                            ._idHorseTable(db),
                        referencedColumn: $$UserHorseTableTableReferences
                            ._idHorseTable(db)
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
typedef $$OutboxTableTableCreateCompanionBuilder =
    OutboxTableCompanion Function({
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
typedef $$OutboxTableTableUpdateCompanionBuilder =
    OutboxTableCompanion Function({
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

class $$OutboxTableTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableFilterComposer({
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

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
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

  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableOrderingComposer({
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

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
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

  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTableTable> {
  $$OutboxTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCode =>
      $composableBuilder(column: $table.lastCode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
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
          (
            OutboxRow,
            BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxRow>,
          ),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableTableManager(_$AppDatabase db, $OutboxTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableTableAnnotationComposer($db: db, $table: table),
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
                  BaseReferences<_$AppDatabase, $OutboxTableTable, OutboxRow>(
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
typedef $$SyncStateTableTableCreateCompanionBuilder =
    SyncStateTableCompanion Function({
      required String idUser,
      Value<String> cursor,
      Value<bool> initialSyncCompleted,
      Value<String?> lastPullAt,
      Value<int> rowid,
    });
typedef $$SyncStateTableTableUpdateCompanionBuilder =
    SyncStateTableCompanion Function({
      Value<String> idUser,
      Value<String> cursor,
      Value<bool> initialSyncCompleted,
      Value<String?> lastPullAt,
      Value<int> rowid,
    });

class $$SyncStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get initialSyncCompleted => $composableBuilder(
    column: $table.initialSyncCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get initialSyncCompleted => $composableBuilder(
    column: $table.initialSyncCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTableTable> {
  $$SyncStateTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<bool> get initialSyncCompleted => $composableBuilder(
    column: $table.initialSyncCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPullAt => $composableBuilder(
    column: $table.lastPullAt,
    builder: (column) => column,
  );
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
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTableTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableTableManager(
    _$AppDatabase db,
    $SyncStateTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableTableAnnotationComposer($db: db, $table: table),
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
                  BaseReferences<
                    _$AppDatabase,
                    $SyncStateTableTable,
                    SyncStateRow
                  >(db, table, e),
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
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTableTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutTableTableCreateCompanionBuilder =
    WorkoutTableCompanion Function({
      Value<int> version,
      Value<String?> serverUpdatedAt,
      Value<DateTime?> localUpdatedAt,
      Value<String> dirtyFields,
      Value<String> syncState,
      Value<String?> quarantineCode,
      required String id,
      Value<String?> idHorse,
      required String date,
      Value<String> trainer,
      Value<String> jockey,
      Value<String> racecourse,
      Value<String> surface,
      Value<String> distance,
      Value<String> workoutType,
      Value<String> workoutTime,
      Value<String> trackCondition,
      Value<String?> weatherData,
      Value<String?> media,
      Value<String> customColor,
      Value<bool> isCalendar,
      Value<String> comments,
      Value<bool> isVisibleComments,
      Value<String?> sessionId,
      Value<int?> actualDistanceFurlongs,
      Value<int?> utcOffset,
      Value<String> laps,
      Value<String?> registerDate,
      Value<String?> createdBy,
      Value<String> createdByName,
      Value<String?> updatedBy,
      Value<int> rowid,
    });
typedef $$WorkoutTableTableUpdateCompanionBuilder =
    WorkoutTableCompanion Function({
      Value<int> version,
      Value<String?> serverUpdatedAt,
      Value<DateTime?> localUpdatedAt,
      Value<String> dirtyFields,
      Value<String> syncState,
      Value<String?> quarantineCode,
      Value<String> id,
      Value<String?> idHorse,
      Value<String> date,
      Value<String> trainer,
      Value<String> jockey,
      Value<String> racecourse,
      Value<String> surface,
      Value<String> distance,
      Value<String> workoutType,
      Value<String> workoutTime,
      Value<String> trackCondition,
      Value<String?> weatherData,
      Value<String?> media,
      Value<String> customColor,
      Value<bool> isCalendar,
      Value<String> comments,
      Value<bool> isVisibleComments,
      Value<String?> sessionId,
      Value<int?> actualDistanceFurlongs,
      Value<int?> utcOffset,
      Value<String> laps,
      Value<String?> registerDate,
      Value<String?> createdBy,
      Value<String> createdByName,
      Value<String?> updatedBy,
      Value<int> rowid,
    });

final class $$WorkoutTableTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutTableTable, WorkoutRow> {
  $$WorkoutTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WorkoutMarkTableTable, List<WorkoutMarkRow>>
  _workoutMarkTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutMarkTable,
    aliasName: 'workout__id__userhorseworkout__idWorkout',
  );

  $$WorkoutMarkTableTableProcessedTableManager get workoutMarkTableRefs {
    final manager = $$WorkoutMarkTableTableTableManager(
      $_db,
      $_db.workoutMarkTable,
    ).filter((f) => f.idWorkout.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutMarkTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutTableTable> {
  $$WorkoutTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idHorse => $composableBuilder(
    column: $table.idHorse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainer => $composableBuilder(
    column: $table.trainer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jockey => $composableBuilder(
    column: $table.jockey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get racecourse => $composableBuilder(
    column: $table.racecourse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distance => $composableBuilder(
    column: $table.distance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutTime => $composableBuilder(
    column: $table.workoutTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackCondition => $composableBuilder(
    column: $table.trackCondition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weatherData => $composableBuilder(
    column: $table.weatherData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customColor => $composableBuilder(
    column: $table.customColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCalendar => $composableBuilder(
    column: $table.isCalendar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualDistanceFurlongs => $composableBuilder(
    column: $table.actualDistanceFurlongs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffset => $composableBuilder(
    column: $table.utcOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get laps => $composableBuilder(
    column: $table.laps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutMarkTableRefs(
    Expression<bool> Function($$WorkoutMarkTableTableFilterComposer f) f,
  ) {
    final $$WorkoutMarkTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutMarkTable,
      getReferencedColumn: (t) => t.idWorkout,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutMarkTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutMarkTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutTableTable> {
  $$WorkoutTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idHorse => $composableBuilder(
    column: $table.idHorse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainer => $composableBuilder(
    column: $table.trainer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jockey => $composableBuilder(
    column: $table.jockey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get racecourse => $composableBuilder(
    column: $table.racecourse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surface => $composableBuilder(
    column: $table.surface,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distance => $composableBuilder(
    column: $table.distance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutTime => $composableBuilder(
    column: $table.workoutTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackCondition => $composableBuilder(
    column: $table.trackCondition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weatherData => $composableBuilder(
    column: $table.weatherData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customColor => $composableBuilder(
    column: $table.customColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCalendar => $composableBuilder(
    column: $table.isCalendar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualDistanceFurlongs => $composableBuilder(
    column: $table.actualDistanceFurlongs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffset => $composableBuilder(
    column: $table.utcOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get laps => $composableBuilder(
    column: $table.laps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutTableTable> {
  $$WorkoutTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverUpdatedAt => $composableBuilder(
    column: $table.serverUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idHorse =>
      $composableBuilder(column: $table.idHorse, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get trainer =>
      $composableBuilder(column: $table.trainer, builder: (column) => column);

  GeneratedColumn<String> get jockey =>
      $composableBuilder(column: $table.jockey, builder: (column) => column);

  GeneratedColumn<String> get racecourse => $composableBuilder(
    column: $table.racecourse,
    builder: (column) => column,
  );

  GeneratedColumn<String> get surface =>
      $composableBuilder(column: $table.surface, builder: (column) => column);

  GeneratedColumn<String> get distance =>
      $composableBuilder(column: $table.distance, builder: (column) => column);

  GeneratedColumn<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workoutTime => $composableBuilder(
    column: $table.workoutTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackCondition => $composableBuilder(
    column: $table.trackCondition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weatherData => $composableBuilder(
    column: $table.weatherData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<String> get customColor => $composableBuilder(
    column: $table.customColor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCalendar => $composableBuilder(
    column: $table.isCalendar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comments =>
      $composableBuilder(column: $table.comments, builder: (column) => column);

  GeneratedColumn<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<int> get actualDistanceFurlongs => $composableBuilder(
    column: $table.actualDistanceFurlongs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffset =>
      $composableBuilder(column: $table.utcOffset, builder: (column) => column);

  GeneratedColumn<String> get laps =>
      $composableBuilder(column: $table.laps, builder: (column) => column);

  GeneratedColumn<String> get registerDate => $composableBuilder(
    column: $table.registerDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  Expression<T> workoutMarkTableRefs<T extends Object>(
    Expression<T> Function($$WorkoutMarkTableTableAnnotationComposer a) f,
  ) {
    final $$WorkoutMarkTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutMarkTable,
      getReferencedColumn: (t) => t.idWorkout,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutMarkTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutMarkTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutTableTable,
          WorkoutRow,
          $$WorkoutTableTableFilterComposer,
          $$WorkoutTableTableOrderingComposer,
          $$WorkoutTableTableAnnotationComposer,
          $$WorkoutTableTableCreateCompanionBuilder,
          $$WorkoutTableTableUpdateCompanionBuilder,
          (WorkoutRow, $$WorkoutTableTableReferences),
          WorkoutRow,
          PrefetchHooks Function({bool workoutMarkTableRefs})
        > {
  $$WorkoutTableTableTableManager(_$AppDatabase db, $WorkoutTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String?> serverUpdatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> idHorse = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> trainer = const Value.absent(),
                Value<String> jockey = const Value.absent(),
                Value<String> racecourse = const Value.absent(),
                Value<String> surface = const Value.absent(),
                Value<String> distance = const Value.absent(),
                Value<String> workoutType = const Value.absent(),
                Value<String> workoutTime = const Value.absent(),
                Value<String> trackCondition = const Value.absent(),
                Value<String?> weatherData = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<String> customColor = const Value.absent(),
                Value<bool> isCalendar = const Value.absent(),
                Value<String> comments = const Value.absent(),
                Value<bool> isVisibleComments = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int?> actualDistanceFurlongs = const Value.absent(),
                Value<int?> utcOffset = const Value.absent(),
                Value<String> laps = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String> createdByName = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutTableCompanion(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                idHorse: idHorse,
                date: date,
                trainer: trainer,
                jockey: jockey,
                racecourse: racecourse,
                surface: surface,
                distance: distance,
                workoutType: workoutType,
                workoutTime: workoutTime,
                trackCondition: trackCondition,
                weatherData: weatherData,
                media: media,
                customColor: customColor,
                isCalendar: isCalendar,
                comments: comments,
                isVisibleComments: isVisibleComments,
                sessionId: sessionId,
                actualDistanceFurlongs: actualDistanceFurlongs,
                utcOffset: utcOffset,
                laps: laps,
                registerDate: registerDate,
                createdBy: createdBy,
                createdByName: createdByName,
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
                Value<String?> idHorse = const Value.absent(),
                required String date,
                Value<String> trainer = const Value.absent(),
                Value<String> jockey = const Value.absent(),
                Value<String> racecourse = const Value.absent(),
                Value<String> surface = const Value.absent(),
                Value<String> distance = const Value.absent(),
                Value<String> workoutType = const Value.absent(),
                Value<String> workoutTime = const Value.absent(),
                Value<String> trackCondition = const Value.absent(),
                Value<String?> weatherData = const Value.absent(),
                Value<String?> media = const Value.absent(),
                Value<String> customColor = const Value.absent(),
                Value<bool> isCalendar = const Value.absent(),
                Value<String> comments = const Value.absent(),
                Value<bool> isVisibleComments = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int?> actualDistanceFurlongs = const Value.absent(),
                Value<int?> utcOffset = const Value.absent(),
                Value<String> laps = const Value.absent(),
                Value<String?> registerDate = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<String> createdByName = const Value.absent(),
                Value<String?> updatedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutTableCompanion.insert(
                version: version,
                serverUpdatedAt: serverUpdatedAt,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                quarantineCode: quarantineCode,
                id: id,
                idHorse: idHorse,
                date: date,
                trainer: trainer,
                jockey: jockey,
                racecourse: racecourse,
                surface: surface,
                distance: distance,
                workoutType: workoutType,
                workoutTime: workoutTime,
                trackCondition: trackCondition,
                weatherData: weatherData,
                media: media,
                customColor: customColor,
                isCalendar: isCalendar,
                comments: comments,
                isVisibleComments: isVisibleComments,
                sessionId: sessionId,
                actualDistanceFurlongs: actualDistanceFurlongs,
                utcOffset: utcOffset,
                laps: laps,
                registerDate: registerDate,
                createdBy: createdBy,
                createdByName: createdByName,
                updatedBy: updatedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutTableTable, WorkoutRow>(table),
                  $$WorkoutTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutMarkTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutMarkTableRefs) db.workoutMarkTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutMarkTableRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutRow,
                      $WorkoutTableTable,
                      WorkoutMarkRow,
                      $WorkoutMarkTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutTableTableReferences
                          ._workoutMarkTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutTableTableReferences(
                            db,
                            table,
                            p0,
                          ).workoutMarkTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'idWorkout',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutTableTable,
      WorkoutRow,
      $$WorkoutTableTableFilterComposer,
      $$WorkoutTableTableOrderingComposer,
      $$WorkoutTableTableAnnotationComposer,
      $$WorkoutTableTableCreateCompanionBuilder,
      $$WorkoutTableTableUpdateCompanionBuilder,
      (WorkoutRow, $$WorkoutTableTableReferences),
      WorkoutRow,
      PrefetchHooks Function({bool workoutMarkTableRefs})
    >;
typedef $$WorkoutMarkTableTableCreateCompanionBuilder =
    WorkoutMarkTableCompanion Function({
      required String idUser,
      required String idWorkout,
      Value<bool> isFavorite,
      Value<bool> isNew,
      Value<DateTime?> localUpdatedAt,
      Value<String> dirtyFields,
      Value<String> syncState,
      Value<int> rowid,
    });
typedef $$WorkoutMarkTableTableUpdateCompanionBuilder =
    WorkoutMarkTableCompanion Function({
      Value<String> idUser,
      Value<String> idWorkout,
      Value<bool> isFavorite,
      Value<bool> isNew,
      Value<DateTime?> localUpdatedAt,
      Value<String> dirtyFields,
      Value<String> syncState,
      Value<int> rowid,
    });

final class $$WorkoutMarkTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutMarkTableTable, WorkoutMarkRow> {
  $$WorkoutMarkTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutTableTable _idWorkoutTable(_$AppDatabase db) =>
      db.workoutTable.createAlias('userhorseworkout__idWorkout__workout__id');

  $$WorkoutTableTableProcessedTableManager get idWorkout {
    final $_column = $_itemColumn<String>('idWorkout')!;

    final manager = $$WorkoutTableTableTableManager(
      $_db,
      $_db.workoutTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_idWorkoutTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutMarkTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutMarkTableTable> {
  $$WorkoutMarkTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutTableTableFilterComposer get idWorkout {
    final $$WorkoutTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idWorkout,
      referencedTable: $db.workoutTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTableTableFilterComposer(
            $db: $db,
            $table: $db.workoutTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutMarkTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutMarkTableTable> {
  $$WorkoutMarkTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutTableTableOrderingComposer get idWorkout {
    final $$WorkoutTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idWorkout,
      referencedTable: $db.workoutTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTableTableOrderingComposer(
            $db: $db,
            $table: $db.workoutTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutMarkTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutMarkTableTable> {
  $$WorkoutMarkTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dirtyFields => $composableBuilder(
    column: $table.dirtyFields,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  $$WorkoutTableTableAnnotationComposer get idWorkout {
    final $$WorkoutTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.idWorkout,
      referencedTable: $db.workoutTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutTableTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutMarkTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutMarkTableTable,
          WorkoutMarkRow,
          $$WorkoutMarkTableTableFilterComposer,
          $$WorkoutMarkTableTableOrderingComposer,
          $$WorkoutMarkTableTableAnnotationComposer,
          $$WorkoutMarkTableTableCreateCompanionBuilder,
          $$WorkoutMarkTableTableUpdateCompanionBuilder,
          (WorkoutMarkRow, $$WorkoutMarkTableTableReferences),
          WorkoutMarkRow,
          PrefetchHooks Function({bool idWorkout})
        > {
  $$WorkoutMarkTableTableTableManager(
    _$AppDatabase db,
    $WorkoutMarkTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutMarkTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutMarkTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutMarkTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idUser = const Value.absent(),
                Value<String> idWorkout = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutMarkTableCompanion(
                idUser: idUser,
                idWorkout: idWorkout,
                isFavorite: isFavorite,
                isNew: isNew,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idUser,
                required String idWorkout,
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> dirtyFields = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutMarkTableCompanion.insert(
                idUser: idUser,
                idWorkout: idWorkout,
                isFavorite: isFavorite,
                isNew: isNew,
                localUpdatedAt: localUpdatedAt,
                dirtyFields: dirtyFields,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutMarkTableTable, WorkoutMarkRow>(table),
                  $$WorkoutMarkTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({idWorkout = false}) {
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
                    if (idWorkout) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.idWorkout,
                        referencedTable: $$WorkoutMarkTableTableReferences
                            ._idWorkoutTable(db),
                        referencedColumn: $$WorkoutMarkTableTableReferences
                            ._idWorkoutTable(db)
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

typedef $$WorkoutMarkTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutMarkTableTable,
      WorkoutMarkRow,
      $$WorkoutMarkTableTableFilterComposer,
      $$WorkoutMarkTableTableOrderingComposer,
      $$WorkoutMarkTableTableAnnotationComposer,
      $$WorkoutMarkTableTableCreateCompanionBuilder,
      $$WorkoutMarkTableTableUpdateCompanionBuilder,
      (WorkoutMarkRow, $$WorkoutMarkTableTableReferences),
      WorkoutMarkRow,
      PrefetchHooks Function({bool idWorkout})
    >;
typedef $$WorkoutCommentTableTableCreateCompanionBuilder =
    WorkoutCommentTableCompanion Function({
      required String id,
      required String idWorkout,
      required String idUser,
      Value<String> comments,
      Value<bool> isVisibleComments,
      Value<String> firstName,
      Value<String> lastName,
      Value<String?> updatedAt,
      Value<DateTime?> localUpdatedAt,
      Value<String> syncState,
      Value<String?> quarantineCode,
      Value<int> rowid,
    });
typedef $$WorkoutCommentTableTableUpdateCompanionBuilder =
    WorkoutCommentTableCompanion Function({
      Value<String> id,
      Value<String> idWorkout,
      Value<String> idUser,
      Value<String> comments,
      Value<bool> isVisibleComments,
      Value<String> firstName,
      Value<String> lastName,
      Value<String?> updatedAt,
      Value<DateTime?> localUpdatedAt,
      Value<String> syncState,
      Value<String?> quarantineCode,
      Value<int> rowid,
    });

class $$WorkoutCommentTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutCommentTableTable> {
  $$WorkoutCommentTableTableFilterComposer({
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

  ColumnFilters<String> get idWorkout => $composableBuilder(
    column: $table.idWorkout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutCommentTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutCommentTableTable> {
  $$WorkoutCommentTableTableOrderingComposer({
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

  ColumnOrderings<String> get idWorkout => $composableBuilder(
    column: $table.idWorkout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comments => $composableBuilder(
    column: $table.comments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutCommentTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutCommentTableTable> {
  $$WorkoutCommentTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idWorkout =>
      $composableBuilder(column: $table.idWorkout, builder: (column) => column);

  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get comments =>
      $composableBuilder(column: $table.comments, builder: (column) => column);

  GeneratedColumn<bool> get isVisibleComments => $composableBuilder(
    column: $table.isVisibleComments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get localUpdatedAt => $composableBuilder(
    column: $table.localUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get quarantineCode => $composableBuilder(
    column: $table.quarantineCode,
    builder: (column) => column,
  );
}

class $$WorkoutCommentTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutCommentTableTable,
          WorkoutCommentRow,
          $$WorkoutCommentTableTableFilterComposer,
          $$WorkoutCommentTableTableOrderingComposer,
          $$WorkoutCommentTableTableAnnotationComposer,
          $$WorkoutCommentTableTableCreateCompanionBuilder,
          $$WorkoutCommentTableTableUpdateCompanionBuilder,
          (
            WorkoutCommentRow,
            BaseReferences<
              _$AppDatabase,
              $WorkoutCommentTableTable,
              WorkoutCommentRow
            >,
          ),
          WorkoutCommentRow,
          PrefetchHooks Function()
        > {
  $$WorkoutCommentTableTableTableManager(
    _$AppDatabase db,
    $WorkoutCommentTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutCommentTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutCommentTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutCommentTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idWorkout = const Value.absent(),
                Value<String> idUser = const Value.absent(),
                Value<String> comments = const Value.absent(),
                Value<bool> isVisibleComments = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutCommentTableCompanion(
                id: id,
                idWorkout: idWorkout,
                idUser: idUser,
                comments: comments,
                isVisibleComments: isVisibleComments,
                firstName: firstName,
                lastName: lastName,
                updatedAt: updatedAt,
                localUpdatedAt: localUpdatedAt,
                syncState: syncState,
                quarantineCode: quarantineCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idWorkout,
                required String idUser,
                Value<String> comments = const Value.absent(),
                Value<bool> isVisibleComments = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
                Value<DateTime?> localUpdatedAt = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> quarantineCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutCommentTableCompanion.insert(
                id: id,
                idWorkout: idWorkout,
                idUser: idUser,
                comments: comments,
                isVisibleComments: isVisibleComments,
                firstName: firstName,
                lastName: lastName,
                updatedAt: updatedAt,
                localUpdatedAt: localUpdatedAt,
                syncState: syncState,
                quarantineCode: quarantineCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutCommentTableTable, WorkoutCommentRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WorkoutCommentTableTable,
                    WorkoutCommentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutCommentTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutCommentTableTable,
      WorkoutCommentRow,
      $$WorkoutCommentTableTableFilterComposer,
      $$WorkoutCommentTableTableOrderingComposer,
      $$WorkoutCommentTableTableAnnotationComposer,
      $$WorkoutCommentTableTableCreateCompanionBuilder,
      $$WorkoutCommentTableTableUpdateCompanionBuilder,
      (
        WorkoutCommentRow,
        BaseReferences<
          _$AppDatabase,
          $WorkoutCommentTableTable,
          WorkoutCommentRow
        >,
      ),
      WorkoutCommentRow,
      PrefetchHooks Function()
    >;
typedef $$FileUploadTableTableCreateCompanionBuilder =
    FileUploadTableCompanion Function({
      required String id,
      required String idUser,
      required String purpose,
      required String target,
      required String op,
      Value<String?> path,
      Value<String?> contentType,
      Value<int> size,
      Value<String?> audience,
      Value<String?> moment,
      Value<String?> ref,
      Value<String?> ticket,
      Value<bool> allowCellular,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastCode,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$FileUploadTableTableUpdateCompanionBuilder =
    FileUploadTableCompanion Function({
      Value<String> id,
      Value<String> idUser,
      Value<String> purpose,
      Value<String> target,
      Value<String> op,
      Value<String?> path,
      Value<String?> contentType,
      Value<int> size,
      Value<String?> audience,
      Value<String?> moment,
      Value<String?> ref,
      Value<String?> ticket,
      Value<bool> allowCellular,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastCode,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$FileUploadTableTableFilterComposer
    extends Composer<_$AppDatabase, $FileUploadTableTable> {
  $$FileUploadTableTableFilterComposer({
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

  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ticket => $composableBuilder(
    column: $table.ticket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowCellular => $composableBuilder(
    column: $table.allowCellular,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FileUploadTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FileUploadTableTable> {
  $$FileUploadTableTableOrderingComposer({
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

  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ticket => $composableBuilder(
    column: $table.ticket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowCellular => $composableBuilder(
    column: $table.allowCellular,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCode => $composableBuilder(
    column: $table.lastCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FileUploadTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileUploadTableTable> {
  $$FileUploadTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get audience =>
      $composableBuilder(column: $table.audience, builder: (column) => column);

  GeneratedColumn<String> get moment =>
      $composableBuilder(column: $table.moment, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<String> get ticket =>
      $composableBuilder(column: $table.ticket, builder: (column) => column);

  GeneratedColumn<bool> get allowCellular => $composableBuilder(
    column: $table.allowCellular,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCode =>
      $composableBuilder(column: $table.lastCode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FileUploadTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileUploadTableTable,
          FileUploadRow,
          $$FileUploadTableTableFilterComposer,
          $$FileUploadTableTableOrderingComposer,
          $$FileUploadTableTableAnnotationComposer,
          $$FileUploadTableTableCreateCompanionBuilder,
          $$FileUploadTableTableUpdateCompanionBuilder,
          (
            FileUploadRow,
            BaseReferences<_$AppDatabase, $FileUploadTableTable, FileUploadRow>,
          ),
          FileUploadRow,
          PrefetchHooks Function()
        > {
  $$FileUploadTableTableTableManager(
    _$AppDatabase db,
    $FileUploadTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileUploadTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileUploadTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileUploadTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> idUser = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<String?> audience = const Value.absent(),
                Value<String?> moment = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<String?> ticket = const Value.absent(),
                Value<bool> allowCellular = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileUploadTableCompanion(
                id: id,
                idUser: idUser,
                purpose: purpose,
                target: target,
                op: op,
                path: path,
                contentType: contentType,
                size: size,
                audience: audience,
                moment: moment,
                ref: ref,
                ticket: ticket,
                allowCellular: allowCellular,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastCode: lastCode,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String idUser,
                required String purpose,
                required String target,
                required String op,
                Value<String?> path = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<String?> audience = const Value.absent(),
                Value<String?> moment = const Value.absent(),
                Value<String?> ref = const Value.absent(),
                Value<String?> ticket = const Value.absent(),
                Value<bool> allowCellular = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastCode = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FileUploadTableCompanion.insert(
                id: id,
                idUser: idUser,
                purpose: purpose,
                target: target,
                op: op,
                path: path,
                contentType: contentType,
                size: size,
                audience: audience,
                moment: moment,
                ref: ref,
                ticket: ticket,
                allowCellular: allowCellular,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastCode: lastCode,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FileUploadTableTable, FileUploadRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FileUploadTableTable,
                    FileUploadRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FileUploadTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileUploadTableTable,
      FileUploadRow,
      $$FileUploadTableTableFilterComposer,
      $$FileUploadTableTableOrderingComposer,
      $$FileUploadTableTableAnnotationComposer,
      $$FileUploadTableTableCreateCompanionBuilder,
      $$FileUploadTableTableUpdateCompanionBuilder,
      (
        FileUploadRow,
        BaseReferences<_$AppDatabase, $FileUploadTableTable, FileUploadRow>,
      ),
      FileUploadRow,
      PrefetchHooks Function()
    >;
typedef $$LegacyImportTableTableCreateCompanionBuilder =
    LegacyImportTableCompanion Function({
      required String idUser,
      required DateTime importedAt,
      Value<int> workouts,
      Value<DateTime?> uploadedAt,
      Value<int> rowid,
    });
typedef $$LegacyImportTableTableUpdateCompanionBuilder =
    LegacyImportTableCompanion Function({
      Value<String> idUser,
      Value<DateTime> importedAt,
      Value<int> workouts,
      Value<DateTime?> uploadedAt,
      Value<int> rowid,
    });

class $$LegacyImportTableTableFilterComposer
    extends Composer<_$AppDatabase, $LegacyImportTableTable> {
  $$LegacyImportTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get workouts => $composableBuilder(
    column: $table.workouts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LegacyImportTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LegacyImportTableTable> {
  $$LegacyImportTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get workouts => $composableBuilder(
    column: $table.workouts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LegacyImportTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LegacyImportTableTable> {
  $$LegacyImportTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get workouts =>
      $composableBuilder(column: $table.workouts, builder: (column) => column);

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );
}

class $$LegacyImportTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LegacyImportTableTable,
          LegacyImportRow,
          $$LegacyImportTableTableFilterComposer,
          $$LegacyImportTableTableOrderingComposer,
          $$LegacyImportTableTableAnnotationComposer,
          $$LegacyImportTableTableCreateCompanionBuilder,
          $$LegacyImportTableTableUpdateCompanionBuilder,
          (
            LegacyImportRow,
            BaseReferences<
              _$AppDatabase,
              $LegacyImportTableTable,
              LegacyImportRow
            >,
          ),
          LegacyImportRow,
          PrefetchHooks Function()
        > {
  $$LegacyImportTableTableTableManager(
    _$AppDatabase db,
    $LegacyImportTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegacyImportTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LegacyImportTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LegacyImportTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> idUser = const Value.absent(),
                Value<DateTime> importedAt = const Value.absent(),
                Value<int> workouts = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LegacyImportTableCompanion(
                idUser: idUser,
                importedAt: importedAt,
                workouts: workouts,
                uploadedAt: uploadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idUser,
                required DateTime importedAt,
                Value<int> workouts = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LegacyImportTableCompanion.insert(
                idUser: idUser,
                importedAt: importedAt,
                workouts: workouts,
                uploadedAt: uploadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LegacyImportTableTable, LegacyImportRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LegacyImportTableTable,
                    LegacyImportRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LegacyImportTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LegacyImportTableTable,
      LegacyImportRow,
      $$LegacyImportTableTableFilterComposer,
      $$LegacyImportTableTableOrderingComposer,
      $$LegacyImportTableTableAnnotationComposer,
      $$LegacyImportTableTableCreateCompanionBuilder,
      $$LegacyImportTableTableUpdateCompanionBuilder,
      (
        LegacyImportRow,
        BaseReferences<_$AppDatabase, $LegacyImportTableTable, LegacyImportRow>,
      ),
      LegacyImportRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutReceivedTableTableCreateCompanionBuilder =
    WorkoutReceivedTableCompanion Function({
      required String idUser,
      required String idWorkout,
      required String view,
      Value<String> horseName,
      Value<String> sharedBy,
      Value<String> options,
      Value<bool> isFavorite,
      Value<bool> favoritePending,
      Value<bool> removing,
      required DateTime receivedAt,
      Value<int> rowid,
    });
typedef $$WorkoutReceivedTableTableUpdateCompanionBuilder =
    WorkoutReceivedTableCompanion Function({
      Value<String> idUser,
      Value<String> idWorkout,
      Value<String> view,
      Value<String> horseName,
      Value<String> sharedBy,
      Value<String> options,
      Value<bool> isFavorite,
      Value<bool> favoritePending,
      Value<bool> removing,
      Value<DateTime> receivedAt,
      Value<int> rowid,
    });

class $$WorkoutReceivedTableTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutReceivedTableTable> {
  $$WorkoutReceivedTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idWorkout => $composableBuilder(
    column: $table.idWorkout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseName => $composableBuilder(
    column: $table.horseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedBy => $composableBuilder(
    column: $table.sharedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favoritePending => $composableBuilder(
    column: $table.favoritePending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get removing => $composableBuilder(
    column: $table.removing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutReceivedTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutReceivedTableTable> {
  $$WorkoutReceivedTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idUser => $composableBuilder(
    column: $table.idUser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idWorkout => $composableBuilder(
    column: $table.idWorkout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseName => $composableBuilder(
    column: $table.horseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedBy => $composableBuilder(
    column: $table.sharedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favoritePending => $composableBuilder(
    column: $table.favoritePending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get removing => $composableBuilder(
    column: $table.removing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutReceivedTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutReceivedTableTable> {
  $$WorkoutReceivedTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idUser =>
      $composableBuilder(column: $table.idUser, builder: (column) => column);

  GeneratedColumn<String> get idWorkout =>
      $composableBuilder(column: $table.idWorkout, builder: (column) => column);

  GeneratedColumn<String> get view =>
      $composableBuilder(column: $table.view, builder: (column) => column);

  GeneratedColumn<String> get horseName =>
      $composableBuilder(column: $table.horseName, builder: (column) => column);

  GeneratedColumn<String> get sharedBy =>
      $composableBuilder(column: $table.sharedBy, builder: (column) => column);

  GeneratedColumn<String> get options =>
      $composableBuilder(column: $table.options, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favoritePending => $composableBuilder(
    column: $table.favoritePending,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get removing =>
      $composableBuilder(column: $table.removing, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );
}

class $$WorkoutReceivedTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutReceivedTableTable,
          WorkoutReceivedRow,
          $$WorkoutReceivedTableTableFilterComposer,
          $$WorkoutReceivedTableTableOrderingComposer,
          $$WorkoutReceivedTableTableAnnotationComposer,
          $$WorkoutReceivedTableTableCreateCompanionBuilder,
          $$WorkoutReceivedTableTableUpdateCompanionBuilder,
          (
            WorkoutReceivedRow,
            BaseReferences<
              _$AppDatabase,
              $WorkoutReceivedTableTable,
              WorkoutReceivedRow
            >,
          ),
          WorkoutReceivedRow,
          PrefetchHooks Function()
        > {
  $$WorkoutReceivedTableTableTableManager(
    _$AppDatabase db,
    $WorkoutReceivedTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutReceivedTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutReceivedTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutReceivedTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> idUser = const Value.absent(),
                Value<String> idWorkout = const Value.absent(),
                Value<String> view = const Value.absent(),
                Value<String> horseName = const Value.absent(),
                Value<String> sharedBy = const Value.absent(),
                Value<String> options = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> favoritePending = const Value.absent(),
                Value<bool> removing = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutReceivedTableCompanion(
                idUser: idUser,
                idWorkout: idWorkout,
                view: view,
                horseName: horseName,
                sharedBy: sharedBy,
                options: options,
                isFavorite: isFavorite,
                favoritePending: favoritePending,
                removing: removing,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idUser,
                required String idWorkout,
                required String view,
                Value<String> horseName = const Value.absent(),
                Value<String> sharedBy = const Value.absent(),
                Value<String> options = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> favoritePending = const Value.absent(),
                Value<bool> removing = const Value.absent(),
                required DateTime receivedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutReceivedTableCompanion.insert(
                idUser: idUser,
                idWorkout: idWorkout,
                view: view,
                horseName: horseName,
                sharedBy: sharedBy,
                options: options,
                isFavorite: isFavorite,
                favoritePending: favoritePending,
                removing: removing,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutReceivedTableTable, WorkoutReceivedRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WorkoutReceivedTableTable,
                    WorkoutReceivedRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutReceivedTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutReceivedTableTable,
      WorkoutReceivedRow,
      $$WorkoutReceivedTableTableFilterComposer,
      $$WorkoutReceivedTableTableOrderingComposer,
      $$WorkoutReceivedTableTableAnnotationComposer,
      $$WorkoutReceivedTableTableCreateCompanionBuilder,
      $$WorkoutReceivedTableTableUpdateCompanionBuilder,
      (
        WorkoutReceivedRow,
        BaseReferences<
          _$AppDatabase,
          $WorkoutReceivedTableTable,
          WorkoutReceivedRow
        >,
      ),
      WorkoutReceivedRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HorseTableTableTableManager get horseTable =>
      $$HorseTableTableTableManager(_db, _db.horseTable);
  $$UserHorseTableTableTableManager get userHorseTable =>
      $$UserHorseTableTableTableManager(_db, _db.userHorseTable);
  $$OutboxTableTableTableManager get outboxTable =>
      $$OutboxTableTableTableManager(_db, _db.outboxTable);
  $$SyncStateTableTableTableManager get syncStateTable =>
      $$SyncStateTableTableTableManager(_db, _db.syncStateTable);
  $$WorkoutTableTableTableManager get workoutTable =>
      $$WorkoutTableTableTableManager(_db, _db.workoutTable);
  $$WorkoutMarkTableTableTableManager get workoutMarkTable =>
      $$WorkoutMarkTableTableTableManager(_db, _db.workoutMarkTable);
  $$WorkoutCommentTableTableTableManager get workoutCommentTable =>
      $$WorkoutCommentTableTableTableManager(_db, _db.workoutCommentTable);
  $$FileUploadTableTableTableManager get fileUploadTable =>
      $$FileUploadTableTableTableManager(_db, _db.fileUploadTable);
  $$LegacyImportTableTableTableManager get legacyImportTable =>
      $$LegacyImportTableTableTableManager(_db, _db.legacyImportTable);
  $$WorkoutReceivedTableTableTableManager get workoutReceivedTable =>
      $$WorkoutReceivedTableTableTableManager(_db, _db.workoutReceivedTable);
}
