// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChildrenTable extends Children with TableInfo<$ChildrenTable, Child> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChildrenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta('firstName');
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta('lastName');
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta('birthDate');
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthTimeMeta = const VerificationMeta('birthTime');
  @override
  late final GeneratedColumn<String> birthTime = GeneratedColumn<String>(
    'birth_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gestationalWeeksMeta = const VerificationMeta('gestationalWeeks');
  @override
  late final GeneratedColumn<int> gestationalWeeks = GeneratedColumn<int>(
    'gestational_weeks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gestationalDaysMeta = const VerificationMeta('gestationalDays');
  @override
  late final GeneratedColumn<int> gestationalDays = GeneratedColumn<int>(
    'gestational_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFF2C230),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    firstName,
    lastName,
    birthDate,
    birthTime,
    sex,
    gestationalWeeks,
    gestationalDays,
    colorValue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'children';
  @override
  VerificationContext validateIntegrity(Insertable<Child> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta, firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta, lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('birth_date')) {
      context.handle(_birthDateMeta, birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta));
    } else if (isInserting) {
      context.missing(_birthDateMeta);
    }
    if (data.containsKey('birth_time')) {
      context.handle(_birthTimeMeta, birthTime.isAcceptableOrUnknown(data['birth_time']!, _birthTimeMeta));
    }
    if (data.containsKey('sex')) {
      context.handle(_sexMeta, sex.isAcceptableOrUnknown(data['sex']!, _sexMeta));
    }
    if (data.containsKey('gestational_weeks')) {
      context.handle(
        _gestationalWeeksMeta,
        gestationalWeeks.isAcceptableOrUnknown(data['gestational_weeks']!, _gestationalWeeksMeta),
      );
    }
    if (data.containsKey('gestational_days')) {
      context.handle(
        _gestationalDaysMeta,
        gestationalDays.isAcceptableOrUnknown(data['gestational_days']!, _gestationalDaysMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(_colorValueMeta, colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Child map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Child(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      firstName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}first_name'])!,
      lastName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_name'])!,
      birthDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}birth_date'])!,
      birthTime: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}birth_time']),
      sex: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sex']),
      gestationalWeeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gestational_weeks'],
      ),
      gestationalDays: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}gestational_days']),
      colorValue: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
    );
  }

  @override
  $ChildrenTable createAlias(String alias) {
    return $ChildrenTable(attachedDatabase, alias);
  }
}

class Child extends DataClass implements Insertable<Child> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String firstName;
  final String lastName;
  final DateTime birthDate;

  /// `HH:mm`
  final String? birthTime;

  /// `m`, `f`, `d`
  final String? sex;
  final int? gestationalWeeks;
  final int? gestationalDays;
  final int colorValue;
  const Child({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    this.birthTime,
    this.sex,
    this.gestationalWeeks,
    this.gestationalDays,
    required this.colorValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['birth_date'] = Variable<DateTime>(birthDate);
    if (!nullToAbsent || birthTime != null) {
      map['birth_time'] = Variable<String>(birthTime);
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>(sex);
    }
    if (!nullToAbsent || gestationalWeeks != null) {
      map['gestational_weeks'] = Variable<int>(gestationalWeeks);
    }
    if (!nullToAbsent || gestationalDays != null) {
      map['gestational_days'] = Variable<int>(gestationalDays);
    }
    map['color_value'] = Variable<int>(colorValue);
    return map;
  }

  ChildrenCompanion toCompanion(bool nullToAbsent) {
    return ChildrenCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      firstName: Value(firstName),
      lastName: Value(lastName),
      birthDate: Value(birthDate),
      birthTime: birthTime == null && nullToAbsent ? const Value.absent() : Value(birthTime),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      gestationalWeeks: gestationalWeeks == null && nullToAbsent ? const Value.absent() : Value(gestationalWeeks),
      gestationalDays: gestationalDays == null && nullToAbsent ? const Value.absent() : Value(gestationalDays),
      colorValue: Value(colorValue),
    );
  }

  factory Child.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Child(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      birthDate: serializer.fromJson<DateTime>(json['birthDate']),
      birthTime: serializer.fromJson<String?>(json['birthTime']),
      sex: serializer.fromJson<String?>(json['sex']),
      gestationalWeeks: serializer.fromJson<int?>(json['gestationalWeeks']),
      gestationalDays: serializer.fromJson<int?>(json['gestationalDays']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'birthDate': serializer.toJson<DateTime>(birthDate),
      'birthTime': serializer.toJson<String?>(birthTime),
      'sex': serializer.toJson<String?>(sex),
      'gestationalWeeks': serializer.toJson<int?>(gestationalWeeks),
      'gestationalDays': serializer.toJson<int?>(gestationalDays),
      'colorValue': serializer.toJson<int>(colorValue),
    };
  }

  Child copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? firstName,
    String? lastName,
    DateTime? birthDate,
    Value<String?> birthTime = const Value.absent(),
    Value<String?> sex = const Value.absent(),
    Value<int?> gestationalWeeks = const Value.absent(),
    Value<int?> gestationalDays = const Value.absent(),
    int? colorValue,
  }) => Child(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    birthDate: birthDate ?? this.birthDate,
    birthTime: birthTime.present ? birthTime.value : this.birthTime,
    sex: sex.present ? sex.value : this.sex,
    gestationalWeeks: gestationalWeeks.present ? gestationalWeeks.value : this.gestationalWeeks,
    gestationalDays: gestationalDays.present ? gestationalDays.value : this.gestationalDays,
    colorValue: colorValue ?? this.colorValue,
  );
  Child copyWithCompanion(ChildrenCompanion data) {
    return Child(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      birthTime: data.birthTime.present ? data.birthTime.value : this.birthTime,
      sex: data.sex.present ? data.sex.value : this.sex,
      gestationalWeeks: data.gestationalWeeks.present ? data.gestationalWeeks.value : this.gestationalWeeks,
      gestationalDays: data.gestationalDays.present ? data.gestationalDays.value : this.gestationalDays,
      colorValue: data.colorValue.present ? data.colorValue.value : this.colorValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Child(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthTime: $birthTime, ')
          ..write('sex: $sex, ')
          ..write('gestationalWeeks: $gestationalWeeks, ')
          ..write('gestationalDays: $gestationalDays, ')
          ..write('colorValue: $colorValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    firstName,
    lastName,
    birthDate,
    birthTime,
    sex,
    gestationalWeeks,
    gestationalDays,
    colorValue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Child &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.birthDate == this.birthDate &&
          other.birthTime == this.birthTime &&
          other.sex == this.sex &&
          other.gestationalWeeks == this.gestationalWeeks &&
          other.gestationalDays == this.gestationalDays &&
          other.colorValue == this.colorValue);
}

class ChildrenCompanion extends UpdateCompanion<Child> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<DateTime> birthDate;
  final Value<String?> birthTime;
  final Value<String?> sex;
  final Value<int?> gestationalWeeks;
  final Value<int?> gestationalDays;
  final Value<int> colorValue;
  final Value<int> rowid;
  const ChildrenCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.birthTime = const Value.absent(),
    this.sex = const Value.absent(),
    this.gestationalWeeks = const Value.absent(),
    this.gestationalDays = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChildrenCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String firstName,
    this.lastName = const Value.absent(),
    required DateTime birthDate,
    this.birthTime = const Value.absent(),
    this.sex = const Value.absent(),
    this.gestationalWeeks = const Value.absent(),
    this.gestationalDays = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       firstName = Value(firstName),
       birthDate = Value(birthDate);
  static Insertable<Child> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<DateTime>? birthDate,
    Expression<String>? birthTime,
    Expression<String>? sex,
    Expression<int>? gestationalWeeks,
    Expression<int>? gestationalDays,
    Expression<int>? colorValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (birthDate != null) 'birth_date': birthDate,
      if (birthTime != null) 'birth_time': birthTime,
      if (sex != null) 'sex': sex,
      if (gestationalWeeks != null) 'gestational_weeks': gestationalWeeks,
      if (gestationalDays != null) 'gestational_days': gestationalDays,
      if (colorValue != null) 'color_value': colorValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChildrenCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<DateTime>? birthDate,
    Value<String?>? birthTime,
    Value<String?>? sex,
    Value<int?>? gestationalWeeks,
    Value<int?>? gestationalDays,
    Value<int>? colorValue,
    Value<int>? rowid,
  }) {
    return ChildrenCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      birthDate: birthDate ?? this.birthDate,
      birthTime: birthTime ?? this.birthTime,
      sex: sex ?? this.sex,
      gestationalWeeks: gestationalWeeks ?? this.gestationalWeeks,
      gestationalDays: gestationalDays ?? this.gestationalDays,
      colorValue: colorValue ?? this.colorValue,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (birthTime.present) {
      map['birth_time'] = Variable<String>(birthTime.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (gestationalWeeks.present) {
      map['gestational_weeks'] = Variable<int>(gestationalWeeks.value);
    }
    if (gestationalDays.present) {
      map['gestational_days'] = Variable<int>(gestationalDays.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChildrenCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthTime: $birthTime, ')
          ..write('sex: $sex, ')
          ..write('gestationalWeeks: $gestationalWeeks, ')
          ..write('gestationalDays: $gestationalDays, ')
          ..write('colorValue: $colorValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExaminationsTable extends Examinations with TableInfo<$ExaminationsTable, Examination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExaminationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedDateMeta = const VerificationMeta('plannedDate');
  @override
  late final GeneratedColumn<DateTime> plannedDate = GeneratedColumn<DateTime>(
    'planned_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedTimeMeta = const VerificationMeta('plannedTime');
  @override
  late final GeneratedColumn<String> plannedTime = GeneratedColumn<String>(
    'planned_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performedDateMeta = const VerificationMeta('performedDate');
  @override
  late final GeneratedColumn<DateTime> performedDate = GeneratedColumn<DateTime>(
    'performed_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _declinedMeta = const VerificationMeta('declined');
  @override
  late final GeneratedColumn<bool> declined = GeneratedColumn<bool>(
    'declined',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("declined" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _practiceNameMeta = const VerificationMeta('practiceName');
  @override
  late final GeneratedColumn<String> practiceName = GeneratedColumn<String>(
    'practice_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noFindingsMeta = const VerificationMeta('noFindings');
  @override
  late final GeneratedColumn<bool> noFindings = GeneratedColumn<bool>(
    'no_findings',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("no_findings" IN (0, 1))'),
  );
  static const VerificationMeta _findingsTextMeta = const VerificationMeta('findingsText');
  @override
  late final GeneratedColumn<String> findingsText = GeneratedColumn<String>(
    'findings_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _measuresTextMeta = const VerificationMeta('measuresText');
  @override
  late final GeneratedColumn<String> measuresText = GeneratedColumn<String>(
    'measures_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relevantHistoryMeta = const VerificationMeta('relevantHistory');
  @override
  late final GeneratedColumn<String> relevantHistory = GeneratedColumn<String>(
    'relevant_history',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _developmentAgeAppropriateMeta = const VerificationMeta('developmentAgeAppropriate');
  @override
  late final GeneratedColumn<bool> developmentAgeAppropriate = GeneratedColumn<bool>(
    'development_age_appropriate',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("development_age_appropriate" IN (0, 1))'),
  );
  static const VerificationMeta _vaccinationCompleteMeta = const VerificationMeta('vaccinationComplete');
  @override
  late final GeneratedColumn<bool> vaccinationComplete = GeneratedColumn<bool>(
    'vaccination_complete',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("vaccination_complete" IN (0, 1))'),
  );
  static const VerificationMeta _missingVaccinationsMeta = const VerificationMeta('missingVaccinations');
  @override
  late final GeneratedColumn<String> missingVaccinations = GeneratedColumn<String>(
    'missing_vaccinations',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminKGivenMeta = const VerificationMeta('vitaminKGiven');
  @override
  late final GeneratedColumn<bool> vitaminKGiven = GeneratedColumn<bool>(
    'vitamin_k_given',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("vitamin_k_given" IN (0, 1))'),
  );
  static const VerificationMeta _remarksMeta = const VerificationMeta('remarks');
  @override
  late final GeneratedColumn<String> remarks = GeneratedColumn<String>(
    'remarks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextVaccinationDateMeta = const VerificationMeta('nextVaccinationDate');
  @override
  late final GeneratedColumn<DateTime> nextVaccinationDate = GeneratedColumn<DateTime>(
    'next_vaccination_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    examId,
    plannedDate,
    plannedTime,
    performedDate,
    declined,
    practiceName,
    noFindings,
    findingsText,
    measuresText,
    relevantHistory,
    developmentAgeAppropriate,
    vaccinationComplete,
    missingVaccinations,
    vitaminKGiven,
    remarks,
    nextVaccinationDate,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'examinations';
  @override
  VerificationContext validateIntegrity(Insertable<Examination> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(_examIdMeta, examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta));
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('planned_date')) {
      context.handle(_plannedDateMeta, plannedDate.isAcceptableOrUnknown(data['planned_date']!, _plannedDateMeta));
    }
    if (data.containsKey('planned_time')) {
      context.handle(_plannedTimeMeta, plannedTime.isAcceptableOrUnknown(data['planned_time']!, _plannedTimeMeta));
    }
    if (data.containsKey('performed_date')) {
      context.handle(
        _performedDateMeta,
        performedDate.isAcceptableOrUnknown(data['performed_date']!, _performedDateMeta),
      );
    }
    if (data.containsKey('declined')) {
      context.handle(_declinedMeta, declined.isAcceptableOrUnknown(data['declined']!, _declinedMeta));
    }
    if (data.containsKey('practice_name')) {
      context.handle(_practiceNameMeta, practiceName.isAcceptableOrUnknown(data['practice_name']!, _practiceNameMeta));
    }
    if (data.containsKey('no_findings')) {
      context.handle(_noFindingsMeta, noFindings.isAcceptableOrUnknown(data['no_findings']!, _noFindingsMeta));
    }
    if (data.containsKey('findings_text')) {
      context.handle(_findingsTextMeta, findingsText.isAcceptableOrUnknown(data['findings_text']!, _findingsTextMeta));
    }
    if (data.containsKey('measures_text')) {
      context.handle(_measuresTextMeta, measuresText.isAcceptableOrUnknown(data['measures_text']!, _measuresTextMeta));
    }
    if (data.containsKey('relevant_history')) {
      context.handle(
        _relevantHistoryMeta,
        relevantHistory.isAcceptableOrUnknown(data['relevant_history']!, _relevantHistoryMeta),
      );
    }
    if (data.containsKey('development_age_appropriate')) {
      context.handle(
        _developmentAgeAppropriateMeta,
        developmentAgeAppropriate.isAcceptableOrUnknown(
          data['development_age_appropriate']!,
          _developmentAgeAppropriateMeta,
        ),
      );
    }
    if (data.containsKey('vaccination_complete')) {
      context.handle(
        _vaccinationCompleteMeta,
        vaccinationComplete.isAcceptableOrUnknown(data['vaccination_complete']!, _vaccinationCompleteMeta),
      );
    }
    if (data.containsKey('missing_vaccinations')) {
      context.handle(
        _missingVaccinationsMeta,
        missingVaccinations.isAcceptableOrUnknown(data['missing_vaccinations']!, _missingVaccinationsMeta),
      );
    }
    if (data.containsKey('vitamin_k_given')) {
      context.handle(
        _vitaminKGivenMeta,
        vitaminKGiven.isAcceptableOrUnknown(data['vitamin_k_given']!, _vitaminKGivenMeta),
      );
    }
    if (data.containsKey('remarks')) {
      context.handle(_remarksMeta, remarks.isAcceptableOrUnknown(data['remarks']!, _remarksMeta));
    }
    if (data.containsKey('next_vaccination_date')) {
      context.handle(
        _nextVaccinationDateMeta,
        nextVaccinationDate.isAcceptableOrUnknown(data['next_vaccination_date']!, _nextVaccinationDateMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Examination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Examination(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      examId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}exam_id'])!,
      plannedDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}planned_date']),
      plannedTime: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}planned_time']),
      performedDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}performed_date']),
      declined: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}declined'])!,
      practiceName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}practice_name']),
      noFindings: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}no_findings']),
      findingsText: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}findings_text']),
      measuresText: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}measures_text']),
      relevantHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relevant_history'],
      ),
      developmentAgeAppropriate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}development_age_appropriate'],
      ),
      vaccinationComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vaccination_complete'],
      ),
      missingVaccinations: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}missing_vaccinations'],
      ),
      vitaminKGiven: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}vitamin_k_given']),
      remarks: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}remarks']),
      nextVaccinationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_vaccination_date'],
      ),
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
    );
  }

  @override
  $ExaminationsTable createAlias(String alias) {
    return $ExaminationsTable(attachedDatabase, alias);
  }
}

