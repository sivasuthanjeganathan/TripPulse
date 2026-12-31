// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Trips extends Table with TableInfo<Trips, TripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Trips(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND instr(id, char(0)) = 0 AND id GLOB \'????????-????-4???-[89ab]???-????????????\' AND length("replace"(id, \'-\', \'\')) = 32 AND id NOT GLOB \'*[^0-9a-f-]*\')',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (trim(name, char(9, 10, 11, 12, 13, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8232, 8233, 8239, 8287, 12288, 65279)) <> \'\')',
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (trim(origin, char(9, 10, 11, 12, 13, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8232, 8233, 8239, 8287, 12288, 65279)) <> \'\')',
  );
  static const VerificationMeta _destinationMeta = const VerificationMeta(
    'destination',
  );
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
    'destination',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (trim(destination, char(9, 10, 11, 12, 13, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8232, 8233, 8239, 8287, 12288, 65279)) <> \'\')',
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, int> startDate =
      GeneratedColumn<int>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (start_date BETWEEN -719162 AND 100000000)',
      ).withConverter<CalendarDate>(Trips.$converterstartDate);
  late final GeneratedColumnWithTypeConverter<CalendarDate, int> endDate =
      GeneratedColumn<int>(
        'end_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (end_date BETWEEN start_date AND 100000000)',
      ).withConverter<CalendarDate>(Trips.$converterendDate);
  late final GeneratedColumnWithTypeConverter<TransportMode, String>
  transportMode = GeneratedColumn<String>(
    'transport_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (transport_mode IN (\'car\', \'van\', \'bus\', \'train\', \'motorcycle\'))',
  ).withConverter<TransportMode>(Trips.$convertertransportMode);
  static const VerificationMeta _groupSizeMeta = const VerificationMeta(
    'groupSize',
  );
  late final GeneratedColumn<int> groupSize = GeneratedColumn<int>(
    'group_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (group_size > 0)',
  );
  late final GeneratedColumnWithTypeConverter<BudgetLevel?, String> budget =
      GeneratedColumn<String>(
        'budget',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints:
            'CHECK (budget IN (\'low\', \'medium\', \'premium\'))',
      ).withConverter<BudgetLevel?>(Trips.$converterbudgetn);
  late final GeneratedColumnWithTypeConverter<TravelPace?, String> pace =
      GeneratedColumn<String>(
        'pace',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints:
            'CHECK (pace IN (\'relaxed\', \'balanced\', \'packed\'))',
      ).withConverter<TravelPace?>(Trips.$converterpacen);
  late final GeneratedColumnWithTypeConverter<Set<TravelInterest>, String>
  interests = GeneratedColumn<String>(
    'interests',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (json_valid(interests) AND json_type(interests) = \'array\')',
  ).withConverter<Set<TravelInterest>>(Trips.$converterinterests);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (created_at BETWEEN -8640000000000000000 AND 8640000000000000000)',
      ).withConverter<DateTime>(Trips.$convertercreatedAt);
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (updated_at BETWEEN created_at AND 8640000000000000000)',
      ).withConverter<DateTime>(Trips.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    origin,
    destination,
    startDate,
    endDate,
    transportMode,
    groupSize,
    budget,
    pace,
    interests,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripRow> instance, {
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
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    } else if (isInserting) {
      context.missing(_originMeta);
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
    if (data.containsKey('group_size')) {
      context.handle(
        _groupSizeMeta,
        groupSize.isAcceptableOrUnknown(data['group_size']!, _groupSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_groupSizeMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {startDate, id},
  ];
  @override
  TripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      )!,
      destination: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination'],
      )!,
      startDate: Trips.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      endDate: Trips.$converterendDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}end_date'],
        )!,
      ),
      transportMode: Trips.$convertertransportMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}transport_mode'],
        )!,
      ),
      groupSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_size'],
      )!,
      budget: Trips.$converterbudgetn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}budget'],
        ),
      ),
      pace: Trips.$converterpacen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pace'],
        ),
      ),
      interests: Trips.$converterinterests.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}interests'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: Trips.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: Trips.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  Trips createAlias(String alias) {
    return Trips(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, int> $converterstartDate =
      const CalendarDayConverter();
  static TypeConverter<CalendarDate, int> $converterendDate =
      const CalendarDayConverter();
  static TypeConverter<TransportMode, String> $convertertransportMode =
      transportConverter;
  static TypeConverter<BudgetLevel, String> $converterbudget = budgetConverter;
  static TypeConverter<BudgetLevel?, String?> $converterbudgetn =
      NullAwareTypeConverter.wrap($converterbudget);
  static TypeConverter<TravelPace, String> $converterpace = paceConverter;
  static TypeConverter<TravelPace?, String?> $converterpacen =
      NullAwareTypeConverter.wrap($converterpace);
  static TypeConverter<Set<TravelInterest>, String> $converterinterests =
      const InterestsConverter();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMicrosConverter();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMicrosConverter();
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['UNIQUE (start_date, id)'];
  @override
  bool get dontWriteConstraints => true;
}

class TripRow extends DataClass implements Insertable<TripRow> {
  final String id;
  final String name;
  final String origin;
  final String destination;

  /// Whole calendar days from 1970-01-01. Bounds are 0001-01-01 through
  /// Dart's final representable day, 275760-09-13.
  final CalendarDate startDate;
  final CalendarDate endDate;
  final TransportMode transportMode;
  final int groupSize;
  final BudgetLevel? budget;
  final TravelPace? pace;
  final Set<TravelInterest> interests;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TripRow({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.transportMode,
    required this.groupSize,
    this.budget,
    this.pace,
    required this.interests,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['origin'] = Variable<String>(origin);
    map['destination'] = Variable<String>(destination);
    {
      map['start_date'] = Variable<int>(
        Trips.$converterstartDate.toSql(startDate),
      );
    }
    {
      map['end_date'] = Variable<int>(Trips.$converterendDate.toSql(endDate));
    }
    {
      map['transport_mode'] = Variable<String>(
        Trips.$convertertransportMode.toSql(transportMode),
      );
    }
    map['group_size'] = Variable<int>(groupSize);
    if (!nullToAbsent || budget != null) {
      map['budget'] = Variable<String>(Trips.$converterbudgetn.toSql(budget));
    }
    if (!nullToAbsent || pace != null) {
      map['pace'] = Variable<String>(Trips.$converterpacen.toSql(pace));
    }
    {
      map['interests'] = Variable<String>(
        Trips.$converterinterests.toSql(interests),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['created_at'] = Variable<int>(
        Trips.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        Trips.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      name: Value(name),
      origin: Value(origin),
      destination: Value(destination),
      startDate: Value(startDate),
      endDate: Value(endDate),
      transportMode: Value(transportMode),
      groupSize: Value(groupSize),
      budget: budget == null && nullToAbsent
          ? const Value.absent()
          : Value(budget),
      pace: pace == null && nullToAbsent ? const Value.absent() : Value(pace),
      interests: Value(interests),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      origin: serializer.fromJson<String>(json['origin']),
      destination: serializer.fromJson<String>(json['destination']),
      startDate: serializer.fromJson<CalendarDate>(json['start_date']),
      endDate: serializer.fromJson<CalendarDate>(json['end_date']),
      transportMode: serializer.fromJson<TransportMode>(json['transport_mode']),
      groupSize: serializer.fromJson<int>(json['group_size']),
      budget: serializer.fromJson<BudgetLevel?>(json['budget']),
      pace: serializer.fromJson<TravelPace?>(json['pace']),
      interests: serializer.fromJson<Set<TravelInterest>>(json['interests']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'origin': serializer.toJson<String>(origin),
      'destination': serializer.toJson<String>(destination),
      'start_date': serializer.toJson<CalendarDate>(startDate),
      'end_date': serializer.toJson<CalendarDate>(endDate),
      'transport_mode': serializer.toJson<TransportMode>(transportMode),
      'group_size': serializer.toJson<int>(groupSize),
      'budget': serializer.toJson<BudgetLevel?>(budget),
      'pace': serializer.toJson<TravelPace?>(pace),
      'interests': serializer.toJson<Set<TravelInterest>>(interests),
      'notes': serializer.toJson<String?>(notes),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TripRow copyWith({
    String? id,
    String? name,
    String? origin,
    String? destination,
    CalendarDate? startDate,
    CalendarDate? endDate,
    TransportMode? transportMode,
    int? groupSize,
    Value<BudgetLevel?> budget = const Value.absent(),
    Value<TravelPace?> pace = const Value.absent(),
    Set<TravelInterest>? interests,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TripRow(
    id: id ?? this.id,
    name: name ?? this.name,
    origin: origin ?? this.origin,
    destination: destination ?? this.destination,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    transportMode: transportMode ?? this.transportMode,
    groupSize: groupSize ?? this.groupSize,
    budget: budget.present ? budget.value : this.budget,
    pace: pace.present ? pace.value : this.pace,
    interests: interests ?? this.interests,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TripRow copyWithCompanion(TripsCompanion data) {
    return TripRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      origin: data.origin.present ? data.origin.value : this.origin,
      destination: data.destination.present
          ? data.destination.value
          : this.destination,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      transportMode: data.transportMode.present
          ? data.transportMode.value
          : this.transportMode,
      groupSize: data.groupSize.present ? data.groupSize.value : this.groupSize,
      budget: data.budget.present ? data.budget.value : this.budget,
      pace: data.pace.present ? data.pace.value : this.pace,
      interests: data.interests.present ? data.interests.value : this.interests,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('origin: $origin, ')
          ..write('destination: $destination, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('transportMode: $transportMode, ')
          ..write('groupSize: $groupSize, ')
          ..write('budget: $budget, ')
          ..write('pace: $pace, ')
          ..write('interests: $interests, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    origin,
    destination,
    startDate,
    endDate,
    transportMode,
    groupSize,
    budget,
    pace,
    interests,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.origin == this.origin &&
          other.destination == this.destination &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.transportMode == this.transportMode &&
          other.groupSize == this.groupSize &&
          other.budget == this.budget &&
          other.pace == this.pace &&
          other.interests == this.interests &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TripsCompanion extends UpdateCompanion<TripRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> origin;
  final Value<String> destination;
  final Value<CalendarDate> startDate;
  final Value<CalendarDate> endDate;
  final Value<TransportMode> transportMode;
  final Value<int> groupSize;
  final Value<BudgetLevel?> budget;
  final Value<TravelPace?> pace;
  final Value<Set<TravelInterest>> interests;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.origin = const Value.absent(),
    this.destination = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.transportMode = const Value.absent(),
    this.groupSize = const Value.absent(),
    this.budget = const Value.absent(),
    this.pace = const Value.absent(),
    this.interests = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripsCompanion.insert({
    required String id,
    required String name,
    required String origin,
    required String destination,
    required CalendarDate startDate,
    required CalendarDate endDate,
    required TransportMode transportMode,
    required int groupSize,
    this.budget = const Value.absent(),
    this.pace = const Value.absent(),
    required Set<TravelInterest> interests,
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       origin = Value(origin),
       destination = Value(destination),
       startDate = Value(startDate),
       endDate = Value(endDate),
       transportMode = Value(transportMode),
       groupSize = Value(groupSize),
       interests = Value(interests),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TripRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? origin,
    Expression<String>? destination,
    Expression<int>? startDate,
    Expression<int>? endDate,
    Expression<String>? transportMode,
    Expression<int>? groupSize,
    Expression<String>? budget,
    Expression<String>? pace,
    Expression<String>? interests,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (origin != null) 'origin': origin,
      if (destination != null) 'destination': destination,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (transportMode != null) 'transport_mode': transportMode,
      if (groupSize != null) 'group_size': groupSize,
      if (budget != null) 'budget': budget,
      if (pace != null) 'pace': pace,
      if (interests != null) 'interests': interests,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? origin,
    Value<String>? destination,
    Value<CalendarDate>? startDate,
    Value<CalendarDate>? endDate,
    Value<TransportMode>? transportMode,
    Value<int>? groupSize,
    Value<BudgetLevel?>? budget,
    Value<TravelPace?>? pace,
    Value<Set<TravelInterest>>? interests,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      transportMode: transportMode ?? this.transportMode,
      groupSize: groupSize ?? this.groupSize,
      budget: budget ?? this.budget,
      pace: pace ?? this.pace,
      interests: interests ?? this.interests,
      notes: notes ?? this.notes,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(
        Trips.$converterstartDate.toSql(startDate.value),
      );
    }
    if (endDate.present) {
      map['end_date'] = Variable<int>(
        Trips.$converterendDate.toSql(endDate.value),
      );
    }
    if (transportMode.present) {
      map['transport_mode'] = Variable<String>(
        Trips.$convertertransportMode.toSql(transportMode.value),
      );
    }
    if (groupSize.present) {
      map['group_size'] = Variable<int>(groupSize.value);
    }
    if (budget.present) {
      map['budget'] = Variable<String>(
        Trips.$converterbudgetn.toSql(budget.value),
      );
    }
    if (pace.present) {
      map['pace'] = Variable<String>(Trips.$converterpacen.toSql(pace.value));
    }
    if (interests.present) {
      map['interests'] = Variable<String>(
        Trips.$converterinterests.toSql(interests.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        Trips.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        Trips.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('origin: $origin, ')
          ..write('destination: $destination, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('transportMode: $transportMode, ')
          ..write('groupSize: $groupSize, ')
          ..write('budget: $budget, ')
          ..write('pace: $pace, ')
          ..write('interests: $interests, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TripStops extends Table with TableInfo<TripStops, TripStopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TripStops(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND instr(id, char(0)) = 0 AND id GLOB \'????????-????-4???-[89ab]???-????????????\' AND length("replace"(id, \'-\', \'\')) = 32 AND id NOT GLOB \'*[^0-9a-f-]*\')',
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES trips(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (trim(name, char(9, 10, 11, 12, 13, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8232, 8233, 8239, 8287, 12288, 65279)) <> \'\')',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position >= 0)',
  );
  late final GeneratedColumnWithTypeConverter<double?, double> latitude =
      GeneratedColumn<double>(
        'latitude',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (latitude BETWEEN -90 AND 90)',
      ).withConverter<double?>(TripStops.$converterlatituden);
  late final GeneratedColumnWithTypeConverter<double?, double> longitude =
      GeneratedColumn<double>(
        'longitude',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (longitude BETWEEN -180 AND 180)',
      ).withConverter<double?>(TripStops.$converterlongituden);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    name,
    position,
    latitude,
    longitude,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripStopRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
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
  TripStopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripStopRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      latitude: TripStops.$converterlatituden.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}latitude'],
        ),
      ),
      longitude: TripStops.$converterlongituden.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}longitude'],
        ),
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  TripStops createAlias(String alias) {
    return TripStops(attachedDatabase, alias);
  }

  static TypeConverter<double, double> $converterlatitude =
      const CoordinateConverter();
  static TypeConverter<double?, double?> $converterlatituden =
      NullAwareTypeConverter.wrap($converterlatitude);
  static TypeConverter<double, double> $converterlongitude =
      const CoordinateConverter();
  static TypeConverter<double?, double?> $converterlongituden =
      NullAwareTypeConverter.wrap($converterlongitude);
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK ((latitude IS NULL) = (longitude IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TripStopRow extends DataClass implements Insertable<TripStopRow> {
  final String id;
  final String tripId;
  final String name;
  final int position;
  final double? latitude;
  final double? longitude;
  final String? notes;
  const TripStopRow({
    required this.id,
    required this.tripId,
    required this.name,
    required this.position,
    this.latitude,
    this.longitude,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(
        TripStops.$converterlatituden.toSql(latitude),
      );
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(
        TripStops.$converterlongituden.toSql(longitude),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  TripStopsCompanion toCompanion(bool nullToAbsent) {
    return TripStopsCompanion(
      id: Value(id),
      tripId: Value(tripId),
      name: Value(name),
      position: Value(position),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory TripStopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripStopRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['trip_id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trip_id': serializer.toJson<String>(tripId),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  TripStopRow copyWith({
    String? id,
    String? tripId,
    String? name,
    int? position,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => TripStopRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    name: name ?? this.name,
    position: position ?? this.position,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    notes: notes.present ? notes.value : this.notes,
  );
  TripStopRow copyWithCompanion(TripStopsCompanion data) {
    return TripStopRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripStopRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tripId, name, position, latitude, longitude, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripStopRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.name == this.name &&
          other.position == this.position &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.notes == this.notes);
}

class TripStopsCompanion extends UpdateCompanion<TripStopRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> name;
  final Value<int> position;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> notes;
  final Value<int> rowid;
  const TripStopsCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripStopsCompanion.insert({
    required String id,
    required String tripId,
    required String name,
    required int position,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       name = Value(name),
       position = Value(position);
  static Insertable<TripStopRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripStopsCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? name,
    Value<int>? position,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return TripStopsCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      position: position ?? this.position,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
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
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(
        TripStops.$converterlatituden.toSql(latitude.value),
      );
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(
        TripStops.$converterlongituden.toSql(longitude.value),
      );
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
    return (StringBuffer('TripStopsCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ItineraryDays extends Table
    with TableInfo<ItineraryDays, ItineraryDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryDays(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND instr(id, char(0)) = 0 AND id GLOB \'????????-????-4???-[89ab]???-????????????\' AND length("replace"(id, \'-\', \'\')) = 32 AND id NOT GLOB \'*[^0-9a-f-]*\')',
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (date BETWEEN -719162 AND 100000000)',
      ).withConverter<CalendarDate>(ItineraryDays.$converterdate);
  static const VerificationMeta _dayNumberMeta = const VerificationMeta(
    'dayNumber',
  );
  late final GeneratedColumn<int> dayNumber = GeneratedColumn<int>(
    'day_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (day_number > 0)',
  );
  static const VerificationMeta _expectedStartMeta = const VerificationMeta(
    'expectedStart',
  );
  late final GeneratedColumn<int> expectedStart = GeneratedColumn<int>(
    'expected_start',
    aliasedName,
    false,
    generatedAs: GeneratedAs(
      const CustomExpression('date - day_number + 1'),
      false,
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL GENERATED ALWAYS AS (date - day_number + 1) VIRTUAL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    date,
    dayNumber,
    expectedStart,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('day_number')) {
      context.handle(
        _dayNumberMeta,
        dayNumber.isAcceptableOrUnknown(data['day_number']!, _dayNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_dayNumberMeta);
    }
    if (data.containsKey('expected_start')) {
      context.handle(
        _expectedStartMeta,
        expectedStart.isAcceptableOrUnknown(
          data['expected_start']!,
          _expectedStartMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tripId, date},
    {tripId, dayNumber},
  ];
  @override
  ItineraryDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      date: ItineraryDays.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      dayNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_number'],
      )!,
      expectedStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_start'],
      )!,
    );
  }

  @override
  ItineraryDays createAlias(String alias) {
    return ItineraryDays(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, int> $converterdate =
      const CalendarDayConverter();
  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY (expected_start, trip_id) REFERENCES trips(start_date, id) ON DELETE CASCADE DEFERRABLE INITIALLY DEFERRED',
    'UNIQUE (trip_id, date)',
    'UNIQUE (trip_id, day_number)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ItineraryDayRow extends DataClass implements Insertable<ItineraryDayRow> {
  final String id;
  final String tripId;
  final CalendarDate date;
  final int dayNumber;

  /// At commit the start implied by each date and day number must match
  /// its trip. A start-date edit and explicit renumbering can share a transaction.
  final int expectedStart;
  const ItineraryDayRow({
    required this.id,
    required this.tripId,
    required this.date,
    required this.dayNumber,
    required this.expectedStart,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    {
      map['date'] = Variable<int>(ItineraryDays.$converterdate.toSql(date));
    }
    map['day_number'] = Variable<int>(dayNumber);
    return map;
  }

  ItineraryDaysCompanion toCompanion(bool nullToAbsent) {
    return ItineraryDaysCompanion(
      id: Value(id),
      tripId: Value(tripId),
      date: Value(date),
      dayNumber: Value(dayNumber),
    );
  }

  factory ItineraryDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryDayRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['trip_id']),
      date: serializer.fromJson<CalendarDate>(json['date']),
      dayNumber: serializer.fromJson<int>(json['day_number']),
      expectedStart: serializer.fromJson<int>(json['expected_start']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trip_id': serializer.toJson<String>(tripId),
      'date': serializer.toJson<CalendarDate>(date),
      'day_number': serializer.toJson<int>(dayNumber),
      'expected_start': serializer.toJson<int>(expectedStart),
    };
  }

  ItineraryDayRow copyWith({
    String? id,
    String? tripId,
    CalendarDate? date,
    int? dayNumber,
    int? expectedStart,
  }) => ItineraryDayRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    date: date ?? this.date,
    dayNumber: dayNumber ?? this.dayNumber,
    expectedStart: expectedStart ?? this.expectedStart,
  );
  @override
  String toString() {
    return (StringBuffer('ItineraryDayRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('date: $date, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('expectedStart: $expectedStart')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tripId, date, dayNumber, expectedStart);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryDayRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.date == this.date &&
          other.dayNumber == this.dayNumber &&
          other.expectedStart == this.expectedStart);
}

class ItineraryDaysCompanion extends UpdateCompanion<ItineraryDayRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<CalendarDate> date;
  final Value<int> dayNumber;
  final Value<int> rowid;
  const ItineraryDaysCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.date = const Value.absent(),
    this.dayNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryDaysCompanion.insert({
    required String id,
    required String tripId,
    required CalendarDate date,
    required int dayNumber,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       date = Value(date),
       dayNumber = Value(dayNumber);
  static Insertable<ItineraryDayRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<int>? date,
    Expression<int>? dayNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (date != null) 'date': date,
      if (dayNumber != null) 'day_number': dayNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryDaysCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<CalendarDate>? date,
    Value<int>? dayNumber,
    Value<int>? rowid,
  }) {
    return ItineraryDaysCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      date: date ?? this.date,
      dayNumber: dayNumber ?? this.dayNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        ItineraryDays.$converterdate.toSql(date.value),
      );
    }
    if (dayNumber.present) {
      map['day_number'] = Variable<int>(dayNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryDaysCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('date: $date, ')
          ..write('dayNumber: $dayNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ItineraryActivities extends Table
    with TableInfo<ItineraryActivities, ItineraryActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ItineraryActivities(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND instr(id, char(0)) = 0 AND id GLOB \'????????-????-4???-[89ab]???-????????????\' AND length("replace"(id, \'-\', \'\')) = 32 AND id NOT GLOB \'*[^0-9a-f-]*\')',
  );
  static const VerificationMeta _itineraryDayIdMeta = const VerificationMeta(
    'itineraryDayId',
  );
  late final GeneratedColumn<String> itineraryDayId = GeneratedColumn<String>(
    'itinerary_day_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES itinerary_days(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _tripStopIdMeta = const VerificationMeta(
    'tripStopId',
  );
  late final GeneratedColumn<String> tripStopId = GeneratedColumn<String>(
    'trip_stop_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES trip_stops(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (trim(title, char(9, 10, 11, 12, 13, 32, 133, 160, 5760, 8192, 8193, 8194, 8195, 8196, 8197, 8198, 8199, 8200, 8201, 8202, 8232, 8233, 8239, 8287, 12288, 65279)) <> \'\')',
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  late final GeneratedColumn<int> startTime = GeneratedColumn<int>(
    'start_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (start_time BETWEEN 0 AND 1439)',
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (duration_minutes > 0)',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (position >= 0)',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itineraryDayId,
    tripStopId,
    title,
    startTime,
    durationMinutes,
    position,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itinerary_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItineraryActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('itinerary_day_id')) {
      context.handle(
        _itineraryDayIdMeta,
        itineraryDayId.isAcceptableOrUnknown(
          data['itinerary_day_id']!,
          _itineraryDayIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itineraryDayIdMeta);
    }
    if (data.containsKey('trip_stop_id')) {
      context.handle(
        _tripStopIdMeta,
        tripStopId.isAcceptableOrUnknown(
          data['trip_stop_id']!,
          _tripStopIdMeta,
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
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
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
  ItineraryActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItineraryActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itineraryDayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}itinerary_day_id'],
      )!,
      tripStopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_stop_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_time'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  ItineraryActivities createAlias(String alias) {
    return ItineraryActivities(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ItineraryActivityRow extends DataClass
    implements Insertable<ItineraryActivityRow> {
  final String id;
  final String itineraryDayId;
  final String? tripStopId;
  final String title;
  final int? startTime;
  final int? durationMinutes;
  final int position;
  final String? notes;
  const ItineraryActivityRow({
    required this.id,
    required this.itineraryDayId,
    this.tripStopId,
    required this.title,
    this.startTime,
    this.durationMinutes,
    required this.position,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['itinerary_day_id'] = Variable<String>(itineraryDayId);
    if (!nullToAbsent || tripStopId != null) {
      map['trip_stop_id'] = Variable<String>(tripStopId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || startTime != null) {
      map['start_time'] = Variable<int>(startTime);
    }
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ItineraryActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ItineraryActivitiesCompanion(
      id: Value(id),
      itineraryDayId: Value(itineraryDayId),
      tripStopId: tripStopId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripStopId),
      title: Value(title),
      startTime: startTime == null && nullToAbsent
          ? const Value.absent()
          : Value(startTime),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
      position: Value(position),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory ItineraryActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItineraryActivityRow(
      id: serializer.fromJson<String>(json['id']),
      itineraryDayId: serializer.fromJson<String>(json['itinerary_day_id']),
      tripStopId: serializer.fromJson<String?>(json['trip_stop_id']),
      title: serializer.fromJson<String>(json['title']),
      startTime: serializer.fromJson<int?>(json['start_time']),
      durationMinutes: serializer.fromJson<int?>(json['duration_minutes']),
      position: serializer.fromJson<int>(json['position']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itinerary_day_id': serializer.toJson<String>(itineraryDayId),
      'trip_stop_id': serializer.toJson<String?>(tripStopId),
      'title': serializer.toJson<String>(title),
      'start_time': serializer.toJson<int?>(startTime),
      'duration_minutes': serializer.toJson<int?>(durationMinutes),
      'position': serializer.toJson<int>(position),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  ItineraryActivityRow copyWith({
    String? id,
    String? itineraryDayId,
    Value<String?> tripStopId = const Value.absent(),
    String? title,
    Value<int?> startTime = const Value.absent(),
    Value<int?> durationMinutes = const Value.absent(),
    int? position,
    Value<String?> notes = const Value.absent(),
  }) => ItineraryActivityRow(
    id: id ?? this.id,
    itineraryDayId: itineraryDayId ?? this.itineraryDayId,
    tripStopId: tripStopId.present ? tripStopId.value : this.tripStopId,
    title: title ?? this.title,
    startTime: startTime.present ? startTime.value : this.startTime,
    durationMinutes: durationMinutes.present
        ? durationMinutes.value
        : this.durationMinutes,
    position: position ?? this.position,
    notes: notes.present ? notes.value : this.notes,
  );
  ItineraryActivityRow copyWithCompanion(ItineraryActivitiesCompanion data) {
    return ItineraryActivityRow(
      id: data.id.present ? data.id.value : this.id,
      itineraryDayId: data.itineraryDayId.present
          ? data.itineraryDayId.value
          : this.itineraryDayId,
      tripStopId: data.tripStopId.present
          ? data.tripStopId.value
          : this.tripStopId,
      title: data.title.present ? data.title.value : this.title,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      position: data.position.present ? data.position.value : this.position,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItineraryActivityRow(')
          ..write('id: $id, ')
          ..write('itineraryDayId: $itineraryDayId, ')
          ..write('tripStopId: $tripStopId, ')
          ..write('title: $title, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('position: $position, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itineraryDayId,
    tripStopId,
    title,
    startTime,
    durationMinutes,
    position,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItineraryActivityRow &&
          other.id == this.id &&
          other.itineraryDayId == this.itineraryDayId &&
          other.tripStopId == this.tripStopId &&
          other.title == this.title &&
          other.startTime == this.startTime &&
          other.durationMinutes == this.durationMinutes &&
          other.position == this.position &&
          other.notes == this.notes);
}

class ItineraryActivitiesCompanion
    extends UpdateCompanion<ItineraryActivityRow> {
  final Value<String> id;
  final Value<String> itineraryDayId;
  final Value<String?> tripStopId;
  final Value<String> title;
  final Value<int?> startTime;
  final Value<int?> durationMinutes;
  final Value<int> position;
  final Value<String?> notes;
  final Value<int> rowid;
  const ItineraryActivitiesCompanion({
    this.id = const Value.absent(),
    this.itineraryDayId = const Value.absent(),
    this.tripStopId = const Value.absent(),
    this.title = const Value.absent(),
    this.startTime = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.position = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItineraryActivitiesCompanion.insert({
    required String id,
    required String itineraryDayId,
    this.tripStopId = const Value.absent(),
    required String title,
    this.startTime = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    required int position,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itineraryDayId = Value(itineraryDayId),
       title = Value(title),
       position = Value(position);
  static Insertable<ItineraryActivityRow> custom({
    Expression<String>? id,
    Expression<String>? itineraryDayId,
    Expression<String>? tripStopId,
    Expression<String>? title,
    Expression<int>? startTime,
    Expression<int>? durationMinutes,
    Expression<int>? position,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itineraryDayId != null) 'itinerary_day_id': itineraryDayId,
      if (tripStopId != null) 'trip_stop_id': tripStopId,
      if (title != null) 'title': title,
      if (startTime != null) 'start_time': startTime,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (position != null) 'position': position,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItineraryActivitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? itineraryDayId,
    Value<String?>? tripStopId,
    Value<String>? title,
    Value<int?>? startTime,
    Value<int?>? durationMinutes,
    Value<int>? position,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return ItineraryActivitiesCompanion(
      id: id ?? this.id,
      itineraryDayId: itineraryDayId ?? this.itineraryDayId,
      tripStopId: tripStopId ?? this.tripStopId,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      position: position ?? this.position,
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
    if (itineraryDayId.present) {
      map['itinerary_day_id'] = Variable<String>(itineraryDayId.value);
    }
    if (tripStopId.present) {
      map['trip_stop_id'] = Variable<String>(tripStopId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<int>(startTime.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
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
    return (StringBuffer('ItineraryActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('itineraryDayId: $itineraryDayId, ')
          ..write('tripStopId: $tripStopId, ')
          ..write('title: $title, ')
          ..write('startTime: $startTime, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('position: $position, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final Trips trips = Trips(this);
  late final TripStops tripStops = TripStops(this);
  late final Index stopsByTrip = Index(
    'stops_by_trip',
    'CREATE INDEX stops_by_trip ON trip_stops (trip_id, position, id)',
  );
  late final ItineraryDays itineraryDays = ItineraryDays(this);
  late final ItineraryActivities itineraryActivities = ItineraryActivities(
    this,
  );
  late final Index activitiesByDay = Index(
    'activities_by_day',
    'CREATE INDEX activities_by_day ON itinerary_activities (itinerary_day_id, position, id)',
  );
  late final Index activitiesByStop = Index(
    'activities_by_stop',
    'CREATE INDEX activities_by_stop ON itinerary_activities (trip_stop_id) WHERE trip_stop_id IS NOT NULL',
  );
  late final Trigger tripIdentity = Trigger(
    'CREATE TRIGGER trip_identity BEFORE UPDATE ON trips WHEN NEW.id <> OLD.id OR NEW.created_at <> OLD.created_at BEGIN SELECT RAISE (ABORT, \'Trip ID and creation time are immutable\'); END',
    'trip_identity',
  );
  late final Trigger stopIdentity = Trigger(
    'CREATE TRIGGER stop_identity BEFORE UPDATE ON trip_stops WHEN NEW.id <> OLD.id OR NEW.trip_id <> OLD.trip_id BEGIN SELECT RAISE (ABORT, \'Stop ID and parent are immutable\'); END',
    'stop_identity',
  );
  late final Trigger dayIdentity = Trigger(
    'CREATE TRIGGER day_identity BEFORE UPDATE ON itinerary_days WHEN NEW.id <> OLD.id OR NEW.trip_id <> OLD.trip_id BEGIN SELECT RAISE (ABORT, \'Day ID and parent are immutable\'); END',
    'day_identity',
  );
  late final Trigger activityIdentity = Trigger(
    'CREATE TRIGGER activity_identity BEFORE UPDATE ON itinerary_activities WHEN NEW.id <> OLD.id OR NEW.itinerary_day_id <> OLD.itinerary_day_id BEGIN SELECT RAISE (ABORT, \'Activity ID and parent are immutable\'); END',
    'activity_identity',
  );
  late final Trigger tripRange = Trigger(
    'CREATE TRIGGER trip_range BEFORE UPDATE OF start_date, end_date ON trips WHEN EXISTS (SELECT 1 FROM itinerary_days WHERE trip_id = OLD.id AND date NOT BETWEEN NEW.start_date AND NEW.end_date) BEGIN SELECT RAISE (ABORT, \'Trip dates would exclude an itinerary day\'); END',
    'trip_range',
  );
  late final Trigger dayRangeInsert = Trigger(
    'CREATE TRIGGER day_range_insert BEFORE INSERT ON itinerary_days WHEN NOT EXISTS (SELECT 1 FROM trips WHERE id = NEW.trip_id AND NEW.date BETWEEN start_date AND end_date) BEGIN SELECT RAISE (ABORT, \'Day outside trip range or missing trip\'); END',
    'day_range_insert',
  );
  late final Trigger dayRangeUpdate = Trigger(
    'CREATE TRIGGER day_range_update BEFORE UPDATE ON itinerary_days WHEN NOT EXISTS (SELECT 1 FROM trips WHERE id = NEW.trip_id AND NEW.date BETWEEN start_date AND end_date) BEGIN SELECT RAISE (ABORT, \'Day outside trip range or missing trip\'); END',
    'day_range_update',
  );
  late final Trigger activityStopInsert = Trigger(
    'CREATE TRIGGER activity_stop_insert BEFORE INSERT ON itinerary_activities WHEN NEW.trip_stop_id IS NOT NULL AND (SELECT trip_id FROM trip_stops WHERE id = NEW.trip_stop_id) <> (SELECT trip_id FROM itinerary_days WHERE id = NEW.itinerary_day_id) BEGIN SELECT RAISE (ABORT, \'Stop belongs to another trip\'); END',
    'activity_stop_insert',
  );
  late final Trigger activityStopUpdate = Trigger(
    'CREATE TRIGGER activity_stop_update BEFORE UPDATE ON itinerary_activities WHEN NEW.trip_stop_id IS NOT NULL AND (SELECT trip_id FROM trip_stops WHERE id = NEW.trip_stop_id) <> (SELECT trip_id FROM itinerary_days WHERE id = NEW.itinerary_day_id) BEGIN SELECT RAISE (ABORT, \'Stop belongs to another trip\'); END',
    'activity_stop_update',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    trips,
    tripStops,
    stopsByTrip,
    itineraryDays,
    itineraryActivities,
    activitiesByDay,
    activitiesByStop,
    tripIdentity,
    stopIdentity,
    dayIdentity,
    activityIdentity,
    tripRange,
    dayRangeInsert,
    dayRangeUpdate,
    activityStopInsert,
    activityStopUpdate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trips',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trip_stops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trips',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_days', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_days',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_activities', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip_stops',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itinerary_activities', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trips',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trip_stops',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_days',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_activities',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trips',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_days',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_days',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_activities',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itinerary_activities',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
  ]);
}