class Examination extends DataClass implements Insertable<Examination> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;

  /// ID aus `exam_catalog.dart`, z. B. `U4`.
  final String examId;
  final DateTime? plannedDate;
  final String? plannedTime;
  final DateTime? performedDate;
  final bool declined;
  final String? practiceName;

  /// Gesamtergebnis: `true` = „keine Auffälligkeiten“ angekreuzt.
  final bool? noFindings;
  final String? findingsText;
  final String? measuresText;
  final String? relevantHistory;
  final bool? developmentAgeAppropriate;
  final bool? vaccinationComplete;
  final String? missingVaccinations;
  final bool? vitaminKGiven;
  final String? remarks;
  final DateTime? nextVaccinationDate;

  /// `manual` oder `scan`
  final String source;
  const Examination({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    required this.examId,
    this.plannedDate,
    this.plannedTime,
    this.performedDate,
    required this.declined,
    this.practiceName,
    this.noFindings,
    this.findingsText,
    this.measuresText,
    this.relevantHistory,
    this.developmentAgeAppropriate,
    this.vaccinationComplete,
    this.missingVaccinations,
    this.vitaminKGiven,
    this.remarks,
    this.nextVaccinationDate,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    map['exam_id'] = Variable<String>(examId);
    if (!nullToAbsent || plannedDate != null) {
      map['planned_date'] = Variable<DateTime>(plannedDate);
    }
    if (!nullToAbsent || plannedTime != null) {
      map['planned_time'] = Variable<String>(plannedTime);
    }
    if (!nullToAbsent || performedDate != null) {
      map['performed_date'] = Variable<DateTime>(performedDate);
    }
    map['declined'] = Variable<bool>(declined);
    if (!nullToAbsent || practiceName != null) {
      map['practice_name'] = Variable<String>(practiceName);
    }
    if (!nullToAbsent || noFindings != null) {
      map['no_findings'] = Variable<bool>(noFindings);
    }
    if (!nullToAbsent || findingsText != null) {
      map['findings_text'] = Variable<String>(findingsText);
    }
    if (!nullToAbsent || measuresText != null) {
      map['measures_text'] = Variable<String>(measuresText);
    }
    if (!nullToAbsent || relevantHistory != null) {
      map['relevant_history'] = Variable<String>(relevantHistory);
    }
    if (!nullToAbsent || developmentAgeAppropriate != null) {
      map['development_age_appropriate'] = Variable<bool>(developmentAgeAppropriate);
    }
    if (!nullToAbsent || vaccinationComplete != null) {
      map['vaccination_complete'] = Variable<bool>(vaccinationComplete);
    }
    if (!nullToAbsent || missingVaccinations != null) {
      map['missing_vaccinations'] = Variable<String>(missingVaccinations);
    }
    if (!nullToAbsent || vitaminKGiven != null) {
      map['vitamin_k_given'] = Variable<bool>(vitaminKGiven);
    }
    if (!nullToAbsent || remarks != null) {
      map['remarks'] = Variable<String>(remarks);
    }
    if (!nullToAbsent || nextVaccinationDate != null) {
      map['next_vaccination_date'] = Variable<DateTime>(nextVaccinationDate);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  ExaminationsCompanion toCompanion(bool nullToAbsent) {
    return ExaminationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      examId: Value(examId),
      plannedDate: plannedDate == null && nullToAbsent ? const Value.absent() : Value(plannedDate),
      plannedTime: plannedTime == null && nullToAbsent ? const Value.absent() : Value(plannedTime),
      performedDate: performedDate == null && nullToAbsent ? const Value.absent() : Value(performedDate),
      declined: Value(declined),
      practiceName: practiceName == null && nullToAbsent ? const Value.absent() : Value(practiceName),
      noFindings: noFindings == null && nullToAbsent ? const Value.absent() : Value(noFindings),
      findingsText: findingsText == null && nullToAbsent ? const Value.absent() : Value(findingsText),
      measuresText: measuresText == null && nullToAbsent ? const Value.absent() : Value(measuresText),
      relevantHistory: relevantHistory == null && nullToAbsent ? const Value.absent() : Value(relevantHistory),
      developmentAgeAppropriate: developmentAgeAppropriate == null && nullToAbsent
          ? const Value.absent()
          : Value(developmentAgeAppropriate),
      vaccinationComplete: vaccinationComplete == null && nullToAbsent
          ? const Value.absent()
          : Value(vaccinationComplete),
      missingVaccinations: missingVaccinations == null && nullToAbsent
          ? const Value.absent()
          : Value(missingVaccinations),
      vitaminKGiven: vitaminKGiven == null && nullToAbsent ? const Value.absent() : Value(vitaminKGiven),
      remarks: remarks == null && nullToAbsent ? const Value.absent() : Value(remarks),
      nextVaccinationDate: nextVaccinationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextVaccinationDate),
      source: Value(source),
    );
  }

  factory Examination.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Examination(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      examId: serializer.fromJson<String>(json['examId']),
      plannedDate: serializer.fromJson<DateTime?>(json['plannedDate']),
      plannedTime: serializer.fromJson<String?>(json['plannedTime']),
      performedDate: serializer.fromJson<DateTime?>(json['performedDate']),
      declined: serializer.fromJson<bool>(json['declined']),
      practiceName: serializer.fromJson<String?>(json['practiceName']),
      noFindings: serializer.fromJson<bool?>(json['noFindings']),
      findingsText: serializer.fromJson<String?>(json['findingsText']),
      measuresText: serializer.fromJson<String?>(json['measuresText']),
      relevantHistory: serializer.fromJson<String?>(json['relevantHistory']),
      developmentAgeAppropriate: serializer.fromJson<bool?>(json['developmentAgeAppropriate']),
      vaccinationComplete: serializer.fromJson<bool?>(json['vaccinationComplete']),
      missingVaccinations: serializer.fromJson<String?>(json['missingVaccinations']),
      vitaminKGiven: serializer.fromJson<bool?>(json['vitaminKGiven']),
      remarks: serializer.fromJson<String?>(json['remarks']),
      nextVaccinationDate: serializer.fromJson<DateTime?>(json['nextVaccinationDate']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'examId': serializer.toJson<String>(examId),
      'plannedDate': serializer.toJson<DateTime?>(plannedDate),
      'plannedTime': serializer.toJson<String?>(plannedTime),
      'performedDate': serializer.toJson<DateTime?>(performedDate),
      'declined': serializer.toJson<bool>(declined),
      'practiceName': serializer.toJson<String?>(practiceName),
      'noFindings': serializer.toJson<bool?>(noFindings),
      'findingsText': serializer.toJson<String?>(findingsText),
      'measuresText': serializer.toJson<String?>(measuresText),
      'relevantHistory': serializer.toJson<String?>(relevantHistory),
      'developmentAgeAppropriate': serializer.toJson<bool?>(developmentAgeAppropriate),
      'vaccinationComplete': serializer.toJson<bool?>(vaccinationComplete),
      'missingVaccinations': serializer.toJson<String?>(missingVaccinations),
      'vitaminKGiven': serializer.toJson<bool?>(vitaminKGiven),
      'remarks': serializer.toJson<String?>(remarks),
      'nextVaccinationDate': serializer.toJson<DateTime?>(nextVaccinationDate),
      'source': serializer.toJson<String>(source),
    };
  }

  Examination copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    String? examId,
    Value<DateTime?> plannedDate = const Value.absent(),
    Value<String?> plannedTime = const Value.absent(),
    Value<DateTime?> performedDate = const Value.absent(),
    bool? declined,
    Value<String?> practiceName = const Value.absent(),
    Value<bool?> noFindings = const Value.absent(),
    Value<String?> findingsText = const Value.absent(),
    Value<String?> measuresText = const Value.absent(),
    Value<String?> relevantHistory = const Value.absent(),
    Value<bool?> developmentAgeAppropriate = const Value.absent(),
    Value<bool?> vaccinationComplete = const Value.absent(),
    Value<String?> missingVaccinations = const Value.absent(),
    Value<bool?> vitaminKGiven = const Value.absent(),
    Value<String?> remarks = const Value.absent(),
    Value<DateTime?> nextVaccinationDate = const Value.absent(),
    String? source,
  }) => Examination(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    examId: examId ?? this.examId,
    plannedDate: plannedDate.present ? plannedDate.value : this.plannedDate,
    plannedTime: plannedTime.present ? plannedTime.value : this.plannedTime,
    performedDate: performedDate.present ? performedDate.value : this.performedDate,
    declined: declined ?? this.declined,
    practiceName: practiceName.present ? practiceName.value : this.practiceName,
    noFindings: noFindings.present ? noFindings.value : this.noFindings,
    findingsText: findingsText.present ? findingsText.value : this.findingsText,
    measuresText: measuresText.present ? measuresText.value : this.measuresText,
    relevantHistory: relevantHistory.present ? relevantHistory.value : this.relevantHistory,
    developmentAgeAppropriate: developmentAgeAppropriate.present
        ? developmentAgeAppropriate.value
        : this.developmentAgeAppropriate,
    vaccinationComplete: vaccinationComplete.present ? vaccinationComplete.value : this.vaccinationComplete,
    missingVaccinations: missingVaccinations.present ? missingVaccinations.value : this.missingVaccinations,
    vitaminKGiven: vitaminKGiven.present ? vitaminKGiven.value : this.vitaminKGiven,
    remarks: remarks.present ? remarks.value : this.remarks,
    nextVaccinationDate: nextVaccinationDate.present ? nextVaccinationDate.value : this.nextVaccinationDate,
    source: source ?? this.source,
  );
  Examination copyWithCompanion(ExaminationsCompanion data) {
    return Examination(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      examId: data.examId.present ? data.examId.value : this.examId,
      plannedDate: data.plannedDate.present ? data.plannedDate.value : this.plannedDate,
      plannedTime: data.plannedTime.present ? data.plannedTime.value : this.plannedTime,
      performedDate: data.performedDate.present ? data.performedDate.value : this.performedDate,
      declined: data.declined.present ? data.declined.value : this.declined,
      practiceName: data.practiceName.present ? data.practiceName.value : this.practiceName,
      noFindings: data.noFindings.present ? data.noFindings.value : this.noFindings,
      findingsText: data.findingsText.present ? data.findingsText.value : this.findingsText,
      measuresText: data.measuresText.present ? data.measuresText.value : this.measuresText,
      relevantHistory: data.relevantHistory.present ? data.relevantHistory.value : this.relevantHistory,
      developmentAgeAppropriate: data.developmentAgeAppropriate.present
          ? data.developmentAgeAppropriate.value
          : this.developmentAgeAppropriate,
      vaccinationComplete: data.vaccinationComplete.present ? data.vaccinationComplete.value : this.vaccinationComplete,
      missingVaccinations: data.missingVaccinations.present ? data.missingVaccinations.value : this.missingVaccinations,
      vitaminKGiven: data.vitaminKGiven.present ? data.vitaminKGiven.value : this.vitaminKGiven,
      remarks: data.remarks.present ? data.remarks.value : this.remarks,
      nextVaccinationDate: data.nextVaccinationDate.present ? data.nextVaccinationDate.value : this.nextVaccinationDate,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Examination(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examId: $examId, ')
          ..write('plannedDate: $plannedDate, ')
          ..write('plannedTime: $plannedTime, ')
          ..write('performedDate: $performedDate, ')
          ..write('declined: $declined, ')
          ..write('practiceName: $practiceName, ')
          ..write('noFindings: $noFindings, ')
          ..write('findingsText: $findingsText, ')
          ..write('measuresText: $measuresText, ')
          ..write('relevantHistory: $relevantHistory, ')
          ..write('developmentAgeAppropriate: $developmentAgeAppropriate, ')
          ..write('vaccinationComplete: $vaccinationComplete, ')
          ..write('missingVaccinations: $missingVaccinations, ')
          ..write('vitaminKGiven: $vitaminKGiven, ')
          ..write('remarks: $remarks, ')
          ..write('nextVaccinationDate: $nextVaccinationDate, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    examId,
    plannedDate,
    plannedTime,
    performedDate,
    declined,
    practiceName,
    noFindings,
    findingsText,
    measuresText,
    relevantHistory,
    developmentAgeAppropriate,
    vaccinationComplete,
    missingVaccinations,
    vitaminKGiven,
    remarks,
    nextVaccinationDate,
    source,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Examination &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.examId == this.examId &&
          other.plannedDate == this.plannedDate &&
          other.plannedTime == this.plannedTime &&
          other.performedDate == this.performedDate &&
          other.declined == this.declined &&
          other.practiceName == this.practiceName &&
          other.noFindings == this.noFindings &&
          other.findingsText == this.findingsText &&
          other.measuresText == this.measuresText &&
          other.relevantHistory == this.relevantHistory &&
          other.developmentAgeAppropriate == this.developmentAgeAppropriate &&
          other.vaccinationComplete == this.vaccinationComplete &&
          other.missingVaccinations == this.missingVaccinations &&
          other.vitaminKGiven == this.vitaminKGiven &&
          other.remarks == this.remarks &&
          other.nextVaccinationDate == this.nextVaccinationDate &&
          other.source == this.source);
}

class ExaminationsCompanion extends UpdateCompanion<Examination> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<String> examId;
  final Value<DateTime?> plannedDate;
  final Value<String?> plannedTime;
  final Value<DateTime?> performedDate;
  final Value<bool> declined;
  final Value<String?> practiceName;
  final Value<bool?> noFindings;
  final Value<String?> findingsText;
  final Value<String?> measuresText;
  final Value<String?> relevantHistory;
  final Value<bool?> developmentAgeAppropriate;
  final Value<bool?> vaccinationComplete;
  final Value<String?> missingVaccinations;
  final Value<bool?> vitaminKGiven;
  final Value<String?> remarks;
  final Value<DateTime?> nextVaccinationDate;
  final Value<String> source;
  final Value<int> rowid;
  const ExaminationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.examId = const Value.absent(),
    this.plannedDate = const Value.absent(),
    this.plannedTime = const Value.absent(),
    this.performedDate = const Value.absent(),
    this.declined = const Value.absent(),
    this.practiceName = const Value.absent(),
    this.noFindings = const Value.absent(),
    this.findingsText = const Value.absent(),
    this.measuresText = const Value.absent(),
    this.relevantHistory = const Value.absent(),
    this.developmentAgeAppropriate = const Value.absent(),
    this.vaccinationComplete = const Value.absent(),
    this.missingVaccinations = const Value.absent(),
    this.vitaminKGiven = const Value.absent(),
    this.remarks = const Value.absent(),
    this.nextVaccinationDate = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExaminationsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    required String examId,
    this.plannedDate = const Value.absent(),
    this.plannedTime = const Value.absent(),
    this.performedDate = const Value.absent(),
    this.declined = const Value.absent(),
    this.practiceName = const Value.absent(),
    this.noFindings = const Value.absent(),
    this.findingsText = const Value.absent(),
    this.measuresText = const Value.absent(),
    this.relevantHistory = const Value.absent(),
    this.developmentAgeAppropriate = const Value.absent(),
    this.vaccinationComplete = const Value.absent(),
    this.missingVaccinations = const Value.absent(),
    this.vitaminKGiven = const Value.absent(),
    this.remarks = const Value.absent(),
    this.nextVaccinationDate = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       examId = Value(examId);
  static Insertable<Examination> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<String>? examId,
    Expression<DateTime>? plannedDate,
    Expression<String>? plannedTime,
    Expression<DateTime>? performedDate,
    Expression<bool>? declined,
    Expression<String>? practiceName,
    Expression<bool>? noFindings,
    Expression<String>? findingsText,
    Expression<String>? measuresText,
    Expression<String>? relevantHistory,
    Expression<bool>? developmentAgeAppropriate,
    Expression<bool>? vaccinationComplete,
    Expression<String>? missingVaccinations,
    Expression<bool>? vitaminKGiven,
    Expression<String>? remarks,
    Expression<DateTime>? nextVaccinationDate,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (examId != null) 'exam_id': examId,
      if (plannedDate != null) 'planned_date': plannedDate,
      if (plannedTime != null) 'planned_time': plannedTime,
      if (performedDate != null) 'performed_date': performedDate,
      if (declined != null) 'declined': declined,
      if (practiceName != null) 'practice_name': practiceName,
      if (noFindings != null) 'no_findings': noFindings,
      if (findingsText != null) 'findings_text': findingsText,
      if (measuresText != null) 'measures_text': measuresText,
      if (relevantHistory != null) 'relevant_history': relevantHistory,
      if (developmentAgeAppropriate != null) 'development_age_appropriate': developmentAgeAppropriate,
      if (vaccinationComplete != null) 'vaccination_complete': vaccinationComplete,
      if (missingVaccinations != null) 'missing_vaccinations': missingVaccinations,
      if (vitaminKGiven != null) 'vitamin_k_given': vitaminKGiven,
      if (remarks != null) 'remarks': remarks,
      if (nextVaccinationDate != null) 'next_vaccination_date': nextVaccinationDate,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExaminationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<String>? examId,
    Value<DateTime?>? plannedDate,
    Value<String?>? plannedTime,
    Value<DateTime?>? performedDate,
    Value<bool>? declined,
    Value<String?>? practiceName,
    Value<bool?>? noFindings,
    Value<String?>? findingsText,
    Value<String?>? measuresText,
    Value<String?>? relevantHistory,
    Value<bool?>? developmentAgeAppropriate,
    Value<bool?>? vaccinationComplete,
    Value<String?>? missingVaccinations,
    Value<bool?>? vitaminKGiven,
    Value<String?>? remarks,
    Value<DateTime?>? nextVaccinationDate,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return ExaminationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      examId: examId ?? this.examId,
      plannedDate: plannedDate ?? this.plannedDate,
      plannedTime: plannedTime ?? this.plannedTime,
      performedDate: performedDate ?? this.performedDate,
      declined: declined ?? this.declined,
      practiceName: practiceName ?? this.practiceName,
      noFindings: noFindings ?? this.noFindings,
      findingsText: findingsText ?? this.findingsText,
      measuresText: measuresText ?? this.measuresText,
      relevantHistory: relevantHistory ?? this.relevantHistory,
      developmentAgeAppropriate: developmentAgeAppropriate ?? this.developmentAgeAppropriate,
      vaccinationComplete: vaccinationComplete ?? this.vaccinationComplete,
      missingVaccinations: missingVaccinations ?? this.missingVaccinations,
      vitaminKGiven: vitaminKGiven ?? this.vitaminKGiven,
      remarks: remarks ?? this.remarks,
      nextVaccinationDate: nextVaccinationDate ?? this.nextVaccinationDate,
      source: source ?? this.source,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (plannedDate.present) {
      map['planned_date'] = Variable<DateTime>(plannedDate.value);
    }
    if (plannedTime.present) {
      map['planned_time'] = Variable<String>(plannedTime.value);
    }
    if (performedDate.present) {
      map['performed_date'] = Variable<DateTime>(performedDate.value);
    }
    if (declined.present) {
      map['declined'] = Variable<bool>(declined.value);
    }
    if (practiceName.present) {
      map['practice_name'] = Variable<String>(practiceName.value);
    }
    if (noFindings.present) {
      map['no_findings'] = Variable<bool>(noFindings.value);
    }
    if (findingsText.present) {
      map['findings_text'] = Variable<String>(findingsText.value);
    }
    if (measuresText.present) {
      map['measures_text'] = Variable<String>(measuresText.value);
    }
    if (relevantHistory.present) {
      map['relevant_history'] = Variable<String>(relevantHistory.value);
    }
    if (developmentAgeAppropriate.present) {
      map['development_age_appropriate'] = Variable<bool>(developmentAgeAppropriate.value);
    }
    if (vaccinationComplete.present) {
      map['vaccination_complete'] = Variable<bool>(vaccinationComplete.value);
    }
    if (missingVaccinations.present) {
      map['missing_vaccinations'] = Variable<String>(missingVaccinations.value);
    }
    if (vitaminKGiven.present) {
      map['vitamin_k_given'] = Variable<bool>(vitaminKGiven.value);
    }
    if (remarks.present) {
      map['remarks'] = Variable<String>(remarks.value);
    }
    if (nextVaccinationDate.present) {
      map['next_vaccination_date'] = Variable<DateTime>(nextVaccinationDate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExaminationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examId: $examId, ')
          ..write('plannedDate: $plannedDate, ')
          ..write('plannedTime: $plannedTime, ')
          ..write('performedDate: $performedDate, ')
          ..write('declined: $declined, ')
          ..write('practiceName: $practiceName, ')
          ..write('noFindings: $noFindings, ')
          ..write('findingsText: $findingsText, ')
          ..write('measuresText: $measuresText, ')
          ..write('relevantHistory: $relevantHistory, ')
          ..write('developmentAgeAppropriate: $developmentAgeAppropriate, ')
          ..write('vaccinationComplete: $vaccinationComplete, ')
          ..write('missingVaccinations: $missingVaccinations, ')
          ..write('vitaminKGiven: $vitaminKGiven, ')
          ..write('remarks: $remarks, ')
          ..write('nextVaccinationDate: $nextVaccinationDate, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FindingsTable extends Findings with TableInfo<$FindingsTable, Finding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FindingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examinationIdMeta = const VerificationMeta('examinationId');
  @override
  late final GeneratedColumn<String> examinationId = GeneratedColumn<String>(
    'examination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES examinations (id)'),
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
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, deletedAt, examinationId, itemId, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'findings';
  @override
  VerificationContext validateIntegrity(Insertable<Finding> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('examination_id')) {
      context.handle(
        _examinationIdMeta,
        examinationId.isAcceptableOrUnknown(data['examination_id']!, _examinationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examinationIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta, itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Finding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Finding(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      examinationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}examination_id'])!,
      itemId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}item_id'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $FindingsTable createAlias(String alias) {
    return $FindingsTable(attachedDatabase, alias);
  }
}

class Finding extends DataClass implements Insertable<Finding> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String examinationId;

  /// Item-ID aus `form_catalog.dart`.
  final String itemId;

  /// JSON-kodierter Wert (bool, String, num).
  final String value;
  const Finding({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.examinationId,
    required this.itemId,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['examination_id'] = Variable<String>(examinationId);
    map['item_id'] = Variable<String>(itemId);
    map['value'] = Variable<String>(value);
    return map;
  }

  FindingsCompanion toCompanion(bool nullToAbsent) {
    return FindingsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      examinationId: Value(examinationId),
      itemId: Value(itemId),
      value: Value(value),
    );
  }

  factory Finding.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Finding(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      examinationId: serializer.fromJson<String>(json['examinationId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'examinationId': serializer.toJson<String>(examinationId),
      'itemId': serializer.toJson<String>(itemId),
      'value': serializer.toJson<String>(value),
    };
  }

  Finding copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? examinationId,
    String? itemId,
    String? value,
  }) => Finding(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    examinationId: examinationId ?? this.examinationId,
    itemId: itemId ?? this.itemId,
    value: value ?? this.value,
  );
  Finding copyWithCompanion(FindingsCompanion data) {
    return Finding(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      examinationId: data.examinationId.present ? data.examinationId.value : this.examinationId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Finding(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('examinationId: $examinationId, ')
          ..write('itemId: $itemId, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, examinationId, itemId, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Finding &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.examinationId == this.examinationId &&
          other.itemId == this.itemId &&
          other.value == this.value);
}

class FindingsCompanion extends UpdateCompanion<Finding> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> examinationId;
  final Value<String> itemId;
  final Value<String> value;
  final Value<int> rowid;
  const FindingsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.examinationId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FindingsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String examinationId,
    required String itemId,
    required String value,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       examinationId = Value(examinationId),
       itemId = Value(itemId),
       value = Value(value);
  static Insertable<Finding> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? examinationId,
    Expression<String>? itemId,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (examinationId != null) 'examination_id': examinationId,
      if (itemId != null) 'item_id': itemId,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FindingsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? examinationId,
    Value<String>? itemId,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return FindingsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      examinationId: examinationId ?? this.examinationId,
      itemId: itemId ?? this.itemId,
      value: value ?? this.value,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (examinationId.present) {
      map['examination_id'] = Variable<String>(examinationId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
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
    return (StringBuffer('FindingsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('examinationId: $examinationId, ')
          ..write('itemId: $itemId, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements with TableInfo<$MeasurementsTable, Measurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _examinationIdMeta = const VerificationMeta('examinationId');
  @override
  late final GeneratedColumn<String> examinationId = GeneratedColumn<String>(
    'examination_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES examinations (id)'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightGMeta = const VerificationMeta('weightG');
  @override
  late final GeneratedColumn<int> weightG = GeneratedColumn<int>(
    'weight_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMmMeta = const VerificationMeta('lengthMm');
  @override
  late final GeneratedColumn<int> lengthMm = GeneratedColumn<int>(
    'length_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _headMmMeta = const VerificationMeta('headMm');
  @override
  late final GeneratedColumn<int> headMm = GeneratedColumn<int>(
    'head_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    examinationId,
    date,
    weightG,
    lengthMm,
    headMm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(Insertable<Measurement> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('examination_id')) {
      context.handle(
        _examinationIdMeta,
        examinationId.isAcceptableOrUnknown(data['examination_id']!, _examinationIdMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_g')) {
      context.handle(_weightGMeta, weightG.isAcceptableOrUnknown(data['weight_g']!, _weightGMeta));
    }
    if (data.containsKey('length_mm')) {
      context.handle(_lengthMmMeta, lengthMm.isAcceptableOrUnknown(data['length_mm']!, _lengthMmMeta));
    }
    if (data.containsKey('head_mm')) {
      context.handle(_headMmMeta, headMm.isAcceptableOrUnknown(data['head_mm']!, _headMmMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Measurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Measurement(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      examinationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}examination_id']),
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      weightG: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}weight_g']),
      lengthMm: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}length_mm']),
      headMm: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}head_mm']),
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class Measurement extends DataClass implements Insertable<Measurement> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final String? examinationId;
  final DateTime date;

  /// Ganzzahlige Einheiten vermeiden Rundungsfehler.
  final int? weightG;
  final int? lengthMm;
  final int? headMm;
  const Measurement({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    this.examinationId,
    required this.date,
    this.weightG,
    this.lengthMm,
    this.headMm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    if (!nullToAbsent || examinationId != null) {
      map['examination_id'] = Variable<String>(examinationId);
    }
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || weightG != null) {
      map['weight_g'] = Variable<int>(weightG);
    }
    if (!nullToAbsent || lengthMm != null) {
      map['length_mm'] = Variable<int>(lengthMm);
    }
    if (!nullToAbsent || headMm != null) {
      map['head_mm'] = Variable<int>(headMm);
    }
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      examinationId: examinationId == null && nullToAbsent ? const Value.absent() : Value(examinationId),
      date: Value(date),
      weightG: weightG == null && nullToAbsent ? const Value.absent() : Value(weightG),
      lengthMm: lengthMm == null && nullToAbsent ? const Value.absent() : Value(lengthMm),
      headMm: headMm == null && nullToAbsent ? const Value.absent() : Value(headMm),
    );
  }

  factory Measurement.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Measurement(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      examinationId: serializer.fromJson<String?>(json['examinationId']),
      date: serializer.fromJson<DateTime>(json['date']),
      weightG: serializer.fromJson<int?>(json['weightG']),
      lengthMm: serializer.fromJson<int?>(json['lengthMm']),
      headMm: serializer.fromJson<int?>(json['headMm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'examinationId': serializer.toJson<String?>(examinationId),
      'date': serializer.toJson<DateTime>(date),
      'weightG': serializer.toJson<int?>(weightG),
      'lengthMm': serializer.toJson<int?>(lengthMm),
      'headMm': serializer.toJson<int?>(headMm),
    };
  }

  Measurement copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    Value<String?> examinationId = const Value.absent(),
    DateTime? date,
    Value<int?> weightG = const Value.absent(),
    Value<int?> lengthMm = const Value.absent(),
    Value<int?> headMm = const Value.absent(),
  }) => Measurement(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    examinationId: examinationId.present ? examinationId.value : this.examinationId,
    date: date ?? this.date,
    weightG: weightG.present ? weightG.value : this.weightG,
    lengthMm: lengthMm.present ? lengthMm.value : this.lengthMm,
    headMm: headMm.present ? headMm.value : this.headMm,
  );
  Measurement copyWithCompanion(MeasurementsCompanion data) {
    return Measurement(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      examinationId: data.examinationId.present ? data.examinationId.value : this.examinationId,
      date: data.date.present ? data.date.value : this.date,
      weightG: data.weightG.present ? data.weightG.value : this.weightG,
      lengthMm: data.lengthMm.present ? data.lengthMm.value : this.lengthMm,
      headMm: data.headMm.present ? data.headMm.value : this.headMm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Measurement(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examinationId: $examinationId, ')
          ..write('date: $date, ')
          ..write('weightG: $weightG, ')
          ..write('lengthMm: $lengthMm, ')
          ..write('headMm: $headMm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deletedAt, childId, examinationId, date, weightG, lengthMm, headMm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Measurement &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.examinationId == this.examinationId &&
          other.date == this.date &&
          other.weightG == this.weightG &&
          other.lengthMm == this.lengthMm &&
          other.headMm == this.headMm);
}

class MeasurementsCompanion extends UpdateCompanion<Measurement> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<String?> examinationId;
  final Value<DateTime> date;
  final Value<int?> weightG;
  final Value<int?> lengthMm;
  final Value<int?> headMm;
  final Value<int> rowid;
  const MeasurementsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.examinationId = const Value.absent(),
    this.date = const Value.absent(),
    this.weightG = const Value.absent(),
    this.lengthMm = const Value.absent(),
    this.headMm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    this.examinationId = const Value.absent(),
    required DateTime date,
    this.weightG = const Value.absent(),
    this.lengthMm = const Value.absent(),
    this.headMm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       date = Value(date);
  static Insertable<Measurement> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<String>? examinationId,
    Expression<DateTime>? date,
    Expression<int>? weightG,
    Expression<int>? lengthMm,
    Expression<int>? headMm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (examinationId != null) 'examination_id': examinationId,
      if (date != null) 'date': date,
      if (weightG != null) 'weight_g': weightG,
      if (lengthMm != null) 'length_mm': lengthMm,
      if (headMm != null) 'head_mm': headMm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<String?>? examinationId,
    Value<DateTime>? date,
    Value<int?>? weightG,
    Value<int?>? lengthMm,
    Value<int?>? headMm,
    Value<int>? rowid,
  }) {
    return MeasurementsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      examinationId: examinationId ?? this.examinationId,
      date: date ?? this.date,
      weightG: weightG ?? this.weightG,
      lengthMm: lengthMm ?? this.lengthMm,
      headMm: headMm ?? this.headMm,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (examinationId.present) {
      map['examination_id'] = Variable<String>(examinationId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (weightG.present) {
      map['weight_g'] = Variable<int>(weightG.value);
    }
    if (lengthMm.present) {
      map['length_mm'] = Variable<int>(lengthMm.value);
    }
    if (headMm.present) {
      map['head_mm'] = Variable<int>(headMm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examinationId: $examinationId, ')
          ..write('date: $date, ')
          ..write('weightG: $weightG, ')
          ..write('lengthMm: $lengthMm, ')
          ..write('headMm: $headMm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _examinationIdMeta = const VerificationMeta('examinationId');
  @override
  late final GeneratedColumn<String> examinationId = GeneratedColumn<String>(
    'examination_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES examinations (id)'),
  );
  static const VerificationMeta _pageTypeMeta = const VerificationMeta('pageType');
  @override
  late final GeneratedColumn<String> pageType = GeneratedColumn<String>(
    'page_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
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
  static const VerificationMeta _ocrTextMeta = const VerificationMeta('ocrText');
  @override
  late final GeneratedColumn<String> ocrText = GeneratedColumn<String>(
    'ocr_text',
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
    childId,
    examinationId,
    pageType,
    fileName,
    sha256,
    ocrText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(Insertable<Attachment> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('examination_id')) {
      context.handle(
        _examinationIdMeta,
        examinationId.isAcceptableOrUnknown(data['examination_id']!, _examinationIdMeta),
      );
    }
    if (data.containsKey('page_type')) {
      context.handle(_pageTypeMeta, pageType.isAcceptableOrUnknown(data['page_type']!, _pageTypeMeta));
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta, fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta, sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('ocr_text')) {
      context.handle(_ocrTextMeta, ocrText.isAcceptableOrUnknown(data['ocr_text']!, _ocrTextMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      examinationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}examination_id']),
      pageType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}page_type']),
      fileName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      sha256: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}sha256'])!,
      ocrText: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ocr_text']),
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final String? examinationId;

  /// Erkannter Seitentyp, z. B. `U4/results`.
  final String? pageType;

  /// Relativer Pfad der verschlüsselten Bilddatei.
  final String fileName;
  final String sha256;
  final String? ocrText;
  const Attachment({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    this.examinationId,
    this.pageType,
    required this.fileName,
    required this.sha256,
    this.ocrText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    if (!nullToAbsent || examinationId != null) {
      map['examination_id'] = Variable<String>(examinationId);
    }
    if (!nullToAbsent || pageType != null) {
      map['page_type'] = Variable<String>(pageType);
    }
    map['file_name'] = Variable<String>(fileName);
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || ocrText != null) {
      map['ocr_text'] = Variable<String>(ocrText);
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      examinationId: examinationId == null && nullToAbsent ? const Value.absent() : Value(examinationId),
      pageType: pageType == null && nullToAbsent ? const Value.absent() : Value(pageType),
      fileName: Value(fileName),
      sha256: Value(sha256),
      ocrText: ocrText == null && nullToAbsent ? const Value.absent() : Value(ocrText),
    );
  }

  factory Attachment.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      examinationId: serializer.fromJson<String?>(json['examinationId']),
      pageType: serializer.fromJson<String?>(json['pageType']),
      fileName: serializer.fromJson<String>(json['fileName']),
      sha256: serializer.fromJson<String>(json['sha256']),
      ocrText: serializer.fromJson<String?>(json['ocrText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'examinationId': serializer.toJson<String?>(examinationId),
      'pageType': serializer.toJson<String?>(pageType),
      'fileName': serializer.toJson<String>(fileName),
      'sha256': serializer.toJson<String>(sha256),
      'ocrText': serializer.toJson<String?>(ocrText),
    };
  }

  Attachment copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    Value<String?> examinationId = const Value.absent(),
    Value<String?> pageType = const Value.absent(),
    String? fileName,
    String? sha256,
    Value<String?> ocrText = const Value.absent(),
  }) => Attachment(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    examinationId: examinationId.present ? examinationId.value : this.examinationId,
    pageType: pageType.present ? pageType.value : this.pageType,
    fileName: fileName ?? this.fileName,
    sha256: sha256 ?? this.sha256,
    ocrText: ocrText.present ? ocrText.value : this.ocrText,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      examinationId: data.examinationId.present ? data.examinationId.value : this.examinationId,
      pageType: data.pageType.present ? data.pageType.value : this.pageType,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      ocrText: data.ocrText.present ? data.ocrText.value : this.ocrText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examinationId: $examinationId, ')
          ..write('pageType: $pageType, ')
          ..write('fileName: $fileName, ')
          ..write('sha256: $sha256, ')
          ..write('ocrText: $ocrText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deletedAt, childId, examinationId, pageType, fileName, sha256, ocrText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.examinationId == this.examinationId &&
          other.pageType == this.pageType &&
          other.fileName == this.fileName &&
          other.sha256 == this.sha256 &&
          other.ocrText == this.ocrText);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<String?> examinationId;
  final Value<String?> pageType;
  final Value<String> fileName;
  final Value<String> sha256;
  final Value<String?> ocrText;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.examinationId = const Value.absent(),
    this.pageType = const Value.absent(),
    this.fileName = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.ocrText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    this.examinationId = const Value.absent(),
    this.pageType = const Value.absent(),
    required String fileName,
    required String sha256,
    this.ocrText = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       fileName = Value(fileName),
       sha256 = Value(sha256);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<String>? examinationId,
    Expression<String>? pageType,
    Expression<String>? fileName,
    Expression<String>? sha256,
    Expression<String>? ocrText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (examinationId != null) 'examination_id': examinationId,
      if (pageType != null) 'page_type': pageType,
      if (fileName != null) 'file_name': fileName,
      if (sha256 != null) 'sha256': sha256,
      if (ocrText != null) 'ocr_text': ocrText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<String?>? examinationId,
    Value<String?>? pageType,
    Value<String>? fileName,
    Value<String>? sha256,
    Value<String?>? ocrText,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      examinationId: examinationId ?? this.examinationId,
      pageType: pageType ?? this.pageType,
      fileName: fileName ?? this.fileName,
      sha256: sha256 ?? this.sha256,
      ocrText: ocrText ?? this.ocrText,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (examinationId.present) {
      map['examination_id'] = Variable<String>(examinationId.value);
    }
    if (pageType.present) {
      map['page_type'] = Variable<String>(pageType.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (ocrText.present) {
      map['ocr_text'] = Variable<String>(ocrText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examinationId: $examinationId, ')
          ..write('pageType: $pageType, ')
          ..write('fileName: $fileName, ')
          ..write('sha256: $sha256, ')
          ..write('ocrText: $ocrText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("done" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, deletedAt, childId, examId, body, done];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(Insertable<Note> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(_examIdMeta, examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta));
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('done')) {
      context.handle(_doneMeta, done.isAcceptableOrUnknown(data['done']!, _doneMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      examId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}exam_id']),
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      done: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}done'])!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final String? examId;
  final String body;
  final bool done;
  const Note({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    this.examId,
    required this.body,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    if (!nullToAbsent || examId != null) {
      map['exam_id'] = Variable<String>(examId);
    }
    map['body'] = Variable<String>(body);
    map['done'] = Variable<bool>(done);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      examId: examId == null && nullToAbsent ? const Value.absent() : Value(examId),
      body: Value(body),
      done: Value(done),
    );
  }

  factory Note.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      examId: serializer.fromJson<String?>(json['examId']),
      body: serializer.fromJson<String>(json['body']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'examId': serializer.toJson<String?>(examId),
      'body': serializer.toJson<String>(body),
      'done': serializer.toJson<bool>(done),
    };
  }

  Note copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    Value<String?> examId = const Value.absent(),
    String? body,
    bool? done,
  }) => Note(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    examId: examId.present ? examId.value : this.examId,
    body: body ?? this.body,
    done: done ?? this.done,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      examId: data.examId.present ? data.examId.value : this.examId,
      body: data.body.present ? data.body.value : this.body,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examId: $examId, ')
          ..write('body: $body, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, childId, examId, body, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.examId == this.examId &&
          other.body == this.body &&
          other.done == this.done);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<String?> examId;
  final Value<String> body;
  final Value<bool> done;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.examId = const Value.absent(),
    this.body = const Value.absent(),
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    this.examId = const Value.absent(),
    required String body,
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       body = Value(body);
  static Insertable<Note> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<String>? examId,
    Expression<String>? body,
    Expression<bool>? done,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (examId != null) 'exam_id': examId,
      if (body != null) 'body': body,
      if (done != null) 'done': done,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<String?>? examId,
    Value<String>? body,
    Value<bool>? done,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      examId: examId ?? this.examId,
      body: body ?? this.body,
      done: done ?? this.done,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('examId: $examId, ')
          ..write('body: $body, ')
          ..write('done: $done, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoolObservationsTable extends StoolObservations with TableInfo<$StoolObservationsTable, StoolObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoolObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta('colorIndex');
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta('comment');
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, deletedAt, childId, date, colorIndex, comment];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stool_observations';
  @override
  VerificationContext validateIntegrity(Insertable<StoolObservation> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(_colorIndexMeta, colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta));
    } else if (isInserting) {
      context.missing(_colorIndexMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(_commentMeta, comment.isAcceptableOrUnknown(data['comment']!, _commentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoolObservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoolObservation(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      colorIndex: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color_index'])!,
      comment: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}comment']),
    );
  }

  @override
  $StoolObservationsTable createAlias(String alias) {
    return $StoolObservationsTable(attachedDatabase, alias);
  }
}

class StoolObservation extends DataClass implements Insertable<StoolObservation> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final DateTime date;

  /// Feld der Stuhlfarbkarte 1–7 (5–7 = auffällig).
  final int colorIndex;
  final String? comment;
  const StoolObservation({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    required this.date,
    required this.colorIndex,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['color_index'] = Variable<int>(colorIndex);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  StoolObservationsCompanion toCompanion(bool nullToAbsent) {
    return StoolObservationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      date: Value(date),
      colorIndex: Value(colorIndex),
      comment: comment == null && nullToAbsent ? const Value.absent() : Value(comment),
    );
  }

  factory StoolObservation.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoolObservation(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  StoolObservation copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    DateTime? date,
    int? colorIndex,
    Value<String?> comment = const Value.absent(),
  }) => StoolObservation(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    colorIndex: colorIndex ?? this.colorIndex,
    comment: comment.present ? comment.value : this.comment,
  );
  StoolObservation copyWithCompanion(StoolObservationsCompanion data) {
    return StoolObservation(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      colorIndex: data.colorIndex.present ? data.colorIndex.value : this.colorIndex,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoolObservation(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, childId, date, colorIndex, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoolObservation &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.colorIndex == this.colorIndex &&
          other.comment == this.comment);
}

class StoolObservationsCompanion extends UpdateCompanion<StoolObservation> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<int> colorIndex;
  final Value<String?> comment;
  final Value<int> rowid;
  const StoolObservationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoolObservationsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    required DateTime date,
    required int colorIndex,
    this.comment = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       date = Value(date),
       colorIndex = Value(colorIndex);
  static Insertable<StoolObservation> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<int>? colorIndex,
    Expression<String>? comment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (colorIndex != null) 'color_index': colorIndex,
      if (comment != null) 'comment': comment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoolObservationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<int>? colorIndex,
    Value<String?>? comment,
    Value<int>? rowid,
  }) {
    return StoolObservationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      colorIndex: colorIndex ?? this.colorIndex,
      comment: comment ?? this.comment,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoolObservationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('comment: $comment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TeethTable extends Teeth with TableInfo<$TeethTable, Tooth> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeethTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _fdiMeta = const VerificationMeta('fdi');
  @override
  late final GeneratedColumn<int> fdi = GeneratedColumn<int>(
    'fdi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eruptedDateMeta = const VerificationMeta('eruptedDate');
  @override
  late final GeneratedColumn<DateTime> eruptedDate = GeneratedColumn<DateTime>(
    'erupted_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, deletedAt, childId, fdi, eruptedDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teeth';
  @override
  VerificationContext validateIntegrity(Insertable<Tooth> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('fdi')) {
      context.handle(_fdiMeta, fdi.isAcceptableOrUnknown(data['fdi']!, _fdiMeta));
    } else if (isInserting) {
      context.missing(_fdiMeta);
    }
    if (data.containsKey('erupted_date')) {
      context.handle(_eruptedDateMeta, eruptedDate.isAcceptableOrUnknown(data['erupted_date']!, _eruptedDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tooth map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tooth(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      fdi: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fdi'])!,
      eruptedDate: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}erupted_date']),
    );
  }

  @override
  $TeethTable createAlias(String alias) {
    return $TeethTable(attachedDatabase, alias);
  }
}

class Tooth extends DataClass implements Insertable<Tooth> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;

  /// FDI-Nummer der Milchzähne 51–85.
  final int fdi;
  final DateTime? eruptedDate;
  const Tooth({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    required this.fdi,
    this.eruptedDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    map['fdi'] = Variable<int>(fdi);
    if (!nullToAbsent || eruptedDate != null) {
      map['erupted_date'] = Variable<DateTime>(eruptedDate);
    }
    return map;
  }

  TeethCompanion toCompanion(bool nullToAbsent) {
    return TeethCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      fdi: Value(fdi),
      eruptedDate: eruptedDate == null && nullToAbsent ? const Value.absent() : Value(eruptedDate),
    );
  }

  factory Tooth.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tooth(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      fdi: serializer.fromJson<int>(json['fdi']),
      eruptedDate: serializer.fromJson<DateTime?>(json['eruptedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'fdi': serializer.toJson<int>(fdi),
      'eruptedDate': serializer.toJson<DateTime?>(eruptedDate),
    };
  }

  Tooth copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    int? fdi,
    Value<DateTime?> eruptedDate = const Value.absent(),
  }) => Tooth(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    fdi: fdi ?? this.fdi,
    eruptedDate: eruptedDate.present ? eruptedDate.value : this.eruptedDate,
  );
  Tooth copyWithCompanion(TeethCompanion data) {
    return Tooth(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      fdi: data.fdi.present ? data.fdi.value : this.fdi,
      eruptedDate: data.eruptedDate.present ? data.eruptedDate.value : this.eruptedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tooth(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('fdi: $fdi, ')
          ..write('eruptedDate: $eruptedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, childId, fdi, eruptedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tooth &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.fdi == this.fdi &&
          other.eruptedDate == this.eruptedDate);
}

class TeethCompanion extends UpdateCompanion<Tooth> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<int> fdi;
  final Value<DateTime?> eruptedDate;
  final Value<int> rowid;
  const TeethCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.fdi = const Value.absent(),
    this.eruptedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeethCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    required int fdi,
    this.eruptedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       fdi = Value(fdi);
  static Insertable<Tooth> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<int>? fdi,
    Expression<DateTime>? eruptedDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (fdi != null) 'fdi': fdi,
      if (eruptedDate != null) 'erupted_date': eruptedDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeethCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<int>? fdi,
    Value<DateTime?>? eruptedDate,
    Value<int>? rowid,
  }) {
    return TeethCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      fdi: fdi ?? this.fdi,
      eruptedDate: eruptedDate ?? this.eruptedDate,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (fdi.present) {
      map['fdi'] = Variable<int>(fdi.value);
    }
    if (eruptedDate.present) {
      map['erupted_date'] = Variable<DateTime>(eruptedDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeethCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('fdi: $fdi, ')
          ..write('eruptedDate: $eruptedDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaccinationsTable extends Vaccinations with TableInfo<$VaccinationsTable, Vaccination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaccinationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vaccineMeta = const VerificationMeta('vaccine');
  @override
  late final GeneratedColumn<String> vaccine = GeneratedColumn<String>(
    'vaccine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta('productName');
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batchNumberMeta = const VerificationMeta('batchNumber');
  @override
  late final GeneratedColumn<String> batchNumber = GeneratedColumn<String>(
    'batch_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _practiceNameMeta = const VerificationMeta('practiceName');
  @override
  late final GeneratedColumn<String> practiceName = GeneratedColumn<String>(
    'practice_name',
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    date,
    vaccine,
    productName,
    batchNumber,
    practiceName,
    note,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vaccinations';
  @override
  VerificationContext validateIntegrity(Insertable<Vaccination> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('vaccine')) {
      context.handle(_vaccineMeta, vaccine.isAcceptableOrUnknown(data['vaccine']!, _vaccineMeta));
    } else if (isInserting) {
      context.missing(_vaccineMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(_productNameMeta, productName.isAcceptableOrUnknown(data['product_name']!, _productNameMeta));
    }
    if (data.containsKey('batch_number')) {
      context.handle(_batchNumberMeta, batchNumber.isAcceptableOrUnknown(data['batch_number']!, _batchNumberMeta));
    }
    if (data.containsKey('practice_name')) {
      context.handle(_practiceNameMeta, practiceName.isAcceptableOrUnknown(data['practice_name']!, _practiceNameMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vaccination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vaccination(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      vaccine: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}vaccine'])!,
      productName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product_name']),
      batchNumber: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}batch_number']),
      practiceName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}practice_name']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
    );
  }

  @override
  $VaccinationsTable createAlias(String alias) {
    return $VaccinationsTable(attachedDatabase, alias);
  }
}

class Vaccination extends DataClass implements Insertable<Vaccination> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final DateTime date;

  /// ID aus `Vaccines` (`vaccination_catalog.dart`), z. B. `six_in_one` – nie umbenennen.
  final String vaccine;
  final String? productName;

  /// Chargennummer aus dem Impfausweis.
  final String? batchNumber;
  final String? practiceName;
  final String? note;

  /// `manual` (später ggf. `scan`)
  final String source;
  const Vaccination({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    required this.date,
    required this.vaccine,
    this.productName,
    this.batchNumber,
    this.practiceName,
    this.note,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    map['vaccine'] = Variable<String>(vaccine);
    if (!nullToAbsent || productName != null) {
      map['product_name'] = Variable<String>(productName);
    }
    if (!nullToAbsent || batchNumber != null) {
      map['batch_number'] = Variable<String>(batchNumber);
    }
    if (!nullToAbsent || practiceName != null) {
      map['practice_name'] = Variable<String>(practiceName);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['source'] = Variable<String>(source);
    return map;
  }

  VaccinationsCompanion toCompanion(bool nullToAbsent) {
    return VaccinationsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      date: Value(date),
      vaccine: Value(vaccine),
      productName: productName == null && nullToAbsent ? const Value.absent() : Value(productName),
      batchNumber: batchNumber == null && nullToAbsent ? const Value.absent() : Value(batchNumber),
      practiceName: practiceName == null && nullToAbsent ? const Value.absent() : Value(practiceName),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      source: Value(source),
    );
  }

  factory Vaccination.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vaccination(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      vaccine: serializer.fromJson<String>(json['vaccine']),
      productName: serializer.fromJson<String?>(json['productName']),
      batchNumber: serializer.fromJson<String?>(json['batchNumber']),
      practiceName: serializer.fromJson<String?>(json['practiceName']),
      note: serializer.fromJson<String?>(json['note']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'vaccine': serializer.toJson<String>(vaccine),
      'productName': serializer.toJson<String?>(productName),
      'batchNumber': serializer.toJson<String?>(batchNumber),
      'practiceName': serializer.toJson<String?>(practiceName),
      'note': serializer.toJson<String?>(note),
      'source': serializer.toJson<String>(source),
    };
  }

  Vaccination copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    DateTime? date,
    String? vaccine,
    Value<String?> productName = const Value.absent(),
    Value<String?> batchNumber = const Value.absent(),
    Value<String?> practiceName = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? source,
  }) => Vaccination(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    vaccine: vaccine ?? this.vaccine,
    productName: productName.present ? productName.value : this.productName,
    batchNumber: batchNumber.present ? batchNumber.value : this.batchNumber,
    practiceName: practiceName.present ? practiceName.value : this.practiceName,
    note: note.present ? note.value : this.note,
    source: source ?? this.source,
  );
  Vaccination copyWithCompanion(VaccinationsCompanion data) {
    return Vaccination(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      vaccine: data.vaccine.present ? data.vaccine.value : this.vaccine,
      productName: data.productName.present ? data.productName.value : this.productName,
      batchNumber: data.batchNumber.present ? data.batchNumber.value : this.batchNumber,
      practiceName: data.practiceName.present ? data.practiceName.value : this.practiceName,
      note: data.note.present ? data.note.value : this.note,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vaccination(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('vaccine: $vaccine, ')
          ..write('productName: $productName, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('practiceName: $practiceName, ')
          ..write('note: $note, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    date,
    vaccine,
    productName,
    batchNumber,
    practiceName,
    note,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vaccination &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.vaccine == this.vaccine &&
          other.productName == this.productName &&
          other.batchNumber == this.batchNumber &&
          other.practiceName == this.practiceName &&
          other.note == this.note &&
          other.source == this.source);
}

class VaccinationsCompanion extends UpdateCompanion<Vaccination> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<String> vaccine;
  final Value<String?> productName;
  final Value<String?> batchNumber;
  final Value<String?> practiceName;
  final Value<String?> note;
  final Value<String> source;
  final Value<int> rowid;
  const VaccinationsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.vaccine = const Value.absent(),
    this.productName = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.practiceName = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaccinationsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    required DateTime date,
    required String vaccine,
    this.productName = const Value.absent(),
    this.batchNumber = const Value.absent(),
    this.practiceName = const Value.absent(),
    this.note = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       date = Value(date),
       vaccine = Value(vaccine);
  static Insertable<Vaccination> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<String>? vaccine,
    Expression<String>? productName,
    Expression<String>? batchNumber,
    Expression<String>? practiceName,
    Expression<String>? note,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (vaccine != null) 'vaccine': vaccine,
      if (productName != null) 'product_name': productName,
      if (batchNumber != null) 'batch_number': batchNumber,
      if (practiceName != null) 'practice_name': practiceName,
      if (note != null) 'note': note,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaccinationsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<String>? vaccine,
    Value<String?>? productName,
    Value<String?>? batchNumber,
    Value<String?>? practiceName,
    Value<String?>? note,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return VaccinationsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      vaccine: vaccine ?? this.vaccine,
      productName: productName ?? this.productName,
      batchNumber: batchNumber ?? this.batchNumber,
      practiceName: practiceName ?? this.practiceName,
      note: note ?? this.note,
      source: source ?? this.source,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (vaccine.present) {
      map['vaccine'] = Variable<String>(vaccine.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (batchNumber.present) {
      map['batch_number'] = Variable<String>(batchNumber.value);
    }
    if (practiceName.present) {
      map['practice_name'] = Variable<String>(practiceName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaccinationsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('vaccine: $vaccine, ')
          ..write('productName: $productName, ')
          ..write('batchNumber: $batchNumber, ')
          ..write('practiceName: $practiceName, ')
          ..write('note: $note, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaccinationAppointmentsTable extends VaccinationAppointments
    with TableInfo<$VaccinationAppointmentsTable, VaccinationAppointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaccinationAppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _childIdMeta = const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
    'child_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES children (id)'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dosesMeta = const VerificationMeta('doses');
  @override
  late final GeneratedColumn<String> doses = GeneratedColumn<String>(
    'doses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _practiceNameMeta = const VerificationMeta('practiceName');
  @override
  late final GeneratedColumn<String> practiceName = GeneratedColumn<String>(
    'practice_name',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    childId,
    date,
    time,
    doses,
    practiceName,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vaccination_appointments';
  @override
  VerificationContext validateIntegrity(Insertable<VaccinationAppointment> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta, deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta, childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('time')) {
      context.handle(_timeMeta, time.isAcceptableOrUnknown(data['time']!, _timeMeta));
    }
    if (data.containsKey('doses')) {
      context.handle(_dosesMeta, doses.isAcceptableOrUnknown(data['doses']!, _dosesMeta));
    } else if (isInserting) {
      context.missing(_dosesMeta);
    }
    if (data.containsKey('practice_name')) {
      context.handle(_practiceNameMeta, practiceName.isAcceptableOrUnknown(data['practice_name']!, _practiceNameMeta));
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VaccinationAppointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaccinationAppointment(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      childId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      time: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}time']),
      doses: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}doses'])!,
      practiceName: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}practice_name']),
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
    );
  }

  @override
  $VaccinationAppointmentsTable createAlias(String alias) {
    return $VaccinationAppointmentsTable(attachedDatabase, alias);
  }
}

class VaccinationAppointment extends DataClass implements Insertable<VaccinationAppointment> {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  final String id;
  final DateTime createdAt;

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  final String updatedAt;

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  final DateTime? deletedAt;
  final String childId;
  final DateTime date;

  /// `HH:mm`
  final String? time;

  /// JSON-Liste `"<Serien-ID>:<Dosis>"` aus `vaccination_catalog.dart`, z. B. `["six_in_one:2","pneumo:2"]`.
  final String doses;
  final String? practiceName;
  final String? note;
  const VaccinationAppointment({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.childId,
    required this.date,
    this.time,
    required this.doses,
    this.practiceName,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['child_id'] = Variable<String>(childId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || time != null) {
      map['time'] = Variable<String>(time);
    }
    map['doses'] = Variable<String>(doses);
    if (!nullToAbsent || practiceName != null) {
      map['practice_name'] = Variable<String>(practiceName);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  VaccinationAppointmentsCompanion toCompanion(bool nullToAbsent) {
    return VaccinationAppointmentsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent ? const Value.absent() : Value(deletedAt),
      childId: Value(childId),
      date: Value(date),
      time: time == null && nullToAbsent ? const Value.absent() : Value(time),
      doses: Value(doses),
      practiceName: practiceName == null && nullToAbsent ? const Value.absent() : Value(practiceName),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory VaccinationAppointment.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaccinationAppointment(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      childId: serializer.fromJson<String>(json['childId']),
      date: serializer.fromJson<DateTime>(json['date']),
      time: serializer.fromJson<String?>(json['time']),
      doses: serializer.fromJson<String>(json['doses']),
      practiceName: serializer.fromJson<String?>(json['practiceName']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'childId': serializer.toJson<String>(childId),
      'date': serializer.toJson<DateTime>(date),
      'time': serializer.toJson<String?>(time),
      'doses': serializer.toJson<String>(doses),
      'practiceName': serializer.toJson<String?>(practiceName),
      'note': serializer.toJson<String?>(note),
    };
  }

  VaccinationAppointment copyWith({
    String? id,
    DateTime? createdAt,
    String? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? childId,
    DateTime? date,
    Value<String?> time = const Value.absent(),
    String? doses,
    Value<String?> practiceName = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => VaccinationAppointment(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    childId: childId ?? this.childId,
    date: date ?? this.date,
    time: time.present ? time.value : this.time,
    doses: doses ?? this.doses,
    practiceName: practiceName.present ? practiceName.value : this.practiceName,
    note: note.present ? note.value : this.note,
  );
  VaccinationAppointment copyWithCompanion(VaccinationAppointmentsCompanion data) {
    return VaccinationAppointment(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      childId: data.childId.present ? data.childId.value : this.childId,
      date: data.date.present ? data.date.value : this.date,
      time: data.time.present ? data.time.value : this.time,
      doses: data.doses.present ? data.doses.value : this.doses,
      practiceName: data.practiceName.present ? data.practiceName.value : this.practiceName,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaccinationAppointment(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('doses: $doses, ')
          ..write('practiceName: $practiceName, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, childId, date, time, doses, practiceName, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaccinationAppointment &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.childId == this.childId &&
          other.date == this.date &&
          other.time == this.time &&
          other.doses == this.doses &&
          other.practiceName == this.practiceName &&
          other.note == this.note);
}

class VaccinationAppointmentsCompanion extends UpdateCompanion<VaccinationAppointment> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> childId;
  final Value<DateTime> date;
  final Value<String?> time;
  final Value<String> doses;
  final Value<String?> practiceName;
  final Value<String?> note;
  final Value<int> rowid;
  const VaccinationAppointmentsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.childId = const Value.absent(),
    this.date = const Value.absent(),
    this.time = const Value.absent(),
    this.doses = const Value.absent(),
    this.practiceName = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaccinationAppointmentsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String updatedAt,
    this.deletedAt = const Value.absent(),
    required String childId,
    required DateTime date,
    this.time = const Value.absent(),
    required String doses,
    this.practiceName = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       childId = Value(childId),
       date = Value(date),
       doses = Value(doses);
  static Insertable<VaccinationAppointment> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? childId,
    Expression<DateTime>? date,
    Expression<String>? time,
    Expression<String>? doses,
    Expression<String>? practiceName,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (childId != null) 'child_id': childId,
      if (date != null) 'date': date,
      if (time != null) 'time': time,
      if (doses != null) 'doses': doses,
      if (practiceName != null) 'practice_name': practiceName,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaccinationAppointmentsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? childId,
    Value<DateTime>? date,
    Value<String?>? time,
    Value<String>? doses,
    Value<String?>? practiceName,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return VaccinationAppointmentsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      childId: childId ?? this.childId,
      date: date ?? this.date,
      time: time ?? this.time,
      doses: doses ?? this.doses,
      practiceName: practiceName ?? this.practiceName,
      note: note ?? this.note,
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
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (doses.present) {
      map['doses'] = Variable<String>(doses.value);
    }
    if (practiceName.present) {
      map['practice_name'] = Variable<String>(practiceName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaccinationAppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('childId: $childId, ')
          ..write('date: $date, ')
          ..write('time: $time, ')
          ..write('doses: $doses, ')
          ..write('practiceName: $practiceName, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxEntry> {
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
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldHlcMeta = const VerificationMeta('fieldHlc');
  @override
  late final GeneratedColumn<String> fieldHlc = GeneratedColumn<String>(
    'field_hlc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [seq, entity, entityId, op, payload, hlc, fieldHlc, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxEntry> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('entity')) {
      context.handle(_entityMeta, entity.isAcceptableOrUnknown(data['entity']!, _entityMeta));
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta, entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('field_hlc')) {
      context.handle(_fieldHlcMeta, fieldHlc.isAcceptableOrUnknown(data['field_hlc']!, _fieldHlcMeta));
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta, synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEntry(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      entity: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity'])!,
      entityId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      op: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}op'])!,
      payload: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      fieldHlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}field_hlc']),
      synced: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxEntry extends DataClass implements Insertable<OutboxEntry> {
  final int seq;
  final String entity;
  final String entityId;

  /// `upsert` oder `delete`
  final String op;
  final String payload;
  final String hlc;

  /// Felder, deren letzte Änderung älter ist als [hlc] (JSON `{feld: hlc}`, seit v5) – Grundlage für
  /// Last-Writer-Wins pro Feld. Fehlt ein Feld, gilt [hlc].
  final String? fieldHlc;
  final bool synced;
  const OutboxEntry({
    required this.seq,
    required this.entity,
    required this.entityId,
    required this.op,
    required this.payload,
    required this.hlc,
    this.fieldHlc,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['entity'] = Variable<String>(entity);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['payload'] = Variable<String>(payload);
    map['hlc'] = Variable<String>(hlc);
    if (!nullToAbsent || fieldHlc != null) {
      map['field_hlc'] = Variable<String>(fieldHlc);
    }
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      entity: Value(entity),
      entityId: Value(entityId),
      op: Value(op),
      payload: Value(payload),
      hlc: Value(hlc),
      fieldHlc: fieldHlc == null && nullToAbsent ? const Value.absent() : Value(fieldHlc),
      synced: Value(synced),
    );
  }

  factory OutboxEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEntry(
      seq: serializer.fromJson<int>(json['seq']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      payload: serializer.fromJson<String>(json['payload']),
      hlc: serializer.fromJson<String>(json['hlc']),
      fieldHlc: serializer.fromJson<String?>(json['fieldHlc']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'payload': serializer.toJson<String>(payload),
      'hlc': serializer.toJson<String>(hlc),
      'fieldHlc': serializer.toJson<String?>(fieldHlc),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  OutboxEntry copyWith({
    int? seq,
    String? entity,
    String? entityId,
    String? op,
    String? payload,
    String? hlc,
    Value<String?> fieldHlc = const Value.absent(),
    bool? synced,
  }) => OutboxEntry(
    seq: seq ?? this.seq,
    entity: entity ?? this.entity,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    payload: payload ?? this.payload,
    hlc: hlc ?? this.hlc,
    fieldHlc: fieldHlc.present ? fieldHlc.value : this.fieldHlc,
    synced: synced ?? this.synced,
  );
  OutboxEntry copyWithCompanion(OutboxCompanion data) {
    return OutboxEntry(
      seq: data.seq.present ? data.seq.value : this.seq,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      payload: data.payload.present ? data.payload.value : this.payload,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      fieldHlc: data.fieldHlc.present ? data.fieldHlc.value : this.fieldHlc,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntry(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('hlc: $hlc, ')
          ..write('fieldHlc: $fieldHlc, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, entity, entityId, op, payload, hlc, fieldHlc, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEntry &&
          other.seq == this.seq &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.payload == this.payload &&
          other.hlc == this.hlc &&
          other.fieldHlc == this.fieldHlc &&
          other.synced == this.synced);
}

class OutboxCompanion extends UpdateCompanion<OutboxEntry> {
  final Value<int> seq;
  final Value<String> entity;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> payload;
  final Value<String> hlc;
  final Value<String?> fieldHlc;
  final Value<bool> synced;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.payload = const Value.absent(),
    this.hlc = const Value.absent(),
    this.fieldHlc = const Value.absent(),
    this.synced = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String entity,
    required String entityId,
    required String op,
    required String payload,
    required String hlc,
    this.fieldHlc = const Value.absent(),
    this.synced = const Value.absent(),
  }) : entity = Value(entity),
       entityId = Value(entityId),
       op = Value(op),
       payload = Value(payload),
       hlc = Value(hlc);
  static Insertable<OutboxEntry> custom({
    Expression<int>? seq,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? payload,
    Expression<String>? hlc,
    Expression<String>? fieldHlc,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (payload != null) 'payload': payload,
      if (hlc != null) 'hlc': hlc,
      if (fieldHlc != null) 'field_hlc': fieldHlc,
      if (synced != null) 'synced': synced,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? entity,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? payload,
    Value<String>? hlc,
    Value<String?>? fieldHlc,
    Value<bool>? synced,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      payload: payload ?? this.payload,
      hlc: hlc ?? this.hlc,
      fieldHlc: fieldHlc ?? this.fieldHlc,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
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
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (fieldHlc.present) {
      map['field_hlc'] = Variable<String>(fieldHlc.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('payload: $payload, ')
          ..write('hlc: $hlc, ')
          ..write('fieldHlc: $fieldHlc, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  Setting copyWith({String? key, String? value}) => Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<Setting> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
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
    return (StringBuffer('SettingsCompanion(')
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
  late final $ChildrenTable children = $ChildrenTable(this);
  late final $ExaminationsTable examinations = $ExaminationsTable(this);
  late final $FindingsTable findings = $FindingsTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $StoolObservationsTable stoolObservations = $StoolObservationsTable(this);
  late final $TeethTable teeth = $TeethTable(this);
  late final $VaccinationsTable vaccinations = $VaccinationsTable(this);
  late final $VaccinationAppointmentsTable vaccinationAppointments = $VaccinationAppointmentsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index idxExamChild = Index(
    'idx_exam_child',
    'CREATE INDEX idx_exam_child ON examinations (child_id, exam_id)',
  );
  late final Index idxFindingsItem = Index(
    'idx_findings_item',
    'CREATE UNIQUE INDEX idx_findings_item ON findings (examination_id, item_id)',
  );
  late final Index idxMeasChild = Index(
    'idx_meas_child',
    'CREATE INDEX idx_meas_child ON measurements (child_id, date)',
  );
  late final Index idxVaccChild = Index(
    'idx_vacc_child',
    'CREATE INDEX idx_vacc_child ON vaccinations (child_id, date)',
  );
  late final Index idxVaccApptChild = Index(
    'idx_vacc_appt_child',
    'CREATE INDEX idx_vacc_appt_child ON vaccination_appointments (child_id, date)',
  );
  late final Index idxOutboxPending = Index(
    'idx_outbox_pending',
    'CREATE INDEX idx_outbox_pending ON outbox (synced, seq)',
  );
  late final Index idxOutboxEntity = Index(
    'idx_outbox_entity',
    'CREATE INDEX idx_outbox_entity ON outbox (entity, entity_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    children,
    examinations,
    findings,
    measurements,
    attachments,
    notes,
    stoolObservations,
    teeth,
    vaccinations,
    vaccinationAppointments,
    outbox,
    settings,
    idxExamChild,
    idxFindingsItem,
    idxMeasChild,
    idxVaccChild,
    idxVaccApptChild,
    idxOutboxPending,
    idxOutboxEntity,
  ];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ChildrenTableCreateCompanionBuilder = ChildrenCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String firstName,
  Value<String> lastName,
  required DateTime birthDate,
  Value<String?> birthTime,
  Value<String?> sex,
  Value<int?> gestationalWeeks,
  Value<int?> gestationalDays,
  Value<int> colorValue,
  Value<int> rowid,
});
typedef $$ChildrenTableUpdateCompanionBuilder = ChildrenCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> firstName,
  Value<String> lastName,
  Value<DateTime> birthDate,
  Value<String?> birthTime,
  Value<String?> sex,
  Value<int?> gestationalWeeks,
  Value<int?> gestationalDays,
  Value<int> colorValue,
  Value<int> rowid,
});

final class $$ChildrenTableReferences extends BaseReferences<_$AppDatabase, $ChildrenTable, Child> {
  $$ChildrenTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExaminationsTable, List<Examination>> _examinationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.examinations, aliasName: 'children__id__examinations__child_id');

  $$ExaminationsTableProcessedTableManager get examinationsRefs {
    final manager = $$ExaminationsTableTableManager(
      $_db,
      $_db.examinations,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_examinationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MeasurementsTable, List<Measurement>> _measurementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.measurements, aliasName: 'children__id__measurements__child_id');

  $$MeasurementsTableProcessedTableManager get measurementsRefs {
    final manager = $$MeasurementsTableTableManager(
      $_db,
      $_db.measurements,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_measurementsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>> _attachmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.attachments, aliasName: 'children__id__attachments__child_id');

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.notes, aliasName: 'children__id__notes__child_id');

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StoolObservationsTable, List<StoolObservation>> _stoolObservationsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.stoolObservations, aliasName: 'children__id__stool_observations__child_id');

  $$StoolObservationsTableProcessedTableManager get stoolObservationsRefs {
    final manager = $$StoolObservationsTableTableManager(
      $_db,
      $_db.stoolObservations,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stoolObservationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TeethTable, List<Tooth>> _teethRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.teeth, aliasName: 'children__id__teeth__child_id');

  $$TeethTableProcessedTableManager get teethRefs {
    final manager = $$TeethTableTableManager(
      $_db,
      $_db.teeth,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_teethRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$VaccinationsTable, List<Vaccination>> _vaccinationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.vaccinations, aliasName: 'children__id__vaccinations__child_id');

  $$VaccinationsTableProcessedTableManager get vaccinationsRefs {
    final manager = $$VaccinationsTableTableManager(
      $_db,
      $_db.vaccinations,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vaccinationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$VaccinationAppointmentsTable, List<VaccinationAppointment>>
  _vaccinationAppointmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.vaccinationAppointments,
    aliasName: 'children__id__vaccination_appointments__child_id',
  );

  $$VaccinationAppointmentsTableProcessedTableManager get vaccinationAppointmentsRefs {
    final manager = $$VaccinationAppointmentsTableTableManager(
      $_db,
      $_db.vaccinationAppointments,
    ).filter((f) => f.childId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_vaccinationAppointmentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ChildrenTableFilterComposer extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get birthTime =>
      $composableBuilder(column: $table.birthTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sex => $composableBuilder(column: $table.sex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gestationalWeeks =>
      $composableBuilder(column: $table.gestationalWeeks, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gestationalDays =>
      $composableBuilder(column: $table.gestationalDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue =>
      $composableBuilder(column: $table.colorValue, builder: (column) => ColumnFilters(column));

  Expression<bool> examinationsRefs(Expression<bool> Function($$ExaminationsTableFilterComposer f) f) {
    final $$ExaminationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableFilterComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> measurementsRefs(Expression<bool> Function($$MeasurementsTableFilterComposer f) f) {
    final $$MeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(Expression<bool> Function($$AttachmentsTableFilterComposer f) f) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(Expression<bool> Function($$NotesTableFilterComposer f) f) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stoolObservationsRefs(Expression<bool> Function($$StoolObservationsTableFilterComposer f) f) {
    final $$StoolObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stoolObservations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$StoolObservationsTableFilterComposer(
            $db: $db,
            $table: $db.stoolObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> teethRefs(Expression<bool> Function($$TeethTableFilterComposer f) f) {
    final $$TeethTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teeth,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$TeethTableFilterComposer(
            $db: $db,
            $table: $db.teeth,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vaccinationsRefs(Expression<bool> Function($$VaccinationsTableFilterComposer f) f) {
    final $$VaccinationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vaccinations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$VaccinationsTableFilterComposer(
            $db: $db,
            $table: $db.vaccinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> vaccinationAppointmentsRefs(
    Expression<bool> Function($$VaccinationAppointmentsTableFilterComposer f) f,
  ) {
    final $$VaccinationAppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vaccinationAppointments,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$VaccinationAppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.vaccinationAppointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChildrenTableOrderingComposer extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get birthTime =>
      $composableBuilder(column: $table.birthTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gestationalWeeks =>
      $composableBuilder(column: $table.gestationalWeeks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gestationalDays =>
      $composableBuilder(column: $table.gestationalDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue =>
      $composableBuilder(column: $table.colorValue, builder: (column) => ColumnOrderings(column));
}

class $$ChildrenTableAnnotationComposer extends Composer<_$AppDatabase, $ChildrenTable> {
  $$ChildrenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get firstName => $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName => $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate => $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<String> get birthTime => $composableBuilder(column: $table.birthTime, builder: (column) => column);

  GeneratedColumn<String> get sex => $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get gestationalWeeks =>
      $composableBuilder(column: $table.gestationalWeeks, builder: (column) => column);

  GeneratedColumn<int> get gestationalDays =>
      $composableBuilder(column: $table.gestationalDays, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(column: $table.colorValue, builder: (column) => column);

  Expression<T> examinationsRefs<T extends Object>(Expression<T> Function($$ExaminationsTableAnnotationComposer a) f) {
    final $$ExaminationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableAnnotationComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> measurementsRefs<T extends Object>(Expression<T> Function($$MeasurementsTableAnnotationComposer a) f) {
    final $$MeasurementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MeasurementsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(Expression<T> Function($$AttachmentsTableAnnotationComposer a) f) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(Expression<T> Function($$NotesTableAnnotationComposer a) f) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stoolObservationsRefs<T extends Object>(
    Expression<T> Function($$StoolObservationsTableAnnotationComposer a) f,
  ) {
    final $$StoolObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stoolObservations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$StoolObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.stoolObservations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> teethRefs<T extends Object>(Expression<T> Function($$TeethTableAnnotationComposer a) f) {
    final $$TeethTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.teeth,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$TeethTableAnnotationComposer(
            $db: $db,
            $table: $db.teeth,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vaccinationsRefs<T extends Object>(Expression<T> Function($$VaccinationsTableAnnotationComposer a) f) {
    final $$VaccinationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vaccinations,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$VaccinationsTableAnnotationComposer(
            $db: $db,
            $table: $db.vaccinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> vaccinationAppointmentsRefs<T extends Object>(
    Expression<T> Function($$VaccinationAppointmentsTableAnnotationComposer a) f,
  ) {
    final $$VaccinationAppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.vaccinationAppointments,
      getReferencedColumn: (t) => t.childId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$VaccinationAppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.vaccinationAppointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChildrenTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChildrenTable,
          Child,
          $$ChildrenTableFilterComposer,
          $$ChildrenTableOrderingComposer,
          $$ChildrenTableAnnotationComposer,
          $$ChildrenTableCreateCompanionBuilder,
          $$ChildrenTableUpdateCompanionBuilder,
          (Child, $$ChildrenTableReferences),
          Child,
          PrefetchHooks Function({
            bool examinationsRefs,
            bool measurementsRefs,
            bool attachmentsRefs,
            bool notesRefs,
            bool stoolObservationsRefs,
            bool teethRefs,
            bool vaccinationsRefs,
            bool vaccinationAppointmentsRefs,
          })
        > {
  $$ChildrenTableTableManager(_$AppDatabase db, $ChildrenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ChildrenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ChildrenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ChildrenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<DateTime> birthDate = const Value.absent(),
                Value<String?> birthTime = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<int?> gestationalWeeks = const Value.absent(),
                Value<int?> gestationalDays = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                firstName: firstName,
                lastName: lastName,
                birthDate: birthDate,
                birthTime: birthTime,
                sex: sex,
                gestationalWeeks: gestationalWeeks,
                gestationalDays: gestationalDays,
                colorValue: colorValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String firstName,
                Value<String> lastName = const Value.absent(),
                required DateTime birthDate,
                Value<String?> birthTime = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<int?> gestationalWeeks = const Value.absent(),
                Value<int?> gestationalDays = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChildrenCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                firstName: firstName,
                lastName: lastName,
                birthDate: birthDate,
                birthTime: birthTime,
                sex: sex,
                gestationalWeeks: gestationalWeeks,
                gestationalDays: gestationalDays,
                colorValue: colorValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$ChildrenTable, Child>(table), $$ChildrenTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback:
              ({
                examinationsRefs = false,
                measurementsRefs = false,
                attachmentsRefs = false,
                notesRefs = false,
                stoolObservationsRefs = false,
                teethRefs = false,
                vaccinationsRefs = false,
                vaccinationAppointmentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (examinationsRefs) db.examinations,
                    if (measurementsRefs) db.measurements,
                    if (attachmentsRefs) db.attachments,
                    if (notesRefs) db.notes,
                    if (stoolObservationsRefs) db.stoolObservations,
                    if (teethRefs) db.teeth,
                    if (vaccinationsRefs) db.vaccinations,
                    if (vaccinationAppointmentsRefs) db.vaccinationAppointments,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (examinationsRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Examination, $ExaminationsTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._examinationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).examinationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (measurementsRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Measurement, $MeasurementsTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._measurementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).measurementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Attachment, $AttachmentsTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Note, $NotesTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._notesRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (stoolObservationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          StoolObservation,
                          $StoolObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._stoolObservationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(db, table, p0).stoolObservationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (teethRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Tooth, $TeethTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._teethRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).teethRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (vaccinationsRefs)
                        await $_getPrefetchedDataByColumns<Child, $ChildrenTable, Vaccination, $VaccinationsTable>(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._vaccinationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ChildrenTableReferences(db, table, p0).vaccinationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                      if (vaccinationAppointmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Child,
                          $ChildrenTable,
                          VaccinationAppointment,
                          $VaccinationAppointmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChildrenTableReferences._vaccinationAppointmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChildrenTableReferences(db, table, p0).vaccinationAppointmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'child_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChildrenTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChildrenTable,
      Child,
      $$ChildrenTableFilterComposer,
      $$ChildrenTableOrderingComposer,
      $$ChildrenTableAnnotationComposer,
      $$ChildrenTableCreateCompanionBuilder,
      $$ChildrenTableUpdateCompanionBuilder,
      (Child, $$ChildrenTableReferences),
      Child,
      PrefetchHooks Function({
        bool examinationsRefs,
        bool measurementsRefs,
        bool attachmentsRefs,
        bool notesRefs,
        bool stoolObservationsRefs,
        bool teethRefs,
        bool vaccinationsRefs,
        bool vaccinationAppointmentsRefs,
      })
    >;
typedef $$ExaminationsTableCreateCompanionBuilder = ExaminationsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  required String examId,
  Value<DateTime?> plannedDate,
  Value<String?> plannedTime,
  Value<DateTime?> performedDate,
  Value<bool> declined,
  Value<String?> practiceName,
  Value<bool?> noFindings,
  Value<String?> findingsText,
  Value<String?> measuresText,
  Value<String?> relevantHistory,
  Value<bool?> developmentAgeAppropriate,
  Value<bool?> vaccinationComplete,
  Value<String?> missingVaccinations,
  Value<bool?> vitaminKGiven,
  Value<String?> remarks,
  Value<DateTime?> nextVaccinationDate,
  Value<String> source,
  Value<int> rowid,
});
typedef $$ExaminationsTableUpdateCompanionBuilder = ExaminationsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<String> examId,
  Value<DateTime?> plannedDate,
  Value<String?> plannedTime,
  Value<DateTime?> performedDate,
  Value<bool> declined,
  Value<String?> practiceName,
  Value<bool?> noFindings,
  Value<String?> findingsText,
  Value<String?> measuresText,
  Value<String?> relevantHistory,
  Value<bool?> developmentAgeAppropriate,
  Value<bool?> vaccinationComplete,
  Value<String?> missingVaccinations,
  Value<bool?> vitaminKGiven,
  Value<String?> remarks,
  Value<DateTime?> nextVaccinationDate,
  Value<String> source,
  Value<int> rowid,
});

final class $$ExaminationsTableReferences extends BaseReferences<_$AppDatabase, $ExaminationsTable, Examination> {
  $$ExaminationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('examinations__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$FindingsTable, List<Finding>> _findingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.findings, aliasName: 'examinations__id__findings__examination_id');

  $$FindingsTableProcessedTableManager get findingsRefs {
    final manager = $$FindingsTableTableManager(
      $_db,
      $_db.findings,
    ).filter((f) => f.examinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_findingsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MeasurementsTable, List<Measurement>> _measurementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.measurements, aliasName: 'examinations__id__measurements__examination_id');

  $$MeasurementsTableProcessedTableManager get measurementsRefs {
    final manager = $$MeasurementsTableTableManager(
      $_db,
      $_db.measurements,
    ).filter((f) => f.examinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_measurementsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>> _attachmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.attachments, aliasName: 'examinations__id__attachments__examination_id');

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.examinationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ExaminationsTableFilterComposer extends Composer<_$AppDatabase, $ExaminationsTable> {
  $$ExaminationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get plannedDate =>
      $composableBuilder(column: $table.plannedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get plannedTime =>
      $composableBuilder(column: $table.plannedTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get performedDate =>
      $composableBuilder(column: $table.performedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get declined =>
      $composableBuilder(column: $table.declined, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get noFindings =>
      $composableBuilder(column: $table.noFindings, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get findingsText =>
      $composableBuilder(column: $table.findingsText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get measuresText =>
      $composableBuilder(column: $table.measuresText, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get relevantHistory =>
      $composableBuilder(column: $table.relevantHistory, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get developmentAgeAppropriate =>
      $composableBuilder(column: $table.developmentAgeAppropriate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get vaccinationComplete =>
      $composableBuilder(column: $table.vaccinationComplete, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missingVaccinations =>
      $composableBuilder(column: $table.missingVaccinations, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get vitaminKGiven =>
      $composableBuilder(column: $table.vitaminKGiven, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get remarks =>
      $composableBuilder(column: $table.remarks, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextVaccinationDate =>
      $composableBuilder(column: $table.nextVaccinationDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> findingsRefs(Expression<bool> Function($$FindingsTableFilterComposer f) f) {
    final $$FindingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.findings,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FindingsTableFilterComposer(
            $db: $db,
            $table: $db.findings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> measurementsRefs(Expression<bool> Function($$MeasurementsTableFilterComposer f) f) {
    final $$MeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(Expression<bool> Function($$AttachmentsTableFilterComposer f) f) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExaminationsTableOrderingComposer extends Composer<_$AppDatabase, $ExaminationsTable> {
  $$ExaminationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get plannedDate =>
      $composableBuilder(column: $table.plannedDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get plannedTime =>
      $composableBuilder(column: $table.plannedTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get performedDate =>
      $composableBuilder(column: $table.performedDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get declined =>
      $composableBuilder(column: $table.declined, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get noFindings =>
      $composableBuilder(column: $table.noFindings, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get findingsText =>
      $composableBuilder(column: $table.findingsText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get measuresText =>
      $composableBuilder(column: $table.measuresText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get relevantHistory =>
      $composableBuilder(column: $table.relevantHistory, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get developmentAgeAppropriate =>
      $composableBuilder(column: $table.developmentAgeAppropriate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get vaccinationComplete =>
      $composableBuilder(column: $table.vaccinationComplete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missingVaccinations =>
      $composableBuilder(column: $table.missingVaccinations, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get vitaminKGiven =>
      $composableBuilder(column: $table.vitaminKGiven, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remarks =>
      $composableBuilder(column: $table.remarks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextVaccinationDate =>
      $composableBuilder(column: $table.nextVaccinationDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExaminationsTableAnnotationComposer extends Composer<_$AppDatabase, $ExaminationsTable> {
  $$ExaminationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get examId => $composableBuilder(column: $table.examId, builder: (column) => column);

  GeneratedColumn<DateTime> get plannedDate =>
      $composableBuilder(column: $table.plannedDate, builder: (column) => column);

  GeneratedColumn<String> get plannedTime =>
      $composableBuilder(column: $table.plannedTime, builder: (column) => column);

  GeneratedColumn<DateTime> get performedDate =>
      $composableBuilder(column: $table.performedDate, builder: (column) => column);

  GeneratedColumn<bool> get declined => $composableBuilder(column: $table.declined, builder: (column) => column);

  GeneratedColumn<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => column);

  GeneratedColumn<bool> get noFindings => $composableBuilder(column: $table.noFindings, builder: (column) => column);

  GeneratedColumn<String> get findingsText =>
      $composableBuilder(column: $table.findingsText, builder: (column) => column);

  GeneratedColumn<String> get measuresText =>
      $composableBuilder(column: $table.measuresText, builder: (column) => column);

  GeneratedColumn<String> get relevantHistory =>
      $composableBuilder(column: $table.relevantHistory, builder: (column) => column);

  GeneratedColumn<bool> get developmentAgeAppropriate =>
      $composableBuilder(column: $table.developmentAgeAppropriate, builder: (column) => column);

  GeneratedColumn<bool> get vaccinationComplete =>
      $composableBuilder(column: $table.vaccinationComplete, builder: (column) => column);

  GeneratedColumn<String> get missingVaccinations =>
      $composableBuilder(column: $table.missingVaccinations, builder: (column) => column);

  GeneratedColumn<bool> get vitaminKGiven =>
      $composableBuilder(column: $table.vitaminKGiven, builder: (column) => column);

  GeneratedColumn<String> get remarks => $composableBuilder(column: $table.remarks, builder: (column) => column);

  GeneratedColumn<DateTime> get nextVaccinationDate =>
      $composableBuilder(column: $table.nextVaccinationDate, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> findingsRefs<T extends Object>(Expression<T> Function($$FindingsTableAnnotationComposer a) f) {
    final $$FindingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.findings,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$FindingsTableAnnotationComposer(
            $db: $db,
            $table: $db.findings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> measurementsRefs<T extends Object>(Expression<T> Function($$MeasurementsTableAnnotationComposer a) f) {
    final $$MeasurementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MeasurementsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(Expression<T> Function($$AttachmentsTableAnnotationComposer a) f) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.examinationId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExaminationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExaminationsTable,
          Examination,
          $$ExaminationsTableFilterComposer,
          $$ExaminationsTableOrderingComposer,
          $$ExaminationsTableAnnotationComposer,
          $$ExaminationsTableCreateCompanionBuilder,
          $$ExaminationsTableUpdateCompanionBuilder,
          (Examination, $$ExaminationsTableReferences),
          Examination,
          PrefetchHooks Function({bool childId, bool findingsRefs, bool measurementsRefs, bool attachmentsRefs})
        > {
  $$ExaminationsTableTableManager(_$AppDatabase db, $ExaminationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ExaminationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ExaminationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ExaminationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String> examId = const Value.absent(),
                Value<DateTime?> plannedDate = const Value.absent(),
                Value<String?> plannedTime = const Value.absent(),
                Value<DateTime?> performedDate = const Value.absent(),
                Value<bool> declined = const Value.absent(),
                Value<String?> practiceName = const Value.absent(),
                Value<bool?> noFindings = const Value.absent(),
                Value<String?> findingsText = const Value.absent(),
                Value<String?> measuresText = const Value.absent(),
                Value<String?> relevantHistory = const Value.absent(),
                Value<bool?> developmentAgeAppropriate = const Value.absent(),
                Value<bool?> vaccinationComplete = const Value.absent(),
                Value<String?> missingVaccinations = const Value.absent(),
                Value<bool?> vitaminKGiven = const Value.absent(),
                Value<String?> remarks = const Value.absent(),
                Value<DateTime?> nextVaccinationDate = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExaminationsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examId: examId,
                plannedDate: plannedDate,
                plannedTime: plannedTime,
                performedDate: performedDate,
                declined: declined,
                practiceName: practiceName,
                noFindings: noFindings,
                findingsText: findingsText,
                measuresText: measuresText,
                relevantHistory: relevantHistory,
                developmentAgeAppropriate: developmentAgeAppropriate,
                vaccinationComplete: vaccinationComplete,
                missingVaccinations: missingVaccinations,
                vitaminKGiven: vitaminKGiven,
                remarks: remarks,
                nextVaccinationDate: nextVaccinationDate,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                required String examId,
                Value<DateTime?> plannedDate = const Value.absent(),
                Value<String?> plannedTime = const Value.absent(),
                Value<DateTime?> performedDate = const Value.absent(),
                Value<bool> declined = const Value.absent(),
                Value<String?> practiceName = const Value.absent(),
                Value<bool?> noFindings = const Value.absent(),
                Value<String?> findingsText = const Value.absent(),
                Value<String?> measuresText = const Value.absent(),
                Value<String?> relevantHistory = const Value.absent(),
                Value<bool?> developmentAgeAppropriate = const Value.absent(),
                Value<bool?> vaccinationComplete = const Value.absent(),
                Value<String?> missingVaccinations = const Value.absent(),
                Value<bool?> vitaminKGiven = const Value.absent(),
                Value<String?> remarks = const Value.absent(),
                Value<DateTime?> nextVaccinationDate = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExaminationsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examId: examId,
                plannedDate: plannedDate,
                plannedTime: plannedTime,
                performedDate: performedDate,
                declined: declined,
                practiceName: practiceName,
                noFindings: noFindings,
                findingsText: findingsText,
                measuresText: measuresText,
                relevantHistory: relevantHistory,
                developmentAgeAppropriate: developmentAgeAppropriate,
                vaccinationComplete: vaccinationComplete,
                missingVaccinations: missingVaccinations,
                vitaminKGiven: vitaminKGiven,
                remarks: remarks,
                nextVaccinationDate: nextVaccinationDate,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$ExaminationsTable, Examination>(table), $$ExaminationsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({childId = false, findingsRefs = false, measurementsRefs = false, attachmentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (findingsRefs) db.findings,
                    if (measurementsRefs) db.measurements,
                    if (attachmentsRefs) db.attachments,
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
                        if (childId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.childId,
                            referencedTable: $$ExaminationsTableReferences._childIdTable(db),
                            referencedColumn: $$ExaminationsTableReferences._childIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (findingsRefs)
                        await $_getPrefetchedDataByColumns<Examination, $ExaminationsTable, Finding, $FindingsTable>(
                          currentTable: table,
                          referencedTable: $$ExaminationsTableReferences._findingsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ExaminationsTableReferences(db, table, p0).findingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'examination_id',
                          typedResults: items,
                        ),
                      if (measurementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Examination,
                          $ExaminationsTable,
                          Measurement,
                          $MeasurementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExaminationsTableReferences._measurementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ExaminationsTableReferences(db, table, p0).measurementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'examination_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Examination,
                          $ExaminationsTable,
                          Attachment,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExaminationsTableReferences._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ExaminationsTableReferences(db, table, p0).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'examination_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExaminationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExaminationsTable,
      Examination,
      $$ExaminationsTableFilterComposer,
      $$ExaminationsTableOrderingComposer,
      $$ExaminationsTableAnnotationComposer,
      $$ExaminationsTableCreateCompanionBuilder,
      $$ExaminationsTableUpdateCompanionBuilder,
      (Examination, $$ExaminationsTableReferences),
      Examination,
      PrefetchHooks Function({bool childId, bool findingsRefs, bool measurementsRefs, bool attachmentsRefs})
    >;
typedef $$FindingsTableCreateCompanionBuilder = FindingsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String examinationId,
  required String itemId,
  required String value,
  Value<int> rowid,
});
typedef $$FindingsTableUpdateCompanionBuilder = FindingsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> examinationId,
  Value<String> itemId,
  Value<String> value,
  Value<int> rowid,
});

final class $$FindingsTableReferences extends BaseReferences<_$AppDatabase, $FindingsTable, Finding> {
  $$FindingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ExaminationsTable _examinationIdTable(_$AppDatabase db) =>
      db.examinations.createAlias('findings__examination_id__examinations__id');

  $$ExaminationsTableProcessedTableManager get examinationId {
    final $_column = $_itemColumn<String>('examination_id')!;

    final manager = $$ExaminationsTableTableManager($_db, $_db.examinations).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FindingsTableFilterComposer extends Composer<_$AppDatabase, $FindingsTable> {
  $$FindingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));

  $$ExaminationsTableFilterComposer get examinationId {
    final $$ExaminationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableFilterComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FindingsTableOrderingComposer extends Composer<_$AppDatabase, $FindingsTable> {
  $$FindingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));

  $$ExaminationsTableOrderingComposer get examinationId {
    final $$ExaminationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableOrderingComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FindingsTableAnnotationComposer extends Composer<_$AppDatabase, $FindingsTable> {
  $$FindingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get itemId => $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);

  $$ExaminationsTableAnnotationComposer get examinationId {
    final $$ExaminationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableAnnotationComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FindingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FindingsTable,
          Finding,
          $$FindingsTableFilterComposer,
          $$FindingsTableOrderingComposer,
          $$FindingsTableAnnotationComposer,
          $$FindingsTableCreateCompanionBuilder,
          $$FindingsTableUpdateCompanionBuilder,
          (Finding, $$FindingsTableReferences),
          Finding,
          PrefetchHooks Function({bool examinationId})
        > {
  $$FindingsTableTableManager(_$AppDatabase db, $FindingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FindingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FindingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FindingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> examinationId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FindingsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                examinationId: examinationId,
                itemId: itemId,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String examinationId,
                required String itemId,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => FindingsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                examinationId: examinationId,
                itemId: itemId,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$FindingsTable, Finding>(table), $$FindingsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({examinationId = false}) {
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
                    if (examinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examinationId,
                        referencedTable: $$FindingsTableReferences._examinationIdTable(db),
                        referencedColumn: $$FindingsTableReferences._examinationIdTable(db).id,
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

typedef $$FindingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FindingsTable,
      Finding,
      $$FindingsTableFilterComposer,
      $$FindingsTableOrderingComposer,
      $$FindingsTableAnnotationComposer,
      $$FindingsTableCreateCompanionBuilder,
      $$FindingsTableUpdateCompanionBuilder,
      (Finding, $$FindingsTableReferences),
      Finding,
      PrefetchHooks Function({bool examinationId})
    >;
typedef $$MeasurementsTableCreateCompanionBuilder = MeasurementsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  Value<String?> examinationId,
  required DateTime date,
  Value<int?> weightG,
  Value<int?> lengthMm,
  Value<int?> headMm,
  Value<int> rowid,
});
typedef $$MeasurementsTableUpdateCompanionBuilder = MeasurementsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<String?> examinationId,
  Value<DateTime> date,
  Value<int?> weightG,
  Value<int?> lengthMm,
  Value<int?> headMm,
  Value<int> rowid,
});

final class $$MeasurementsTableReferences extends BaseReferences<_$AppDatabase, $MeasurementsTable, Measurement> {
  $$MeasurementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('measurements__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ExaminationsTable _examinationIdTable(_$AppDatabase db) =>
      db.examinations.createAlias('measurements__examination_id__examinations__id');

  $$ExaminationsTableProcessedTableManager? get examinationId {
    final $_column = $_itemColumn<String>('examination_id');
    if ($_column == null) return null;
    final manager = $$ExaminationsTableTableManager($_db, $_db.examinations).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MeasurementsTableFilterComposer extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weightG =>
      $composableBuilder(column: $table.weightG, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lengthMm =>
      $composableBuilder(column: $table.lengthMm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get headMm =>
      $composableBuilder(column: $table.headMm, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableFilterComposer get examinationId {
    final $$ExaminationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableFilterComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableOrderingComposer extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weightG =>
      $composableBuilder(column: $table.weightG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lengthMm =>
      $composableBuilder(column: $table.lengthMm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get headMm =>
      $composableBuilder(column: $table.headMm, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableOrderingComposer get examinationId {
    final $$ExaminationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableOrderingComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableAnnotationComposer extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get weightG => $composableBuilder(column: $table.weightG, builder: (column) => column);

  GeneratedColumn<int> get lengthMm => $composableBuilder(column: $table.lengthMm, builder: (column) => column);

  GeneratedColumn<int> get headMm => $composableBuilder(column: $table.headMm, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableAnnotationComposer get examinationId {
    final $$ExaminationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableAnnotationComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementsTable,
          Measurement,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (Measurement, $$MeasurementsTableReferences),
          Measurement,
          PrefetchHooks Function({bool childId, bool examinationId})
        > {
  $$MeasurementsTableTableManager(_$AppDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String?> examinationId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int?> weightG = const Value.absent(),
                Value<int?> lengthMm = const Value.absent(),
                Value<int?> headMm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examinationId: examinationId,
                date: date,
                weightG: weightG,
                lengthMm: lengthMm,
                headMm: headMm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                Value<String?> examinationId = const Value.absent(),
                required DateTime date,
                Value<int?> weightG = const Value.absent(),
                Value<int?> lengthMm = const Value.absent(),
                Value<int?> headMm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examinationId: examinationId,
                date: date,
                weightG: weightG,
                lengthMm: lengthMm,
                headMm: headMm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$MeasurementsTable, Measurement>(table), $$MeasurementsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, examinationId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$MeasurementsTableReferences._childIdTable(db),
                        referencedColumn: $$MeasurementsTableReferences._childIdTable(db).id,
                      ) as T;
                    }
                    if (examinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examinationId,
                        referencedTable: $$MeasurementsTableReferences._examinationIdTable(db),
                        referencedColumn: $$MeasurementsTableReferences._examinationIdTable(db).id,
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

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementsTable,
      Measurement,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (Measurement, $$MeasurementsTableReferences),
      Measurement,
      PrefetchHooks Function({bool childId, bool examinationId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder = AttachmentsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  Value<String?> examinationId,
  Value<String?> pageType,
  required String fileName,
  required String sha256,
  Value<String?> ocrText,
  Value<int> rowid,
});
typedef $$AttachmentsTableUpdateCompanionBuilder = AttachmentsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<String?> examinationId,
  Value<String?> pageType,
  Value<String> fileName,
  Value<String> sha256,
  Value<String?> ocrText,
  Value<int> rowid,
});

final class $$AttachmentsTableReferences extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('attachments__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ExaminationsTable _examinationIdTable(_$AppDatabase db) =>
      db.examinations.createAlias('attachments__examination_id__examinations__id');

  $$ExaminationsTableProcessedTableManager? get examinationId {
    final $_column = $_itemColumn<String>('examination_id');
    if ($_column == null) return null;
    final manager = $$ExaminationsTableTableManager($_db, $_db.examinations).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_examinationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AttachmentsTableFilterComposer extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pageType =>
      $composableBuilder(column: $table.pageType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ocrText =>
      $composableBuilder(column: $table.ocrText, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableFilterComposer get examinationId {
    final $$ExaminationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableFilterComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pageType =>
      $composableBuilder(column: $table.pageType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ocrText =>
      $composableBuilder(column: $table.ocrText, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableOrderingComposer get examinationId {
    final $$ExaminationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableOrderingComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get pageType => $composableBuilder(column: $table.pageType, builder: (column) => column);

  GeneratedColumn<String> get fileName => $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get sha256 => $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get ocrText => $composableBuilder(column: $table.ocrText, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExaminationsTableAnnotationComposer get examinationId {
    final $$ExaminationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.examinationId,
      referencedTable: $db.examinations,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ExaminationsTableAnnotationComposer(
            $db: $db,
            $table: $db.examinations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool childId, bool examinationId})
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String?> examinationId = const Value.absent(),
                Value<String?> pageType = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String?> ocrText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examinationId: examinationId,
                pageType: pageType,
                fileName: fileName,
                sha256: sha256,
                ocrText: ocrText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                Value<String?> examinationId = const Value.absent(),
                Value<String?> pageType = const Value.absent(),
                required String fileName,
                required String sha256,
                Value<String?> ocrText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examinationId: examinationId,
                pageType: pageType,
                fileName: fileName,
                sha256: sha256,
                ocrText: ocrText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable<$AttachmentsTable, Attachment>(table), $$AttachmentsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false, examinationId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$AttachmentsTableReferences._childIdTable(db),
                        referencedColumn: $$AttachmentsTableReferences._childIdTable(db).id,
                      ) as T;
                    }
                    if (examinationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.examinationId,
                        referencedTable: $$AttachmentsTableReferences._examinationIdTable(db),
                        referencedColumn: $$AttachmentsTableReferences._examinationIdTable(db).id,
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

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool childId, bool examinationId})
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  Value<String?> examId,
  required String body,
  Value<bool> done,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<String?> examId,
  Value<String> body,
  Value<bool> done,
  Value<int> rowid,
});

final class $$NotesTableReferences extends BaseReferences<_$AppDatabase, $NotesTable, Note> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) => db.children.createAlias('notes__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get done => $composableBuilder(column: $table.done, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableOrderingComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get examId => $composableBuilder(column: $table.examId, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get done => $composableBuilder(column: $table.done, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, $$NotesTableReferences),
          Note,
          PrefetchHooks Function({bool childId})
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<String?> examId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examId: examId,
                body: body,
                done: done,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                Value<String?> examId = const Value.absent(),
                required String body,
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                examId: examId,
                body: body,
                done: done,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$NotesTable, Note>(table), $$NotesTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$NotesTableReferences._childIdTable(db),
                        referencedColumn: $$NotesTableReferences._childIdTable(db).id,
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

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, $$NotesTableReferences),
      Note,
      PrefetchHooks Function({bool childId})
    >;
typedef $$StoolObservationsTableCreateCompanionBuilder = StoolObservationsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  required DateTime date,
  required int colorIndex,
  Value<String?> comment,
  Value<int> rowid,
});
typedef $$StoolObservationsTableUpdateCompanionBuilder = StoolObservationsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<DateTime> date,
  Value<int> colorIndex,
  Value<String?> comment,
  Value<int> rowid,
});

final class $$StoolObservationsTableReferences
    extends BaseReferences<_$AppDatabase, $StoolObservationsTable, StoolObservation> {
  $$StoolObservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('stool_observations__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StoolObservationsTableFilterComposer extends Composer<_$AppDatabase, $StoolObservationsTable> {
  $$StoolObservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorIndex =>
      $composableBuilder(column: $table.colorIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoolObservationsTableOrderingComposer extends Composer<_$AppDatabase, $StoolObservationsTable> {
  $$StoolObservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorIndex =>
      $composableBuilder(column: $table.colorIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoolObservationsTableAnnotationComposer extends Composer<_$AppDatabase, $StoolObservationsTable> {
  $$StoolObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(column: $table.colorIndex, builder: (column) => column);

  GeneratedColumn<String> get comment => $composableBuilder(column: $table.comment, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoolObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoolObservationsTable,
          StoolObservation,
          $$StoolObservationsTableFilterComposer,
          $$StoolObservationsTableOrderingComposer,
          $$StoolObservationsTableAnnotationComposer,
          $$StoolObservationsTableCreateCompanionBuilder,
          $$StoolObservationsTableUpdateCompanionBuilder,
          (StoolObservation, $$StoolObservationsTableReferences),
          StoolObservation,
          PrefetchHooks Function({bool childId})
        > {
  $$StoolObservationsTableTableManager(_$AppDatabase db, $StoolObservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoolObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoolObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoolObservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoolObservationsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                colorIndex: colorIndex,
                comment: comment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                required DateTime date,
                required int colorIndex,
                Value<String?> comment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoolObservationsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                colorIndex: colorIndex,
                comment: comment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoolObservationsTable, StoolObservation>(table),
                  $$StoolObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$StoolObservationsTableReferences._childIdTable(db),
                        referencedColumn: $$StoolObservationsTableReferences._childIdTable(db).id,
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

typedef $$StoolObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoolObservationsTable,
      StoolObservation,
      $$StoolObservationsTableFilterComposer,
      $$StoolObservationsTableOrderingComposer,
      $$StoolObservationsTableAnnotationComposer,
      $$StoolObservationsTableCreateCompanionBuilder,
      $$StoolObservationsTableUpdateCompanionBuilder,
      (StoolObservation, $$StoolObservationsTableReferences),
      StoolObservation,
      PrefetchHooks Function({bool childId})
    >;
typedef $$TeethTableCreateCompanionBuilder = TeethCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  required int fdi,
  Value<DateTime?> eruptedDate,
  Value<int> rowid,
});
typedef $$TeethTableUpdateCompanionBuilder = TeethCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<int> fdi,
  Value<DateTime?> eruptedDate,
  Value<int> rowid,
});

final class $$TeethTableReferences extends BaseReferences<_$AppDatabase, $TeethTable, Tooth> {
  $$TeethTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) => db.children.createAlias('teeth__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TeethTableFilterComposer extends Composer<_$AppDatabase, $TeethTable> {
  $$TeethTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fdi => $composableBuilder(column: $table.fdi, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get eruptedDate =>
      $composableBuilder(column: $table.eruptedDate, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeethTableOrderingComposer extends Composer<_$AppDatabase, $TeethTable> {
  $$TeethTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fdi => $composableBuilder(column: $table.fdi, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get eruptedDate =>
      $composableBuilder(column: $table.eruptedDate, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeethTableAnnotationComposer extends Composer<_$AppDatabase, $TeethTable> {
  $$TeethTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get fdi => $composableBuilder(column: $table.fdi, builder: (column) => column);

  GeneratedColumn<DateTime> get eruptedDate =>
      $composableBuilder(column: $table.eruptedDate, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeethTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeethTable,
          Tooth,
          $$TeethTableFilterComposer,
          $$TeethTableOrderingComposer,
          $$TeethTableAnnotationComposer,
          $$TeethTableCreateCompanionBuilder,
          $$TeethTableUpdateCompanionBuilder,
          (Tooth, $$TeethTableReferences),
          Tooth,
          PrefetchHooks Function({bool childId})
        > {
  $$TeethTableTableManager(_$AppDatabase db, $TeethTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TeethTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TeethTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TeethTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<int> fdi = const Value.absent(),
                Value<DateTime?> eruptedDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeethCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                fdi: fdi,
                eruptedDate: eruptedDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                required int fdi,
                Value<DateTime?> eruptedDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeethCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                fdi: fdi,
                eruptedDate: eruptedDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$TeethTable, Tooth>(table), $$TeethTableReferences(db, table, e))).toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$TeethTableReferences._childIdTable(db),
                        referencedColumn: $$TeethTableReferences._childIdTable(db).id,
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

typedef $$TeethTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeethTable,
      Tooth,
      $$TeethTableFilterComposer,
      $$TeethTableOrderingComposer,
      $$TeethTableAnnotationComposer,
      $$TeethTableCreateCompanionBuilder,
      $$TeethTableUpdateCompanionBuilder,
      (Tooth, $$TeethTableReferences),
      Tooth,
      PrefetchHooks Function({bool childId})
    >;
typedef $$VaccinationsTableCreateCompanionBuilder = VaccinationsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  required DateTime date,
  required String vaccine,
  Value<String?> productName,
  Value<String?> batchNumber,
  Value<String?> practiceName,
  Value<String?> note,
  Value<String> source,
  Value<int> rowid,
});
typedef $$VaccinationsTableUpdateCompanionBuilder = VaccinationsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<DateTime> date,
  Value<String> vaccine,
  Value<String?> productName,
  Value<String?> batchNumber,
  Value<String?> practiceName,
  Value<String?> note,
  Value<String> source,
  Value<int> rowid,
});

final class $$VaccinationsTableReferences extends BaseReferences<_$AppDatabase, $VaccinationsTable, Vaccination> {
  $$VaccinationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('vaccinations__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$VaccinationsTableFilterComposer extends Composer<_$AppDatabase, $VaccinationsTable> {
  $$VaccinationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vaccine =>
      $composableBuilder(column: $table.vaccine, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productName =>
      $composableBuilder(column: $table.productName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get batchNumber =>
      $composableBuilder(column: $table.batchNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationsTableOrderingComposer extends Composer<_$AppDatabase, $VaccinationsTable> {
  $$VaccinationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vaccine =>
      $composableBuilder(column: $table.vaccine, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productName =>
      $composableBuilder(column: $table.productName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get batchNumber =>
      $composableBuilder(column: $table.batchNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationsTableAnnotationComposer extends Composer<_$AppDatabase, $VaccinationsTable> {
  $$VaccinationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get vaccine => $composableBuilder(column: $table.vaccine, builder: (column) => column);

  GeneratedColumn<String> get productName =>
      $composableBuilder(column: $table.productName, builder: (column) => column);

  GeneratedColumn<String> get batchNumber =>
      $composableBuilder(column: $table.batchNumber, builder: (column) => column);

  GeneratedColumn<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaccinationsTable,
          Vaccination,
          $$VaccinationsTableFilterComposer,
          $$VaccinationsTableOrderingComposer,
          $$VaccinationsTableAnnotationComposer,
          $$VaccinationsTableCreateCompanionBuilder,
          $$VaccinationsTableUpdateCompanionBuilder,
          (Vaccination, $$VaccinationsTableReferences),
          Vaccination,
          PrefetchHooks Function({bool childId})
        > {
  $$VaccinationsTableTableManager(_$AppDatabase db, $VaccinationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$VaccinationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$VaccinationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$VaccinationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> vaccine = const Value.absent(),
                Value<String?> productName = const Value.absent(),
                Value<String?> batchNumber = const Value.absent(),
                Value<String?> practiceName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaccinationsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                vaccine: vaccine,
                productName: productName,
                batchNumber: batchNumber,
                practiceName: practiceName,
                note: note,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                required DateTime date,
                required String vaccine,
                Value<String?> productName = const Value.absent(),
                Value<String?> batchNumber = const Value.absent(),
                Value<String?> practiceName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaccinationsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                vaccine: vaccine,
                productName: productName,
                batchNumber: batchNumber,
                practiceName: practiceName,
                note: note,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$VaccinationsTable, Vaccination>(table), $$VaccinationsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$VaccinationsTableReferences._childIdTable(db),
                        referencedColumn: $$VaccinationsTableReferences._childIdTable(db).id,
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

typedef $$VaccinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaccinationsTable,
      Vaccination,
      $$VaccinationsTableFilterComposer,
      $$VaccinationsTableOrderingComposer,
      $$VaccinationsTableAnnotationComposer,
      $$VaccinationsTableCreateCompanionBuilder,
      $$VaccinationsTableUpdateCompanionBuilder,
      (Vaccination, $$VaccinationsTableReferences),
      Vaccination,
      PrefetchHooks Function({bool childId})
    >;
typedef $$VaccinationAppointmentsTableCreateCompanionBuilder = VaccinationAppointmentsCompanion Function({
  required String id,
  required DateTime createdAt,
  required String updatedAt,
  Value<DateTime?> deletedAt,
  required String childId,
  required DateTime date,
  Value<String?> time,
  required String doses,
  Value<String?> practiceName,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$VaccinationAppointmentsTableUpdateCompanionBuilder = VaccinationAppointmentsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<String> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> childId,
  Value<DateTime> date,
  Value<String?> time,
  Value<String> doses,
  Value<String?> practiceName,
  Value<String?> note,
  Value<int> rowid,
});

final class $$VaccinationAppointmentsTableReferences
    extends BaseReferences<_$AppDatabase, $VaccinationAppointmentsTable, VaccinationAppointment> {
  $$VaccinationAppointmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChildrenTable _childIdTable(_$AppDatabase db) =>
      db.children.createAlias('vaccination_appointments__child_id__children__id');

  $$ChildrenTableProcessedTableManager get childId {
    final $_column = $_itemColumn<String>('child_id')!;

    final manager = $$ChildrenTableTableManager($_db, $_db.children).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$VaccinationAppointmentsTableFilterComposer extends Composer<_$AppDatabase, $VaccinationAppointmentsTable> {
  $$VaccinationAppointmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get time => $composableBuilder(column: $table.time, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get doses =>
      $composableBuilder(column: $table.doses, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  $$ChildrenTableFilterComposer get childId {
    final $$ChildrenTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableFilterComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationAppointmentsTableOrderingComposer extends Composer<_$AppDatabase, $VaccinationAppointmentsTable> {
  $$VaccinationAppointmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get doses =>
      $composableBuilder(column: $table.doses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  $$ChildrenTableOrderingComposer get childId {
    final $$ChildrenTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableOrderingComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationAppointmentsTableAnnotationComposer extends Composer<_$AppDatabase, $VaccinationAppointmentsTable> {
  $$VaccinationAppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt => $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get time => $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get doses => $composableBuilder(column: $table.doses, builder: (column) => column);

  GeneratedColumn<String> get practiceName =>
      $composableBuilder(column: $table.practiceName, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  $$ChildrenTableAnnotationComposer get childId {
    final $$ChildrenTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childId,
      referencedTable: $db.children,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ChildrenTableAnnotationComposer(
            $db: $db,
            $table: $db.children,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VaccinationAppointmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaccinationAppointmentsTable,
          VaccinationAppointment,
          $$VaccinationAppointmentsTableFilterComposer,
          $$VaccinationAppointmentsTableOrderingComposer,
          $$VaccinationAppointmentsTableAnnotationComposer,
          $$VaccinationAppointmentsTableCreateCompanionBuilder,
          $$VaccinationAppointmentsTableUpdateCompanionBuilder,
          (VaccinationAppointment, $$VaccinationAppointmentsTableReferences),
          VaccinationAppointment,
          PrefetchHooks Function({bool childId})
        > {
  $$VaccinationAppointmentsTableTableManager(_$AppDatabase db, $VaccinationAppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$VaccinationAppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$VaccinationAppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$VaccinationAppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> childId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> time = const Value.absent(),
                Value<String> doses = const Value.absent(),
                Value<String?> practiceName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaccinationAppointmentsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                time: time,
                doses: doses,
                practiceName: practiceName,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                required String childId,
                required DateTime date,
                Value<String?> time = const Value.absent(),
                required String doses,
                Value<String?> practiceName = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaccinationAppointmentsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                childId: childId,
                date: date,
                time: time,
                doses: doses,
                practiceName: practiceName,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaccinationAppointmentsTable, VaccinationAppointment>(table),
                  $$VaccinationAppointmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({childId = false}) {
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
                    if (childId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.childId,
                        referencedTable: $$VaccinationAppointmentsTableReferences._childIdTable(db),
                        referencedColumn: $$VaccinationAppointmentsTableReferences._childIdTable(db).id,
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

typedef $$VaccinationAppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaccinationAppointmentsTable,
      VaccinationAppointment,
      $$VaccinationAppointmentsTableFilterComposer,
      $$VaccinationAppointmentsTableOrderingComposer,
      $$VaccinationAppointmentsTableAnnotationComposer,
      $$VaccinationAppointmentsTableCreateCompanionBuilder,
      $$VaccinationAppointmentsTableUpdateCompanionBuilder,
      (VaccinationAppointment, $$VaccinationAppointmentsTableReferences),
      VaccinationAppointment,
      PrefetchHooks Function({bool childId})
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String entity,
  required String entityId,
  required String op,
  required String payload,
  required String hlc,
  Value<String?> fieldHlc,
  Value<bool> synced,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> entity,
  Value<String> entityId,
  Value<String> op,
  Value<String> payload,
  Value<String> hlc,
  Value<String?> fieldHlc,
  Value<bool> synced,
});

class $$OutboxTableFilterComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get op => $composableBuilder(column: $table.op, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fieldHlc =>
      $composableBuilder(column: $table.fieldHlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get op => $composableBuilder(column: $table.op, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fieldHlc =>
      $composableBuilder(column: $table.fieldHlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get entity => $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId => $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op => $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get payload => $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get fieldHlc => $composableBuilder(column: $table.fieldHlc, builder: (column) => column);

  GeneratedColumn<bool> get synced => $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxEntry,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxEntry, BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>),
          OutboxEntry,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String?> fieldHlc = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                entity: entity,
                entityId: entityId,
                op: op,
                payload: payload,
                hlc: hlc,
                fieldHlc: fieldHlc,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String entity,
                required String entityId,
                required String op,
                required String payload,
                required String hlc,
                Value<String?> fieldHlc = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => OutboxCompanion.insert(
                seq: seq,
                entity: entity,
                entityId: entityId,
                op: op,
                payload: payload,
                hlc: hlc,
                fieldHlc: fieldHlc,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxEntry>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>(db, table, e),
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
      OutboxEntry,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxEntry, BaseReferences<_$AppDatabase, $OutboxTable, OutboxEntry>),
      OutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db, _db.children);
  $$ExaminationsTableTableManager get examinations => $$ExaminationsTableTableManager(_db, _db.examinations);
  $$FindingsTableTableManager get findings => $$FindingsTableTableManager(_db, _db.findings);
  $$MeasurementsTableTableManager get measurements => $$MeasurementsTableTableManager(_db, _db.measurements);
  $$AttachmentsTableTableManager get attachments => $$AttachmentsTableTableManager(_db, _db.attachments);
  $$NotesTableTableManager get notes => $$NotesTableTableManager(_db, _db.notes);
  $$StoolObservationsTableTableManager get stoolObservations =>
      $$StoolObservationsTableTableManager(_db, _db.stoolObservations);
  $$TeethTableTableManager get teeth => $$TeethTableTableManager(_db, _db.teeth);
  $$VaccinationsTableTableManager get vaccinations => $$VaccinationsTableTableManager(_db, _db.vaccinations);
  $$VaccinationAppointmentsTableTableManager get vaccinationAppointments =>
      $$VaccinationAppointmentsTableTableManager(_db, _db.vaccinationAppointments);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
  $$SettingsTableTableManager get settings => $$SettingsTableTableManager(_db, _db.settings);
}
